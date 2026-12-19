#!/usr/bin/env bash
# Fonctions et variables partagees par tous les scripts (a "sourcer", pas a executer).

# Racine du projet = dossier parent de scripts/  (les scripts marchent depuis n'importe quel dossier)
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR" || exit 1

APP_NAME="springbash"
APP_PORT="${APP_PORT:-8085}"
LOG_DIR="$ROOT_DIR/logs"
RUN_DIR="$ROOT_DIR/run"
PID_FILE="$RUN_DIR/app.pid"
LOG_FILE="$LOG_DIR/app.log"

mkdir -p "$LOG_DIR" "$RUN_DIR"

# Chemin du JAR executable genere par Maven (ignore le *.jar.original)
find_jar() {
  find "$ROOT_DIR/target" -maxdepth 1 -name "${APP_NAME}-*.jar" ! -name "*.original" 2>/dev/null | head -n 1
}

# Retourne 0 si le processus enregistre dans le fichier PID est vivant
is_running() {
  [ -f "$PID_FILE" ] || return 1
  local pid
  pid="$(cat "$PID_FILE")"
  [ -n "$pid" ] && kill -0 "$pid" 2>/dev/null
}

# Attend que /actuator/health reponde UP (timeout en secondes, defaut 60)
wait_for_health() {
  local timeout="${1:-60}" i=0
  while [ "$i" -lt "$timeout" ]; do
    if curl -fs "http://localhost:${APP_PORT}/actuator/health" 2>/dev/null | grep -q '"status":"UP"'; then
      return 0
    fi
    sleep 1
    i=$((i + 1))
  done
  return 1
}
