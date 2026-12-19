#!/usr/bin/env bash
# Deploiement local : arret de l'ancienne version -> build -> demarrage -> verification de sante.
# Usage : ./scripts/deploy.sh              (build sans les tests)
#         ./scripts/deploy.sh --with-tests (build avec les tests)
set -eu
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

MVN_ARGS="-DskipTests"
[ "${1:-}" = "--with-tests" ] && MVN_ARGS=""

echo "[1/4] Arret de l'ancienne version (si elle tourne)..."
"$ROOT_DIR/scripts/stop.sh"

echo "[2/4] Compilation du projet Spring Boot..."
# shellcheck disable=SC2086
mvn clean package $MVN_ARGS || { echo "ERREUR : echec de la compilation. Deploiement annule."; exit 1; }

echo "[3/4] Demarrage de la nouvelle version..."
"$ROOT_DIR/scripts/run.sh"

echo "[4/4] Verification de sante (max 60 s)..."
if wait_for_health 60; then
  echo "Nouvelle version deployee avec succes : http://localhost:${APP_PORT}"
else
  echo "ERREUR : l'application ne repond pas sur /actuator/health. Dernieres lignes du log :"
  tail -n 30 "$LOG_FILE"
  exit 1
fi
