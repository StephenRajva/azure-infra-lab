# SOP-01 · Alert triage (CPU high / heartbeat missing)

**Scope:** `alert-vm-azlab-app01-cpu-high` and heartbeat gaps found with `queries/log-analytics/01-vm-heartbeat.kql`.
**Access needed:** Reader on the resource group (Contributor only if a fix is approved).

## 1. Acknowledge
1. Open the alert email or **Azure Monitor → Alerts** and note the fired time, severity and resource.
2. Record it in the ticket: alert name, time (IST), current status.

## 2. Confirm the signal
| Check | Where | Command / query |
|---|---|---|
| Is CPU still high? | VM → Metrics → *Percentage CPU* | `az monitor metrics list --resource <vmId> --metric "Percentage CPU" --interval PT5M -o table` |
| Is the agent reporting? | Log Analytics | `01-vm-heartbeat.kql` |
| What is using CPU? | SSH to the VM | `top -o %CPU`, `systemctl status nginx` |
| Recent changes? | Log Analytics | `04-nsg-and-rbac-changes.kql`, VM → Activity log |

## 3. Decide
- **Transient spike** (< 10 minutes, back to normal): close the ticket with the evidence.
- **Sustained, known process:** document it and propose resizing or tuning through a change request (`docs/change-checklist.md`).
- **Agent not reporting, VM running:** `sudo systemctl status azuremonitoragent`; check the DCR association in the portal (VM → Monitoring → Data collection rules).
- **VM not running / unreachable:** check *Resource health* and *Boot diagnostics → Serial log*; escalate to the senior engineer.

## 4. Close
Note the root cause, the actions taken and the evidence (screenshots or query output) in the ticket. Update this SOP if a step was missing.
