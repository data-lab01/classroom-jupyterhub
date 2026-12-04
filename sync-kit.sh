#!/usr/bin/env bash
# Maintainer helper: copy the deployment kit into hub/kit/ before building the hub image.
set -e; cd "$(dirname "$0")"
rm -rf hub/kit && mkdir -p hub/kit
cp -r docker-compose.yml Caddyfile .env.example install.sh manage.sh README.md CHANGELOG.md LICENSE docs hub/kit/
echo "hub/kit/ updated"
