# Cost and tagging

## Cost guard-rails built into the lab
- **Budget** `budget-azlab-monthly` (default 10 in your billing currency): email at 80% actual and 100% forecast.
- **Log Analytics daily cap**: 1 GB/day, with 30-day retention.
- **Small SKUs**: `Standard_B1s` VM, StandardSSD OS disk, LRS storage, LRS backup storage.
- **Expensive services deliberately not deployed**: VPN gateway, Azure Bastion, Azure Firewall (each bills hourly).

> Pricing and free-account allowances change, so check the Azure pricing calculator and your free-account terms before deploying. The VM, its public IP, backup and Log Analytics ingestion can all incur small charges.

## Habits
1. Deploy, verify, capture evidence, then **run `./scripts/destroy.sh` the same day**.
2. To pause instead of destroying: `az vm deallocate -g rg-azlab-lab -n vm-azlab-app01`. A *stopped* (not deallocated) VM still bills for compute.
3. Review **Cost Management → Cost analysis**, grouped by resource and filtered by tag `project = azure-infra-lab`.

## Tagging standard
| Tag | Example | Purpose |
|---|---|---|
| `project` | azure-infra-lab | Cost grouping |
| `environment` | lab | Separates lab, dev and prod |
| `owner` | stephen | Who to contact |
| `managedBy` | bicep | Signals "change it in code, not in the portal" |

Find untagged or mis-tagged resources with `queries/resource-graph/tag-and-cost-inventory.kql`.
