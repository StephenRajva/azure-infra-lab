# Interview notes: questions this project should prepare you for

**NSG rule evaluation?** Rules are processed by priority (lowest number first) and the first match wins. Inbound traffic is evaluated by the subnet NSG and then the NIC NSG; outbound in the reverse order. Default rules sit at 65000–65500.

**Why the explicit deny at 4000?** The default `AllowVnetInBound` rule would let anything in either peered VNet reach the VM. The explicit deny means only the three deliberate allow rules apply.

**Is VNet peering transitive?** No. If a second spoke were added, spoke-to-spoke traffic would need an NVA or Azure Firewall in the hub with user-defined routes (UDRs), or Azure Virtual WAN.

**Why reserve GatewaySubnet?** A VPN or ExpressRoute gateway must live in a subnet named exactly `GatewaySubnet` (/27 or larger recommended), and NSGs aren't supported on it.

**Service endpoint vs private endpoint?** A service endpoint keeps traffic to the storage *public* endpoint on the Azure backbone and lets the firewall trust the subnet. A private endpoint gives storage a *private IP* inside the VNet (it also needs private DNS) and is stronger but costs more.

**Why turn off shared-key access?** Account keys grant full access and are easy to leak. Entra ID with RBAC (for example *Storage Blob Data Reader*) gives auditable, least-privilege access.

**AMA vs legacy agent?** The Log Analytics (MMA/OMS) agent is retired. AMA uses data collection rules, so one rule can target many VMs and filter what is collected.

**Metric alert vs activity-log alert vs log alert?** Metric = numeric platform metrics (CPU). Activity log = control-plane events (who changed an NSG). Log alert = a KQL query on a schedule (for example, a missing heartbeat).

**RBAC scope?** Management group → subscription → resource group → resource; assignments inherit downward. The lab assigns *Reader* at resource-group scope to a group (not to individuals), so access is managed through group membership.

**Backup vs snapshot?** A snapshot is a point-in-time disk copy you manage yourself. Azure Backup adds policies, retention, application-consistent recovery points, file-level restore and central monitoring.

**What would you change for production?** Bastion instead of a public IP; soft delete and GRS on the vault; private endpoints; Defender for Cloud; resource locks; separate subscriptions per environment; pipeline deployment with approvals (GitHub Actions + OIDC federated credentials).

**Things to be honest about:** describe only what you have actually deployed and observed (see `lab-evidence.md`). Say "I haven't done X yet, but here is how I would approach it" where that's the truth.
