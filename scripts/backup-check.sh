#!/usr/bin/env bash
# Trigger an on-demand VM backup, then list jobs and recovery points (see docs/SOP-02).
set -euo pipefail
RG="${1:-rg-azlab-lab}"
VAULT="${2:-rsv-azlab}"
VM="${3:-vm-azlab-app01}"

CONTAINER="iaasvmcontainer;iaasvmcontainerv2;${RG};${VM}"
ITEM="vm;iaasvmcontainerv2;${RG};${VM}"
RETAIN_UNTIL=$(date -u -d "+7 days" +%d-%m-%Y 2>/dev/null || date -u -v+7d +%d-%m-%Y)

echo "==> Starting on-demand backup (retain until $RETAIN_UNTIL)"
az backup protection backup-now \
  --resource-group "$RG" --vault-name "$VAULT" \
  --container-name "$CONTAINER" --item-name "$ITEM" \
  --backup-management-type AzureIaasVM --workload-type VM \
  --retain-until "$RETAIN_UNTIL" -o table

echo "==> Recent backup jobs"
az backup job list --resource-group "$RG" --vault-name "$VAULT" \
  --query "[].{operation:properties.operation, status:properties.status, start:properties.startTime}" -o table

echo "==> Recovery points (appear after the job completes)"
az backup recoverypoint list --resource-group "$RG" --vault-name "$VAULT" \
  --container-name "$CONTAINER" --item-name "$ITEM" \
  --backup-management-type AzureIaasVM --workload-type VM \
  --query "[].{name:name, time:properties.recoveryPointTime, type:properties.recoveryPointType}" -o table || true
