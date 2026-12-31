#!/usr/bin/env bash
set -Eeuo pipefail

REL="${1:?Release required}"

systemctl is-active --quiet nginx

for path in \
    / \
    /health.json \
    /version.json \
    /app.js \
    /parcels.js \
    /styles.css
do
    curl -fsS \
        --retry 5 \
        --retry-connrefused \
        -o /dev/null \
        "http://127.0.0.1$path"

    echo "HTTP_OK $path"
done

python3 - "$REL" <<'PY'
import json
import sys
import urllib.request

expected = sys.argv[1]

with urllib.request.urlopen(
    "http://127.0.0.1/version.json",
    timeout=10
) as response:
    data = json.load(response)

if data.get("release") != expected:
    raise SystemExit("Release verification failed")

print("VERSION_OK", expected)
PY