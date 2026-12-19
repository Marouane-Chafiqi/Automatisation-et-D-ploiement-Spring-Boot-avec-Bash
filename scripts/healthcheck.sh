#!/usr/bin/env bash
# Teste la disponibilite du service. Code de sortie : 0 = UP, 1 = DOWN (utilisable en CI / cron).
set -u
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

URL="http://localhost:${APP_PORT}/actuator/health"
RESPONSE="$(curl -s --max-time 5 "$URL" || true)"

echo "$RESPONSE"
if echo "$RESPONSE" | grep -q '"status":"UP"'; then
  echo "Service disponible (UP)."
  exit 0
else
  echo "Service indisponible (DOWN) : $URL"
  exit 1
fi
