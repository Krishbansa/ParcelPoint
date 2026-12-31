#!/usr/bin/env bash
set -Eeuo pipefail
REL=$1
systemctl is-active --quiet nginx
for p in / /health.json /version.json /app.js /parcels.js /styles.css; do
  curl -fsS --retry 5 --retry-connrefused -o /dev/null "http://127.0.0.1$p"
  echo "200 $p"
done
curl -fsS http://127.0.0.1/version.json | grep -F "\"release\": \"$REL\""
