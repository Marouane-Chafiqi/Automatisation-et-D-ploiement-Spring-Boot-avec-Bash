#!/usr/bin/env bash
# Affiche les logs de l'application.
# Usage : ./scripts/logs.sh          -> 30 dernieres lignes
#         ./scripts/logs.sh -n 100   -> 100 dernieres lignes
#         ./scripts/logs.sh -f       -> suivi en direct (Ctrl+C pour quitter)
set -u
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

if [ ! -f "$LOG_FILE" ]; then
  echo "Aucun fichier de logs ($LOG_FILE). Lancez d'abord ./scripts/run.sh"
  exit 1
fi

case "${1:-}" in
  -f) echo "Suivi des logs (Ctrl+C pour quitter) :"; tail -n 30 -f "$LOG_FILE" ;;
  -n) echo "Affichage des ${2:-30} dernieres lignes de logs :"; tail -n "${2:-30}" "$LOG_FILE" ;;
  *)  echo "Affichage des 30 dernieres lignes de logs :"; tail -n 30 "$LOG_FILE" ;;
esac
