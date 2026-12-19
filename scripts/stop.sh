#!/usr/bin/env bash
# Arrete proprement l'application (SIGTERM), puis force (SIGKILL) si necessaire.
set -u
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"

echo "Arret de l'application Spring Boot..."

PID=""
if [ -f "$PID_FILE" ]; then
  PID="$(cat "$PID_FILE")"
fi

# Si pas de fichier PID valide, on cherche le processus par son nom (JAR ou mvn spring-boot:run)
if [ -z "$PID" ] || ! kill -0 "$PID" 2>/dev/null; then
  # Motif precis (java -jar <app>.jar ou mvn spring-boot:run) pour ne jamais viser un autre processus
  PID=""
  for CANDIDATE in $(pgrep -f "java .*-jar .*${APP_NAME}-[^ ]*\.jar|plexus-classworlds.*spring-boot:run" || true); do
    if [ "$CANDIDATE" != "$$" ] && [ "$CANDIDATE" != "$PPID" ]; then
      PID="$CANDIDATE"
      break
    fi
  done
fi

if [ -z "$PID" ]; then
  echo "Aucun processus Spring Boot trouve."
  rm -f "$PID_FILE"
  exit 0
fi

# 1) Arret propre : SIGTERM (Spring Boot ferme ses ressources : pool JDBC, serveur web...)
#    "-PID" vise tout le groupe de processus (mvn + java) quand run.sh a utilise setsid.
kill -TERM -- "-$PID" 2>/dev/null || kill -TERM "$PID" 2>/dev/null

for _ in $(seq 1 30); do
  kill -0 "$PID" 2>/dev/null || break
  sleep 1
done

# 2) Si toujours vivant apres 30 s : arret force
if kill -0 "$PID" 2>/dev/null; then
  echo "Le processus ne repond pas, arret force (kill -9)..."
  kill -KILL -- "-$PID" 2>/dev/null || kill -KILL "$PID" 2>/dev/null
fi

rm -f "$PID_FILE"
echo "Processus $PID arrete avec succes."
