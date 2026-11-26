# Azure Infrastructure Lab (Bicep)

![validate-bicep](https://github.com/StephenRajva/azure-infra-lab/actions/workflows/validate.yml/badge.svg)

A small, repeatable **Microsoft Azure hub-spoke environment defined as code (Bicep)**. It covers the day-to-day building blocks of an Azure infrastructure role: networking, a Linux VM, secure storage, Azure Monitor and Log Analytics, Azure Backup, RBAC, Azure Policy and cost controls. It also includes runbooks (SOPs) for alert triage, restore validation and connectivity troubleshooting.

**Author:** Stephen Raj V.A. · [LinkedIn](https://linkedin.com/in/stephenrajva)

---

## What it deploys

| Area | Resources | Key settings |
|---|---|---|
| **Networking** | Hub VNet (10.10.0.0/16), spoke VNet (10.20.0.0/16), bidirectional peering, 2 NSGs, reserved `GatewaySubnet` | SSH/HTTP only from your IP, HTTP from the hub, explicit deny-all; storage service endpoint |
| **Compute** | Ubuntu 22.04 VM (`Standard_B1s`), NIC, Standard static public IP | SSH-key-only login, system-assigned managed identity, nginx test page via cloud-init, boot diagnostics |
| **Storage** | StorageV2 (LRS) + private container | TLS 1.2, HTTPS only, no public blob access, shared-key access disabled, firewall = app subnet + your IP, 7-day soft delete |
| **Monitoring** | Log Analytics workspace, Azure Monitor Agent, data collection rule, action group | CPU, memory, disk and network counters + auth/daemon/kern syslog; CPU > 80% metric alert; subscription Activity Log → workspace; NSG logs |
| **Backup** | Recovery Services vault, daily policy, VM protection | 7-day retention, LRS backup storage, restore-validation SOP |
| **Governance** | Budget, Azure Policy assignment, RBAC role assignment, activity-log alert | Monthly budget alerts (80% actual / 100% forecast), allowed-locations policy, Reader for an Entra ID group, alert on NSG rule changes, standard tags |

Architecture diagram and design decisions: **[docs/architecture.md](docs/architecture.md)**

## Repository layout
```
infra/
  main.bicep              # subscription-scope entry point (creates the resource group)
  main.bicepparam         # parameters; secrets come from environment variables
  modules/                # network, vm, storage, monitoring, backup, governance
scripts/
  validate.sh             # build + lint (offline), validate + what-if (online)
  deploy.sh / deploy.ps1  # deploy with Azure CLI or PowerShell (Az module)
  backup-check.sh         # on-demand backup, jobs and recovery points
  destroy.sh              # safe teardown (removes backup protection first)
queries/
  log-analytics/*.kql     # heartbeat, CPU/memory trend, failed SSH, NSG/RBAC change audit
  resource-graph/*.kql    # tag and cost inventory
docs/                     # architecture, SOPs, change checklist, cost & tagging, evidence log
.github/workflows/        # CI: Bicep build + lint on every push
```

## Quick start

**Prerequisites:** an Azure subscription (a free account works; you need *Owner* to create the policy and role assignments), [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) with Bicep (`az bicep install`), and an SSH key (`ssh-keygen -t ed25519`).

```bash
git clone https://github.com/StephenRajva/azure-infra-lab.git
cd azure-infra-lab
az login

export AZLAB_ALERT_EMAIL="you@example.com"
export AZLAB_SSH_PUBLIC_KEY="$(cat ~/.ssh/id_ed25519.pub)"
export AZLAB_ADMIN_IP="$(curl -s https://api.ipify.org)/32"
# optional: export AZLAB_LOCATION=centralindia AZLAB_READER_GROUP_ID=<entra-group-object-id>

./scripts/validate.sh     # build, lint, validate, what-if
./scripts/deploy.sh       # deploy (about 10–15 minutes)
ssh azureuser@<vmPublicIp from deployment-outputs.json>
curl http://<vmPublicIp>
```

Then work through **[docs/lab-evidence.md](docs/lab-evidence.md)** (alerts, KQL queries, backup and restore test) and **tear everything down**:

```bash
./scripts/destroy.sh rg-azlab-lab rsv-azlab vm-azlab-app01 azlab
```

## Cost
The lab avoids hourly-billed services (VPN gateway, Bastion, Azure Firewall) and includes a budget, a 1 GB/day Log Analytics cap and small SKUs. It is **not guaranteed free**: the VM, public IP, backup and log ingestion can incur small charges depending on your offer and region. See **[docs/cost-and-tagging.md](docs/cost-and-tagging.md)**, and destroy the lab after each session.

## Runbooks
- [SOP-01 · Alert triage](docs/SOP-01-alert-triage.md)
- [SOP-02 · Backup and restore validation](docs/SOP-02-backup-and-restore-validation.md)
- [SOP-03 · Connectivity (NSG / routing) troubleshooting](docs/SOP-03-nsg-connectivity-troubleshooting.md)
- [Change checklist](docs/change-checklist.md)

## Project status
| Item | Status |
|---|---|
| Bicep templates compile and lint with zero warnings (Bicep CLI 0.49.2) | ✅ |
| CI workflow (build + lint on push) | ✅ |
| Deployed to an Azure subscription and verified | ⏳ in progress, see [lab-evidence.md](docs/lab-evidence.md) |
| Restore test completed | ⏳ |

## Roadmap
- Azure Bastion option instead of a public IP
- Private endpoint + private DNS zone for storage
- Log-based alert for a missing heartbeat (scheduled query rule)
- GitHub Actions deployment with OIDC federated credentials and a manual approval gate
- Terraform version of the same environment

## Learning path
The lab maps to the **Microsoft Azure Fundamentals (AZ-900)** and **Azure Administrator (AZ-104)** learning paths: networking, compute, storage, monitoring, backup, identity and governance.

## License
[MIT](LICENSE)
