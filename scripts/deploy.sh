#!/usr/bin/env bash
# args: storage_account container release sha256 identity_resource_id
set -Eeuo pipefail
SA=$1 CT=$2 REL=$3 SHA=$4 ID=$5
ROOT=/srv/parcelpoint
[[ $REL =~ ^[A-Za-z0-9.-]+$ ]] || { echo "bad release name"; exit 1; }
PREV=$(readlink -f $ROOT/current || true)
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
az login --identity --resource-id "$ID" -o none
az storage blob download --auth-mode login --account-name "$SA" -c "$CT" -n "releases/$REL/parcelpoint.zip" -f "$tmp/p.zip" -o none
echo "$SHA  $tmp/p.zip" | sha256sum -c -
if [ ! -d "$ROOT/releases/$REL" ]; then
  rm -rf "$ROOT/releases/.new"; unzip -q "$tmp/p.zip" -d "$ROOT/releases/.new"
  chmod -R a+rX "$ROOT/releases/.new"; mv "$ROOT/releases/.new" "$ROOT/releases/$REL"
fi
switch() { ln -sfn "$1" $ROOT/next && mv -Tf $ROOT/next $ROOT/current; }
switch "$ROOT/releases/$REL"
if ! bash "$(dirname "$0")/verify.sh" "$REL"; then
  if [ -n "$PREV" ] && [ -d "$PREV" ]; then
    switch "$PREV"; bash "$(dirname "$0")/verify.sh" "$(basename "$PREV")" && echo "RESTORED $(basename "$PREV")"
  fi
  exit 1
fi
if [ -f /root/grafana-admin ]; then
  printf 'user = "admin:%s"\n' "$(cat /root/grafana-admin)" | curl -sS -o /dev/null -K - -H 'Content-Type: application/json' \
    -d "{\"text\":\"release $REL\",\"tags\":[\"release\"]}" http://127.0.0.1:3000/api/annotations || true
fi
echo "DEPLOY_OK $REL"
