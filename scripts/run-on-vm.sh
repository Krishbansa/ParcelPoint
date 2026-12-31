#!/usr/bin/env bash
# Runs on the runner: send scripts to the VM and require the success marker.
# args: release sha256
set -Eeuo pipefail
B64=$(tar cz scripts monitoring | base64 -w0)
cat >remote.sh <<EOF
set -e
rm -rf /opt/parcelpoint && mkdir -p /opt/parcelpoint && cd /opt/parcelpoint
echo $B64 | base64 -d | tar xz
bash scripts/bootstrap.sh >/var/log/parcelpoint-bootstrap.log 2>&1 || { tail -30 /var/log/parcelpoint-bootstrap.log; exit 1; }
bash scripts/deploy.sh '$STORAGE_ACCOUNT' '$ARTIFACT_CONTAINER' '$1' '$2' '$VM_IDENTITY_ID' 2>&1
EOF
az vm run-command invoke -g "$RG" -n "$VM_NAME" --command-id RunShellScript --scripts @remote.sh \
  --query 'value[0].message' -o tsv | tee smoke.txt
grep -qF "DEPLOY_OK $1" smoke.txt
