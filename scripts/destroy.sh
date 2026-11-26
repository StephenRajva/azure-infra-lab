#!/usr/bin/env bash
# Tear down the lab so it stops costing money.
# Order matters: backup protection must be removed before the vault/resource group can be deleted.
set -euo pipefail
RG="${1:-rg-azlab-lab}"
VAULT="${2:-rsv-azlab}"
VM="${3:-vm-azlab-app01}"
PREFIX="${4:-azlab}"

read -r -p "This deletes resource group '$RG' and all lab resources. Type the RG name to confirm: " CONFIRM
[[ "$CONFIRM" == "$RG" ]] || { echo "Aborted."; exit 1; }

if az backup vault show -g "$RG" -n "$VAULT" >/dev/null 2>&1; then
  echo "==> Stopping backup and deleting backup data"
  az backup protection disable \
    --resource-group "$RG" --vault-name "$VAULT" \
    --container-name "iaasvmcontainer;iaasvmcontainerv2;${RG};${VM}" \
    --item-name "vm;iaasvmcontainerv2;${RG};${VM}" \
    --backup-management-type AzureIaasVM --workload-type VM \
    --delete-backup-data true --yes || true
fi

echo "==> Removing subscription activity-log diagnostic setting"
az monitor diagnostic-settings subscription delete --name "activitylog-to-${PREFIX}-law" --yes || true

echo "==> Deleting resource group $RG (runs in the background)"
az group delete --name "$RG" --yes --no-wait
echo "    Check progress with: az group show -n $RG"
