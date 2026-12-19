#!/usr/bin/env bash
# Deploiement sur un serveur Linux distant via SSH/SCP.
# Usage : ./scripts/deploy-remote.sh utilisateur@serveur [repertoire_distant]
# Exemple : ./scripts/deploy-remote.sh admin@192.168.1.50 /opt/apps
# Prerequis : Java 17+ installe sur le serveur, acces SSH (de preference par cle).
set -eu
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

TARGET="${1:-}"
REMOTE_DIR="${2:-/opt/apps}"

if [ -z "$TARGET" ]; then
  echo "Usage : $0 utilisateur@serveur [repertoire_distant]"
  exit 1
fi

echo "[1/3] Compilation locale..."
mvn clean package -DskipTests
JAR="$(find_jar)"
[ -n "$JAR" ] || { echo "ERREUR : JAR introuvable."; exit 1; }

echo "[2/3] Transfert de $(basename "$JAR") vers $TARGET:$REMOTE_DIR/app.jar ..."
ssh "$TARGET" "mkdir -p '$REMOTE_DIR/logs'"
scp "$JAR" "$TARGET:$REMOTE_DIR/app.jar"

echo "[3/3] Redemarrage de l'application sur le serveur..."
ssh "$TARGET" "cd '$REMOTE_DIR' && \
  if [ -f app.pid ] && kill -0 \$(cat app.pid) 2>/dev/null; then kill \$(cat app.pid); sleep 5; fi; \
  nohup java -jar app.jar > logs/app.log 2>&1 < /dev/null & echo \$! > app.pid"

echo "Deploiement termine. Verification :  ssh $TARGET 'tail -n 20 $REMOTE_DIR/logs/app.log'"
