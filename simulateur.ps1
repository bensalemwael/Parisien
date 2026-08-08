<#
.SYNOPSIS
    Demarre le faux site "Le Parisien Abonnement".

.DESCRIPTION
    Laissez ce terminal ouvert pendant que vous lancez les tests dans un
    autre. Ctrl+C pour arreter.

        .\simulateur.ps1
        .\simulateur.ps1 -Port 6000

    Une fois demarre, ouvrez http://127.0.0.1:5055 dans votre navigateur :
    cliquez, remplissez le formulaire, regardez les messages d'erreur.
    Connaitre l'application qu'on teste vaut mieux que deviner.
#>

param(
    [int]$Port = 5055
)

$ErrorActionPreference = "Stop"
$racine = $PSScriptRoot
$python = Join-Path $racine ".venv\Scripts\python.exe"

if (-not (Test-Path $python)) {
    Write-Host "Environnement introuvable. Lancez d'abord .\installer.ps1" -ForegroundColor Red
    exit 1
}

$occupe = Get-NetTCPConnection -State Listen -LocalPort $Port -ErrorAction SilentlyContinue
if ($occupe) {
    $pidOccupant = $occupe[0].OwningProcess
    $nom = (Get-Process -Id $pidOccupant -ErrorAction SilentlyContinue).ProcessName
    Write-Host "Le port $Port est deja utilise par '$nom' (PID $pidOccupant)." -ForegroundColor Yellow
    Write-Host "Choisissez un autre port :  .\simulateur.ps1 -Port 6000"
    Write-Host "et lancez les tests avec :  .\tester.ps1 -Port 6000"
    exit 1
}

Write-Host ""
Write-Host "Simulateur d'abonnement Le Parisien" -ForegroundColor Cyan
Write-Host "  http://127.0.0.1:$Port"
Write-Host ""
Write-Host "  Compte de demonstration : abonne@leparisien.fr / Motdepasse1!"
Write-Host "  Carte qui fonctionne    : 4242 4242 4242 4242"
Write-Host "  Carte refusee           : 4000 0000 0000 0002"
Write-Host ""
Write-Host "  Ctrl+C pour arreter."
Write-Host ""

$env:PARISIEN_PORT = $Port
Set-Location $racine
& $python -m app.server
