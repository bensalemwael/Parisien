#!/usr/bin/env bash
# Installation de l'environnement sous macOS / Linux.
set -euo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

echo
echo "=== Installation de l'environnement de test ==="
echo

command -v python3 >/dev/null || {
  echo "python3 est introuvable. Installez Python 3.9 ou plus recent." >&2
  exit 1
}

python3 --version

if [ ! -x "$RACINE/.venv/bin/python" ]; then
  echo "Creation de l'environnement virtuel dans .venv/ ..."
  python3 -m venv "$RACINE/.venv"
fi

echo "Installation des dependances ..."
"$RACINE/.venv/bin/python" -m pip install --upgrade pip --quiet
"$RACINE/.venv/bin/python" -m pip install -r "$RACINE/requirements.txt" --quiet

chmod +x "$RACINE"/*.sh 2>/dev/null || true

echo
"$RACINE/.venv/bin/python" -m robot --version || true
echo
echo "=== Installation terminee ==="
echo
echo "Etape suivante, dans DEUX terminaux :"
echo "  Terminal 1 :  ./simulateur.sh"
echo "  Terminal 2 :  ./tester.sh"
echo
