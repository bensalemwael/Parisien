<#
.SYNOPSIS
    Lance les tests Robot Framework.

.DESCRIPTION
    Exemples :

        .\tester.ps1                        # toute la formation
        .\tester.ps1 -Chapitre 3            # seulement le chapitre 3
        .\tester.ps1 -Visible               # avec le navigateur a l'ecran
        .\tester.ps1 -Visible -Lent         # au ralenti, pour observer
        .\tester.ps1 -Tag smoke             # seulement les tests critiques
        .\tester.ps1 -Cible exercices\solutions
        .\tester.ps1 -Cible tests\04_api\01_consulter_les_offres.robot

    Les rapports sont ecrits dans resultats\ :
        resultats\report.html   la synthese (a ouvrir en premier)
        resultats\log.html      le detail pas a pas, avec les captures d'ecran
#>

param(
    [string]$Cible = "tests",
    [string]$Chapitre = "",
    [string]$Tag = "",
    [int]$Port = 5055,
    [switch]$Visible,
    [switch]$Lent
)

$ErrorActionPreference = "Continue"
$racine = $PSScriptRoot
$python = Join-Path $racine ".venv\Scripts\python.exe"

if (-not (Test-Path $python)) {
    Write-Host "Environnement introuvable. Lancez d'abord .\installer.ps1" -ForegroundColor Red
    exit 1
}

# --- Le simulateur tourne-t-il ? -------------------------------------------
$actif = Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue
if (-not $actif) {
    Write-Host ""
    Write-Host "Le simulateur ne repond pas sur le port $Port." -ForegroundColor Yellow
    Write-Host "Ouvrez un second terminal et lancez :  .\simulateur.ps1"
    Write-Host ""
    Write-Host "(Les chapitres 1 et 2 n'en ont pas besoin, les autres si.)"
    Write-Host ""
}

# --- Construction de la ligne de commande ----------------------------------
if ($Chapitre) {
    $dossier = Get-ChildItem -Path (Join-Path $racine "tests") -Directory |
               Where-Object { $_.Name -match "^0?$Chapitre" } | Select-Object -First 1
    if (-not $dossier) {
        Write-Host "Chapitre '$Chapitre' introuvable dans tests\." -ForegroundColor Red
        Get-ChildItem -Path (Join-Path $racine "tests") -Directory | ForEach-Object { "  $($_.Name)" }
        exit 1
    }
    # Chemin RELATIF a la racine : il est rejoint plus bas avec Join-Path.
    # (Y mettre un chemin absolu produirait "D:\...\Parisien\D:\...\tests\04_api".)
    $Cible = Join-Path "tests" $dossier.Name
}

$arguments = @("-m", "robot", "--outputdir", (Join-Path $racine "resultats"))

$arguments += @("-v", "URL_BASE:http://127.0.0.1:$Port")
$arguments += @("-v", "URL_API:http://127.0.0.1:$Port/api/v1")

if ($Visible) { $arguments += @("-v", "HEADLESS:false") }
if ($Lent)    { $arguments += @("-v", "VITESSE:0.3s") }
if ($Tag)     { $arguments += @("--include", $Tag) }

$arguments += (Join-Path $racine $Cible)

# Robot ecrit ses rapports en UTF-8 : on evite les accents casses en console.
$env:PYTHONIOENCODING = "utf-8"

Write-Host ""
& $python @arguments
$code = $LASTEXITCODE

Write-Host ""
$rapport = Join-Path $racine "resultats\report.html"
if (Test-Path $rapport) {
    Write-Host "Rapport  : $rapport"
    Write-Host "Detail   : $(Join-Path $racine 'resultats\log.html')"
    Write-Host ""
    Write-Host "Ouvrir le rapport :  start resultats\report.html" -ForegroundColor DarkGray
}

exit $code
