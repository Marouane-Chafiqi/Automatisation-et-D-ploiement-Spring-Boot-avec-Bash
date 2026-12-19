#!/usr/bin/env bash
# Archive les logs dans archives/logs_AAAAMMJJ_HHMMSS.tar.gz
# Usage : ./scripts/archive-logs.sh          (garde les logs en place)
#         ./scripts/archive-logs.sh --purge  (vide app.log apres archivage)
set -eu
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

mkdir -p "$ROOT_DIR/archives"
ARCHIVE="archives/logs_$(date +%Y%m%d_%H%M%S).tar.gz"

tar -czf "$ARCHIVE" logs/
echo "Logs archives dans : $ARCHIVE"

if [ "${1:-}" = "--purge" ]; then
  : > "$LOG_FILE"      # vide le fichier sans le supprimer (le processus en cours continue d'ecrire dedans)
  echo "Fichier logs/app.log vide."
fi
