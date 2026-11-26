#!/usr/bin/env bash
# Offline + online validation.
#  1. Always: compile and lint every Bicep file (no Azure login needed).
#  2. If logged in with `az login`: run a subscription-scope validation and a what-if preview.
set -euo pipefail
cd "$(dirname "$0")/.."

if command -v bicep >/dev/null 2>&1; then
  BICEP="bicep"
else
  BICEP="az bicep"
fi

echo "==> Building and linting Bicep"
$BICEP build infra/main.bicep --stdout > /dev/null
$BICEP lint infra/main.bicep
for f in infra/modules/*.bicep; do $BICEP lint "$f"; done
echo "    OK: templates compile and lint cleanly"

if az account show >/dev/null 2>&1; then
  : "${AZLAB_LOCATION:=centralindia}"
  echo "==> Validating against subscription: $(az account show --query name -o tsv)"
  az deployment sub validate \
    --location "$AZLAB_LOCATION" \
    --template-file infra/main.bicep \
    --parameters infra/main.bicepparam \
    --output none
  echo "==> What-if preview (no changes are made)"
  az deployment sub what-if \
    --location "$AZLAB_LOCATION" \
    --template-file infra/main.bicep \
    --parameters infra/main.bicepparam
else
  echo "==> Skipping Azure validation (run 'az login' to enable it)"
fi
