#!/usr/bin/env bash
set -Eeuo pipefail

REL="${1:?Release required}"
SHA="${2:?SHA-256 required}"

[[ "$REL" =~ ^[A-Za-z0-9.-]+$ ]]
[[ "$SHA" =~ ^[a-f0-9]{64}$ ]]

: "${RG:?}"
: "${VM_NAME:?}"
: "${STORAGE_ACCOUNT:?}"
: "${ARTIFACT_CONTAINER:?}"
: "${VM_IDENTITY_ID:?}"

B64=$(tar cz scripts monitoring | base64 -w0)

REMOTE_SCRIPT=$(mktemp)
trap 'rm -f "$REMOTE_SCRIPT"' EXIT

cat > "$REMOTE_SCRIPT" <<EOF
#!/usr/bin/env bash
set -Eeuo pipefail

mkdir -p /opt/parcelpoint
cd /opt/parcelpoint

echo "$B64" | base64 -d | tar xz

bash scripts/bootstrap.sh > /var/log/parcelpoint-bootstrap.log 2>&1 || {
    tail -50 /var/log/parcelpoint-bootstrap.log
    exit 1
}

bash scripts/deploy.sh \\
    "$STORAGE_ACCOUNT" \\
    "$ARTIFACT_CONTAINER" \\
    "$REL" \\
    "$SHA" \\
    "$VM_IDENTITY_ID"
EOF

az vm run-command invoke \
    --resource-group "$RG" \
    --name "$VM_NAME" \
    --command-id RunShellScript \
    --scripts @"$REMOTE_SCRIPT" \
    --query 'value[0].message' \
    --output tsv | tee smoke.txt

grep -qF "DEPLOY_OK $REL" smoke.txt

echo "DEPLOYMENT_VERIFIED"