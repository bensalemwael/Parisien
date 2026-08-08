#!/usr/bin/env bash
# Demarre le faux site "Le Parisien Abonnement".
#
#   ./simulateur.sh
#   PARISIEN_PORT=6000 ./simulateur.sh
set -euo pipefail

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PORT="${PARISIEN_PORT:-5055}"

if [ ! -x "$RACINE/.venv/bin/python" ]; then
  echo "Environnement introuvable. Lancez d'abord ./installer.sh" >&2
  exit 1
fi

echo
echo "Simulateur d'abonnement Le Parisien"
echo "  http://127.0.0.1:$PORT"
echo
echo "  Compte de demonstration : abonne@leparisien.fr / Motdepasse1!"
echo "  Carte qui fonctionne    : 4242 4242 4242 4242"
echo "  Carte refusee           : 4000 0000 0000 0002"
echo
echo "  Ctrl+C pour arreter."
echo

cd "$RACINE"
PARISIEN_PORT="$PORT" exec "$RACINE/.venv/bin/python" -m app.server
