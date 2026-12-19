#!/usr/bin/env bash
# Demarre l'application en arriere-plan, enregistre le PID et les logs.
# Usage : ./scripts/run.sh            (lance le JAR, le construit s'il n'existe pas)
#         ./scripts/run.sh --maven    (lance avec mvn spring-boot:run, comme dans le sujet)
set -u
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

if is_running; then
  echo "L'application tourne deja (PID : $(cat "$PID_FILE")). Utilisez stop.sh d'abord."
  exit 0
fi

# setsid cree un nouveau groupe de processus : stop.sh pourra arreter mvn ET son processus Java enfant
LAUNCHER=""
command -v setsid >/dev/null 2>&1 && LAUNCHER="setsid"

echo "Demarrage de l'application Spring Boot..."

if [ "${1:-}" = "--maven" ]; then
  # shellcheck disable=SC2086
  nohup $LAUNCHER mvn spring-boot:run > "$LOG_FILE" 2>&1 &
else
  JAR="$(find_jar)"
  if [ -z "$JAR" ]; then
    echo "Aucun JAR trouve : compilation en cours (mvn clean package -DskipTests)..."
    mvn -q clean package -DskipTests || { echo "ERREUR : la compilation a echoue."; exit 1; }
    JAR="$(find_jar)"
  fi
  echo "JAR utilise : $JAR"
  # shellcheck disable=SC2086
  nohup $LAUNCHER java -jar "$JAR" > "$LOG_FILE" 2>&1 &
fi

PID=$!
echo "$PID" > "$PID_FILE"

# Verifie que le processus n'est pas mort immediatement (erreur de lancement)
sleep 2
if kill -0 "$PID" 2>/dev/null; then
  echo "Application demarree (PID : $PID) - logs : logs/app.log"
  echo "Suivre le demarrage : ./scripts/logs.sh -f   |   Test : ./scripts/healthcheck.sh"
else
  echo "ERREUR : le processus s'est arrete juste apres le lancement. Dernieres lignes du log :"
  tail -n 20 "$LOG_FILE"
  rm -f "$PID_FILE"
  exit 1
fi
