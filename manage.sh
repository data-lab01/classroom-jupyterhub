#!/usr/bin/env bash
# =====================================================================
#  Classroom JupyterHub 2.0 -- everyday administration
#  Packaged by Robert Bakyayita · MIT License
#  Run from the install folder (default /opt/classroom-jupyterhub):  sudo ./manage.sh <command>
# =====================================================================
set -euo pipefail
cd "$(dirname "$0")"
DC="docker compose"
KEEP_BACKUPS=${KEEP_BACKUPS:-7}
HUB_IMAGE=$(grep -m1 -oE 'wamarobert/classroom-jupyterhub:[^ ]+' docker-compose.yml || echo wamarobert/classroom-jupyterhub:2.0.0)

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✔\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31m✘\033[0m %s\n' "$*"; }
envval() { grep "^$1=" .env 2>/dev/null | cut -d= -f2- || true; }
host() { local h; h=$(envval JUPYTERHUB_HOST); [ -n "$h" ] || h=$(envval SITE_ADDRESS); echo "${h:-localhost}"; }
hub() { docker exec -i jupyterhub classroom-users "$@"; }

usage() {
  cat <<EOF
Classroom JupyterHub -- manage.sh

  status                               Is everything running and healthy?
  add-users <file> [--lecturer]        Create accounts (local mode): one "studentID" or "studentID, Full Name" per line.
                                       Saves passwords to logins/<date>.csv and printable slips to logins/<date>.html
  reset-password <user>                Give a user a new random password (local mode)
  remove-user <user> [--delete-files]  Remove an account (files are kept unless --delete-files)
  lecturer add|remove <user>           Give or take away the lecturer role (edit course materials, see submissions)
  list-users                           Show all accounts
  logs [all]                           Recent hub messages (or "all" logs, live)
  backup | restore <folder>            Accounts, every user's files, course materials, submissions (keeps last $KEEP_BACKUPS)
  update | stop | start | restart | uninstall [--purge]

For scripts, confirm without typing:  CONFIRM=RESTORE ./manage.sh restore <folder>
Nightly backup at 02:00 (sudo crontab -e):  0 2 * * * cd $(pwd) && ./manage.sh backup >> backups/backup.log 2>&1
EOF
}

local_mode() { [ "$(envval AUTH_MODE)" != sso ] || { echo "This server uses the university login (AUTH_MODE=sso): accounts are managed at the identity server."; exit 1; }; }

make_slips() {
  local csvf=$1 html=$2 url="https://$(host)"
  {
    echo '<!doctype html><html><head><meta charset="utf-8"><title>JupyterHub logins</title><style>body{font-family:-apple-system,Segoe UI,Roboto,sans-serif;margin:1cm}.grid{display:grid;grid-template-columns:1fr 1fr;gap:.6cm}.slip{border:1px dashed #888;padding:.5cm;break-inside:avoid}.inst{font-size:10pt;color:#666}.name{font-size:14pt;font-weight:600;margin:2px 0 8px}th{text-align:left;padding-right:10px;font-weight:500;color:#444}.mono{font-family:Menlo,Consolas,monospace;font-size:13pt}.note{font-size:8.5pt;color:#555;margin-top:8px}@media print{h1{display:none}}</style></head><body><h1 style="font-size:13pt">JupyterHub logins -- print, cut, keep private.</h1><div class="grid">'
    tail -n +2 "$csvf" | while IFS= read -r line; do
      user=$(echo "$line" | awk -F'","' '{print $3}'); pw=$(echo "$line" | awk -F'","' '{print $4}'); name=$(echo "$line" | awk -F'","' '{print $2}')
      [ -n "$pw" ] || continue; name=${name:-$user}; name=${name//&/&amp;}; name=${name//</&lt;}
      printf '<div class="slip"><div class="inst">%s &middot; JupyterHub</div><div class="name">%s</div><table><tr><th>Website</th><td>%s</td></tr><tr><th>Username</th><td class="mono">%s</td></tr><tr><th>Password</th><td class="mono">%s</td></tr></table><div class="note">Type the username exactly as shown (lowercase). Change your password after signing in: Change Password in the menu.</div></div>\n' \
        "$(envval INSTITUTION_NAME)" "$name" "$url" "$user" "$pw"
    done
    echo '</div></body></html>'
  } > "$html"
}

hub_ready() { docker exec jupyterhub python3 -c "import urllib.request; urllib.request.urlopen('http://localhost:8081/hub/api/')" >/dev/null 2>&1; }

cmd_status() {
  bold "Classroom JupyterHub status  ($(envval INSTITUTION_NAME))"
  for c in jupyterhub jupyterhub-caddy; do
    st=$(docker inspect -f '{{.State.Status}}' "$c" 2>/dev/null || echo missing)
    [ "$st" = running ] && ok "$c: $st" || bad "$c: $st"
  done
  hub_ready && ok "JupyterHub is ready" || bad "JupyterHub is not ready yet"
  code=$(curl -sk -o /dev/null -w '%{http_code}' --max-time 10 --resolve "$(host):443:127.0.0.1" "https://$(host)/hub/login" || true)
  [ "$code" = 200 ] && ok "Website https://$(host) answers" || bad "Website https://$(host) returned: ${code:-no answer}"
  echo "  Sign-in: $( [ "$(envval AUTH_MODE)" = sso ] && echo "university login ($(envval SSO_ISSUER_URL))" || echo "local accounts" )"
  echo "  Accounts: $(hub list 2>/dev/null | tail -n +2 | grep -c . || true)   Running user servers: $(docker ps --format '{{.Names}}' | grep -c '^jupyter-' || true)"
  last=$(ls -1d backups/20* 2>/dev/null | tail -1 || true); echo "  Last backup: ${last:-none yet -- run ./manage.sh backup}"
}

cmd_add_users() {
  local_mode
  local file=${1:-} flag=${2:-}
  [ -f "$file" ] || { echo "Usage: ./manage.sh add-users <file> [--lecturer]"; exit 1; }
  mkdir -p logins; chmod 700 logins
  local suffix=""; [ "$flag" = --lecturer ] && suffix="-lecturers"
  local base; base="logins/$(date +%Y-%m-%d_%H%M%S)${suffix}"
  hub add $flag < "$file" > "$base.csv"
  make_slips "$base.csv" "$base.html"; chmod 600 "$base.csv" "$base.html"
  ok "$(grep -cE '"(student|lecturer)"$' "$base.csv" || true) account(s) created"
  echo "  Passwords: $base.csv    Printable slips: $base.html"
  grep -vE '"(student|lecturer)"$' "$base.csv" | tail -n +2 | awk -F'","' '{gsub(/"/,"",$1); gsub(/"/,"",$5); print "  skipped: " $1 " (" $5 ")"}' || true
}

cmd_backup() {
  local dest; dest="backups/$(date +%Y-%m-%d_%H%M)"; mkdir -p "$dest/users"
  bold "Backing up to $dest"
  local proj; proj=$(docker inspect jupyterhub -f '{{index .Config.Labels "com.docker.compose.project"}}')
  docker run --rm -v "${proj}_jupyterhub-data:/data:ro" -v "$(pwd)/$dest:/b" --entrypoint tar "$HUB_IMAGE" czf /b/hub-data.tar.gz -C /data .
  tar czf "$dest/course-and-submissions.tar.gz" -C "$(dirname "$(envval COURSE_MATERIALS_DIR)")" \
      "$(basename "$(envval COURSE_MATERIALS_DIR)")" "$(basename "$(envval SUBMISSIONS_DIR)")"
  for v in $(docker volume ls -q --filter name=jupyterhub-user-); do
    docker run --rm -v "$v:/v:ro" -v "$(pwd)/$dest/users:/b" --entrypoint tar "$HUB_IMAGE" czf "/b/$v.tar.gz" -C /v .
  done
  cp .env "$dest/env.backup"; chmod -R go-rwx "$dest"
  ok "Saved: $(du -sh "$dest" | cut -f1)  ($(ls "$dest/users" | wc -l | tr -d ' ') user folders)"
  ls -1d backups/20* 2>/dev/null | sort | awk -v k="$KEEP_BACKUPS" '{a[NR]=$0} END {for (i=1; i<=NR-k; i++) print a[i]}' | while read -r o; do rm -rf "$o"; done || true
  echo "  Copy the backups/ folder to another machine regularly."
}

cmd_restore() {
  local src=${1:-}; [ -f "$src/hub-data.tar.gz" ] || { echo "Usage: ./manage.sh restore backups/<date>"; exit 1; }
  bold "Restore $src -- this REPLACES all accounts and files."
  local a=${CONFIRM:-}; [ -n "$a" ] || read -r -p "Type RESTORE to continue: " a < /dev/tty; [ "$a" = RESTORE ] || { echo "Cancelled."; exit 1; }
  local proj; proj=$(docker inspect jupyterhub -f '{{index .Config.Labels "com.docker.compose.project"}}')
  docker ps --format '{{.Names}}' | grep '^jupyter-' | xargs -r docker stop >/dev/null 2>&1 || true
  $DC stop jupyterhub >/dev/null 2>&1
  docker run --rm -v "${proj}_jupyterhub-data:/data" -v "$(cd "$src" && pwd):/b:ro" --entrypoint sh "$HUB_IMAGE" -c 'find /data -mindepth 1 -delete && tar xzf /b/hub-data.tar.gz -C /data'
  tar xzf "$src/course-and-submissions.tar.gz" -C "$(dirname "$(envval COURSE_MATERIALS_DIR)")"
  for f in "$src"/users/*.tar.gz; do
    [ -e "$f" ] || continue; v=$(basename "$f" .tar.gz)
    docker volume create "$v" >/dev/null
    docker run --rm -v "$v:/v" -v "$(cd "$src/users" && pwd):/b:ro" --entrypoint sh "$HUB_IMAGE" -c "find /v -mindepth 1 -delete && tar xzf /b/$v.tar.gz -C /v"
  done
  $DC start jupyterhub >/dev/null 2>&1; ok "Restored. JupyterHub is starting. Check with: ./manage.sh status"
}

case "${1:-help}" in
  status) cmd_status ;;
  add-users) cmd_add_users "${2:-}" "${3:-}" ;;
  reset-password) local_mode; r=$(hub reset-password "${2:-}") && ok "New password for ${r%%,*}: ${r#*,}" ;;
  remove-user)
    [ -n "${2:-}" ] || { echo "Usage: ./manage.sh remove-user <user> [--delete-files]"; exit 1; }
    vol=$(hub volume-name "$2"); hub remove "$2"
    if [ "${3:-}" = --delete-files ]; then
      docker rm -f "jupyter-${vol#jupyterhub-user-}" >/dev/null 2>&1 || true
      docker volume rm "$vol" >/dev/null 2>&1 && ok "Files deleted ($vol)" || echo "  (no files to delete)"
    fi ;;
  lecturer) local_mode; hub lecturer "${2:-}" "${3:-}" ;;
  list-users) hub list | column -t -s, ;;
  logs) if [ "${2:-}" = all ]; then $DC logs -f --tail 100; else docker logs --tail 40 jupyterhub 2>&1; fi ;;
  backup) cmd_backup ;;
  restore) cmd_restore "${2:-}" ;;
  update) $DC pull && $DC up -d && ok "Updated. Check with: ./manage.sh status" ;;
  stop) $DC stop ;;
  start) $DC up -d ;;
  restart) $DC restart ;;
  uninstall) if [ "${2:-}" = --purge ]; then a=${CONFIRM:-}; [ -n "$a" ] || read -r -p "This DELETES all accounts and files. Type DELETE: " a < /dev/tty
               [ "$a" = DELETE ] && { docker ps -aq --filter name='^jupyter-' | xargs -r docker rm -f >/dev/null; $DC down -v; docker volume ls -q --filter name=jupyterhub-user- | xargs -r docker volume rm >/dev/null; } || echo "Cancelled."
             else $DC down && ok "Containers removed; data kept."; fi ;;
  *) usage ;;
esac
