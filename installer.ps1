<#
.SYNOPSIS
    Installe l'environnement du depot d'apprentissage Robot Framework.

.DESCRIPTION
    Cree un environnement virtuel Python isole dans .venv/ et y installe
    Robot Framework, SeleniumLibrary, RequestsLibrary et le simulateur.

    A lancer une seule fois, depuis la racine du depot :
        .\installer.ps1

    Si PowerShell refuse d'executer le script :
        Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
#>

$ErrorActionPreference = "Stop"
$racine = $PSScriptRoot
$venv = Join-Path $racine ".venv"
$python = Join-Path $venv "Scripts\python.exe"

Write-Host ""
Write-Host "=== Installation de l'environnement de test ===" -ForegroundColor Cyan
Write-Host ""

# --- 1. Python present ? ----------------------------------------------------
try {
    $version = (& python --version) 2>&1
    Write-Host "Python detecte : $version"
} catch {
    Write-Host "Python est introuvable." -ForegroundColor Red
    Write-Host "Installez Python 3.9 ou plus recent : https://www.python.org/downloads/"
    Write-Host "Pensez a cocher 'Add Python to PATH' pendant l'installation."
    exit 1
}

# --- 2. Environnement virtuel ----------------------------------------------
if (Test-Path $python) {
    Write-Host "Environnement virtuel deja present : .venv\"
} else {
    Write-Host "Creation de l'environnement virtuel dans .venv\ ..."
    & python -m venv $venv
    if (-not $?) { Write-Host "Echec de la creation du venv." -ForegroundColor Red; exit 1 }
}

# --- 3. Dependances ---------------------------------------------------------
Write-Host "Installation des dependances (peut prendre une minute) ..."
& $python -m pip install --upgrade pip --quiet
& $python -m pip install -r (Join-Path $racine "requirements.txt") --quiet
if (-not $?) { Write-Host "Echec de l'installation des dependances." -ForegroundColor Red; exit 1 }

# --- 4. Verification --------------------------------------------------------
Write-Host ""
& $python -m robot --version
Write-Host ""
Write-Host "=== Installation terminee ===" -ForegroundColor Green
Write-Host ""
Write-Host "Etape suivante, dans DEUX terminaux :"
Write-Host ""
Write-Host "  Terminal 1 :  .\simulateur.ps1        " -NoNewline
Write-Host "# demarre le faux site" -ForegroundColor DarkGray
Write-Host "  Terminal 2 :  .\tester.ps1            " -NoNewline
Write-Host "# lance tous les tests" -ForegroundColor DarkGray
Write-Host ""
