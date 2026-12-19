# TP14 – Automatisation et déploiement Spring Boot avec Bash

Application Spring Boot (port **8085**, base H2 en mémoire) et scripts Bash pour gérer son cycle de vie.

## Prérequis
Java 17+, Maven, Linux / macOS / WSL / Git Bash (Windows), `curl`.

## Utilisation
```bash
chmod +x scripts/*.sh        # une seule fois (déjà fait dans le zip)

./scripts/run.sh             # démarre (construit le JAR si besoin)
./scripts/logs.sh            # 30 dernières lignes   (-f : suivi, -n 100 : 100 lignes)
./scripts/healthcheck.sh     # teste /actuator/health (code retour 0 = UP)
./scripts/stop.sh            # arrêt propre (SIGTERM, puis SIGKILL après 30 s)
./scripts/deploy.sh          # stop -> build -> run -> vérification de santé
./scripts/archive-logs.sh    # archive logs/ dans archives/  (--purge pour vider app.log)
./scripts/deploy-remote.sh user@serveur /opt/apps   # build + scp + redémarrage via SSH
```
Navigateur : http://localhost:8085  –  API : http://localhost:8085/api/tasks

| Script | Rôle | Concepts Bash / système |
|---|---|---|
| `common.sh` | variables et fonctions partagées | `source`, `cd`, fonctions, `$BASH_SOURCE` |
| `run.sh` | lancement en arrière-plan | `nohup`, `&`, `$!`, redirections `> 2>&1`, fichier PID |
| `stop.sh` | arrêt du service | `kill -TERM/-KILL`, `pgrep`, boucle, `kill -0` |
| `logs.sh` | supervision | `tail -n / -f`, `case` |
| `deploy.sh` | livraison continue locale | `set -e`, enchaînement, code de retour |
| `healthcheck.sh` | supervision | `curl`, `grep -q`, `exit 0/1` |
| `archive-logs.sh` | archivage | `tar -czf`, `date` |
| `deploy-remote.sh` | déploiement distant | `ssh`, `scp` |

## Différences volontaires avec l’énoncé (et pourquoi)
- **Dossier `logs/` créé automatiquement** : sinon `> logs/app.log` échoue si le dossier n’existe pas.
- **Fichier PID** (`run/app.pid`) : `ps | grep` peut tuer le mauvais processus ; le PID exact est mémorisé.
- **`kill` (SIGTERM) avant `kill -9`** : `-9` ne laisse pas Spring fermer proprement ses ressources.
- **`mvn spring-boot:run` lance un processus Java enfant** : tuer seulement `mvn` laisse Java tourner. On arrête donc tout le groupe de processus (`setsid` + `kill -- -PID`).
- **`deploy.sh` arrête d’abord l’ancienne version** : sinon le port 8085 est déjà occupé et la nouvelle version plante.
- **Dépendance Actuator ajoutée** : `/actuator/health` n’existe pas sans elle.
- **Scripts indépendants du dossier courant** : ils se placent eux-mêmes à la racine du projet.
## ScreenShots
<img width="153" height="69" alt="Capture d&#39;écran 2026-12-19 013624" src="https://github.com/user-attachments/assets/438549d5-dbbc-484d-b24a-0fbb244c8288" />
<img width="256" height="268" alt="Capture d&#39;écran 2026-12-19 013637" src="https://github.com/user-attachments/assets/cdea220c-0c7b-4db2-aab2-82ce8e48f611" />
<img width="227" height="169" alt="Capture d&#39;écran 2026-12-19 013650" src="https://github.com/user-attachments/assets/eac9c8e5-8da1-42a4-b8c4-052427918721" />
