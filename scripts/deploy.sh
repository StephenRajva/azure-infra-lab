#!/usr/bin/env bash
# Deploy the lab to the currently selected Azure subscription.
# Required environment variables (nothing sensitive is stored in the repo):
#   AZLAB_ALERT_EMAIL     email for alerts and budget notifications
#   AZLAB_SSH_PUBLIC_KEY  your SSH public key text (e.g. "$(cat ~/.ssh/id_ed25519.pub)")
#   AZLAB_ADMIN_IP        your public IP in CIDR form, e.g. 203.0.113.10/32
# Optional: AZLAB_LOCATION (default centralindia), AZLAB_OWNER, AZLAB_READER_GROUP_ID
set -euo pipefail
cd "$(dirname "$0")/.."

: "${AZLAB_ALERT_EMAIL:?Set AZLAB_ALERT_EMAIL}"
: "${AZLAB_SSH_PUBLIC_KEY:?Set AZLAB_SSH_PUBLIC_KEY}"
: "${AZLAB_ADMIN_IP:?Set AZLAB_ADMIN_IP (tip: curl -s https://api.ipify.org)}"
: "${AZLAB_LOCATION:=centralindia}"
export AZLAB_LOCATION

az account show --query "{subscription:name, user:user.name}" -o table

DEPLOYMENT_NAME="azlab-$(date +%Y%m%d-%H%M%S)"
echo "==> Deploying $DEPLOYMENT_NAME to $AZLAB_LOCATION"
az deployment sub create \
  --name "$DEPLOYMENT_NAME" \
  --location "$AZLAB_LOCATION" \
  --template-file infra/main.bicep \
  --parameters infra/main.bicepparam \
  --query properties.outputs -o json | tee deployment-outputs.json

echo "==> Done. Outputs saved to deployment-outputs.json (git-ignored)."
echo "    Next: follow docs/lab-evidence.md to verify and capture evidence."
