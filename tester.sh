#!/usr/bin/env bash
# Equivalent de tester.ps1 pour macOS et Linux.
#
#   ./installer.sh          installe l'environnement
#   ./simulateur.sh         demarre le faux site (terminal 1)
#   ./tester.sh             lance les tests      (terminal 2)
#   ./tester.sh tests/04_api
#   VISIBLE=1 ./tester.sh   avec le navigateur a l'ecran

set -u

RACINE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PYTHON="$RACINE/.venv/bin/python"
PORT="${PARISIEN_PORT:-5055}"
CIBLE="${1:-tests}"

if [ ! -x "$PYTHON" ]; then
  echo "Environnement introuvable. Lancez d'abord ./installer.sh" >&2
  exit 1
fi

ARGS=(-m robot --outputdir "$RACINE/resultats")
ARGS+=(-v "URL_BASE:http://127.0.0.1:$PORT")
ARGS+=(-v "URL_API:http://127.0.0.1:$PORT/api/v1")

[ "${VISIBLE:-0}" = "1" ] && ARGS+=(-v HEADLESS:false)
[ "${LENT:-0}" = "1" ] && ARGS+=(-v VITESSE:0.3s)
[ -n "${TAG:-}" ] && ARGS+=(--include "$TAG")

ARGS+=("$RACINE/$CIBLE")

export PYTHONIOENCODING=utf-8
"$PYTHON" "${ARGS[@]}"
CODE=$?

echo
echo "Rapport : $RACINE/resultats/report.html"
echo "Detail  : $RACINE/resultats/log.html"
exit $CODE
