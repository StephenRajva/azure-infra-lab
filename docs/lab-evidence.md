# Lab evidence log

Fill this in **only with results you actually observed**, and add screenshots to `docs/images/`.

| # | Check | How | Result / date | Screenshot |
|---|---|---|---|---|
| 1 | Templates compile and lint | `./scripts/validate.sh` (offline part) | | |
| 2 | What-if preview reviewed | `./scripts/validate.sh` (after `az login`) | | |
| 3 | Deployment succeeded | `./scripts/deploy.sh` → Subscription → Deployments | | |
| 4 | SSH works from admin IP only | `ssh azureuser@<publicIp>`; test from another network = blocked | | |
| 5 | nginx page loads | `curl http://<publicIp>` | | |
| 6 | Hub ↔ spoke peering Connected | `az network vnet peering list ...` | | |
| 7 | IP flow verify result | SOP-03 step 3 | | |
| 8 | Heartbeat + Perf data in Log Analytics | `01-vm-heartbeat.kql`, `02-cpu-memory-trend.kql` | | |
| 9 | CPU alert fired and emailed | `stress --cpu 1 --timeout 600` on the VM (`sudo apt install stress`) | | |
| 10 | NSG-change alert fired | edit an NSG rule description in the portal, then revert | | |
| 11 | On-demand backup completed | `./scripts/backup-check.sh` | | |
| 12 | File-level restore validated | SOP-02 step 3 | | |
| 13 | Budget and policy visible | Cost Management → Budgets; Policy → Assignments | | |
| 14 | Storage firewall blocks other IPs | try listing blobs from another network → denied | | |
| 15 | Teardown completed | `./scripts/destroy.sh`; resource group gone | | |

## Notes / issues met and how I fixed them
- 
