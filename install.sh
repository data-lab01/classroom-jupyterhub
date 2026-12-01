#!/usr/bin/env bash
# =====================================================================
#  Classroom JupyterHub 2.0 -- installer
#  Packaged by Robert Bakyayita · MIT License
#
#  Interactive:   sudo bash install.sh
#  Unattended:    sudo bash install.sh --yes --name "Uganda Martyrs University, Nkozi" \
#                      --host jupyter.umu.ac.ug --admin admin
#
#  Options:
#    --name  "<institution name>"   shown on the sign-in page
#    --host  <domain or IP>         address users open in the browser
#    --admin <username>             administrator account to create (default: admin)
#    --dir   <path>                 install folder (default: /opt/classroom-jupyterhub)
#    --yes                          don't ask questions; use the values given
# =====================================================================
set -euo pipefail

KIT_VERSION="2.0.0"
KIT_URL="https://github.com/data-lab01/classroom-jupyterhub/archive/refs/tags/v${KIT_VERSION}.tar.gz"
DIR="/opt/classroom-jupyterhub"
NAME=""; HOST=""; ADMIN=""; ASSUME_YES=0

bold() { printf '\033[1m%s\033[0m\n' "$*"; }
ok()   { printf '  \033[32m✔\033[0m %s\n' "$*"; }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; }
die()  { printf '  \033[31m✘ %s\033[0m\n' "$*"; exit 1; }
ask()  {
  local q=$1 d=${2:-}
  if [ "$ASSUME_YES" = 1 ]; then REPLY=$d; return; fi
  if [ -n "$d" ]; then printf '%s [%s]: ' "$q" "$d"; else printf '%s: ' "$q"; fi
  read -r REPLY < /dev/tty || true
  REPLY=${REPLY:-$d}
}

while [ $# -gt 0 ]; do
  case "$1" in
    --name) NAME=$2; shift 2 ;;
    --host) HOST=$2; shift 2 ;;
    --admin) ADMIN=$2; shift 2 ;;
    --dir)  DIR=$2; shift 2 ;;
    --yes|-y) ASSUME_YES=1; shift ;;
    -h|--help) sed -n '2,17p' "$0"; exit 0 ;;
    *) die "Unknown option: $1 (see --help)" ;;
  esac
done

echo; bold "Classroom JupyterHub ${KIT_VERSION} installer"; echo "  packaged by Robert Bakyayita"; echo

# ---------------------------------------------------------------- checks
bold "1/5  Checking this server"
[ "$(id -u)" = 0 ] || die "Please run as root:  sudo bash install.sh"

if ! command -v docker >/dev/null 2>&1; then
  warn "Docker is not installed."
  ask "Install Docker now using the official script? (y/n)" "y"
  [[ "$REPLY" =~ ^[Yy] ]] || die "Docker is required. Install it, then run this again."
  curl -fsSL https://get.docker.com | sh
fi
docker info >/dev/null 2>&1 || die "Docker is installed but not running. Start it:  systemctl start docker"
docker compose version >/dev/null 2>&1 || die "The Docker Compose plugin is missing. Install the package 'docker-compose-plugin'."
ok "Docker $(docker version --format '{{.Server.Version}}') with Compose"

ARCH=$(docker info --format '{{.Architecture}}' 2>/dev/null || uname -m)
ok "CPU architecture: $ARCH"

MEM_GB=$(awk '/MemTotal/ {printf "%d", $2/1024/1024 + 0.5}' /proc/meminfo 2>/dev/null || echo 0)
if   [ "$MEM_GB" -ge 8 ]; then ok "Memory: ${MEM_GB} GB"
elif [ "$MEM_GB" -ge 4 ]; then warn "Memory: ${MEM_GB} GB -- fine for small classes; 8 GB+ recommended."
else die "Memory: ${MEM_GB} GB -- JupyterHub needs at least 4 GB (about 1-2 GB per active user)."; fi

FREE_GB=$(df -Pk "$(dirname "$DIR")" 2>/dev/null | awk 'NR==2 {printf "%d", $4/1024/1024}' || true)
[ "${FREE_GB:-0}" -ge 20 ] && ok "Free disk: ${FREE_GB} GB" || warn "Free disk: ${FREE_GB:-?} GB -- 30 GB+ recommended (the notebook image is ~6 GB)."

port_busy() {
  if command -v ss >/dev/null 2>&1; then ss -ltnH "sport = :$1" 2>/dev/null | grep -q .
  else netstat -ltn 2>/dev/null | awk '{print $4}' | grep -qE "[:.]$1\$"; fi
}
BUSY=""
for p in 80 443; do
  if port_busy "$p" && ! docker ps --format '{{.Names}}' | grep -qx 'jupyterhub-caddy'; then BUSY="$BUSY $p"; fi
done
[ -z "$BUSY" ] && ok "Ports 80 and 443 are free" || die "Port(s)$BUSY are already in use by another program. Free them, then run this again."
for c in jupyterhub jupyterhub-caddy; do
  owner=$(docker inspect -f '{{index .Config.Labels "com.docker.compose.project.working_dir"}}' "$c" 2>/dev/null || true)
  if [ -n "$owner" ] && [ "$owner" != "$DIR" ]; then
    die "A Classroom JupyterHub container ($c) already exists from $owner. Stop it there first (cd $owner && ./manage.sh uninstall), or install into that folder with --dir $owner."
  fi
done

# ---------------------------------------------------------------- settings
echo; bold "2/5  Settings"
DEFAULT_IP=$(hostname -I 2>/dev/null | awk '{print $1}' || true)
if [ -f "$DIR/.env" ]; then
  ok "Existing installation found in $DIR -- keeping its settings."
  NAME=$(grep '^INSTITUTION_NAME=' "$DIR/.env" | cut -d= -f2- || true)
  HOST=$(grep -E '^(JUPYTERHUB_HOST|SITE_ADDRESS)=' "$DIR/.env" | head -1 | cut -d= -f2- || true)
  ADMIN=$(grep '^ADMIN_USERS=' "$DIR/.env" | cut -d= -f2- | cut -d, -f1 || true)
  EXISTING=1
else
  EXISTING=0
  [ -n "$NAME" ]  || { ask "Institution name" "Uganda Martyrs University, Nkozi"; NAME=$REPLY; }
  [ -n "$HOST" ]  || { ask "Web address users will open (domain name, or this server's IP)" "${DEFAULT_IP:-localhost}"; HOST=$REPLY; }
  [ -n "$ADMIN" ] || { ask "Administrator username" "admin"; ADMIN=$REPLY; }
fi
[ -n "$NAME" ] && [ -n "$HOST" ] || die "Institution name and web address are required."
[[ "$NAME" != *'"'* ]] || die "Please don't use double quotes in the institution name."
HOST=${HOST#http://}; HOST=${HOST#https://}; HOST=${HOST%%/*}
if [[ "$HOST" =~ ^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  LAN_IP=$HOST; warn "Using an IP address: browsers will show a one-time certificate warning. A domain name avoids this."
else
  LAN_IP=localhost
  RESOLVED=$(getent hosts "$HOST" 2>/dev/null | awk '{print $1; exit}' || true)
  [ -n "$RESOLVED" ] && ok "$HOST resolves to $RESOLVED" || warn "$HOST does not resolve yet. Create a DNS record pointing to this server, or HTTPS will not work."
fi
ok "Institution: $NAME"
ok "Address:     https://$HOST"

# ---------------------------------------------------------------- files
echo; bold "3/5  Preparing $DIR"
mkdir -p "$DIR"
if [ ! -f "$DIR/docker-compose.yml" ]; then
  if [ -f "$(dirname "$0")/docker-compose.yml" ] && [ "$(cd "$(dirname "$0")" && pwd)" != "$DIR" ]; then
    cp -r "$(dirname "$0")"/. "$DIR"/
  else
    curl -fsSL "$KIT_URL" | tar -xz --strip-components=1 -C "$DIR"
  fi
fi
cd "$DIR"
chmod +x manage.sh install.sh 2>/dev/null || true
ok "Kit files ready"

if [ "$EXISTING" = 0 ]; then
  cp .env.example .env
  sed -i \
    -e "s|^INSTITUTION_NAME=.*|INSTITUTION_NAME=${NAME//|/\\|}|" \
    -e "s|^JUPYTERHUB_HOST=.*|JUPYTERHUB_HOST=${HOST}|" \
    -e "s|^ADMIN_USERS=.*|ADMIN_USERS=$(echo "${ADMIN:-admin}" | tr 'A-Z' 'a-z')|" \
    -e "s|^COURSE_MATERIALS_DIR=.*|COURSE_MATERIALS_DIR=$DIR/course-materials|" \
    -e "s|^SUBMISSIONS_DIR=.*|SUBMISSIONS_DIR=$DIR/submissions|" \
    -e "s|^JUPYTERHUB_CRYPT_KEY=.*|JUPYTERHUB_CRYPT_KEY=$(head -c 32 /dev/urandom | od -An -tx1 | tr -d ' \n')|" \
    -e "s|^LAN_IP=.*|LAN_IP=${LAN_IP}|" .env
  chmod 600 .env
  ok "Settings saved to $DIR/.env (readable by root only)"
fi

# ---------------------------------------------------------------- start
mkdir -p course-materials submissions && chown -R 1000:100 course-materials submissions
[ -e course-materials/README.md ] || printf '# Course materials\n\nLecturers put files here for all students (read-only for students).\n' > course-materials/README.md
echo; bold "4/5  Downloading and starting (first time: ~3 GB download, a few minutes)"
docker compose pull -q
docker compose up -d
ok "Containers started"

echo; bold "5/5  Waiting for JupyterHub to be ready"
for i in $(seq 1 60); do
  docker exec jupyterhub python3 -c "import urllib.request; urllib.request.urlopen('http://localhost:8081/hub/api/')" >/dev/null 2>&1 && break
  printf '\r  ... %d min' $((i * 5 / 60)); sleep 5
done; echo
docker exec jupyterhub python3 -c "import urllib.request; urllib.request.urlopen('http://localhost:8081/hub/api/')" >/dev/null 2>&1 && ok "JupyterHub is ready" || warn "Not ready yet -- check:  ./manage.sh status"

ADMIN_LINE=""
AUTHMODE=$(grep '^AUTH_MODE=' .env | cut -d= -f2- || true)
ADMIN=$(grep '^ADMIN_USERS=' .env | cut -d= -f2- | cut -d, -f1)
if [ "${AUTHMODE:-local}" != sso ]; then
  PW=$(docker exec jupyterhub classroom-users ensure-admin "$ADMIN" 2>/dev/null || true)
  [ -n "$PW" ] && ADMIN_LINE="$ADMIN / $PW   (change it after signing in: Change Password in the menu)" || ADMIN_LINE="$ADMIN (already exists)"
fi

echo
bold "Done! Classroom JupyterHub is running."
echo "  Open:        https://$HOST"
[ -n "$ADMIN_LINE" ] && echo "  Admin:       $ADMIN_LINE"
echo "  Add users:   ./manage.sh add-users students.txt   (one student ID per line)"
echo "  Manage:      cd $DIR && ./manage.sh help"
echo
