# Architecture

```mermaid
flowchart LR
    admin([Admin laptop<br/>adminSourceIp/32])

    subgraph RG["Resource group: rg-azlab-lab (tags: project, environment, owner, managedBy)"]
        subgraph HUB["vnet-azlab-hub 10.10.0.0/16"]
            shared["snet-shared 10.10.1.0/24<br/>NSG: deny Internet inbound"]
            gw["GatewaySubnet 10.10.255.0/27<br/>(reserved for VPN gateway)"]
        end
        subgraph SPOKE["vnet-azlab-spoke-app 10.20.0.0/16"]
            app["snet-app 10.20.1.0/24<br/>NSG: SSH/HTTP from admin IP,<br/>HTTP from hub, deny all else<br/>Service endpoint: Microsoft.Storage"]
            vm["vm-azlab-app01<br/>Ubuntu 22.04 · B1s · SSH key only<br/>Managed identity · nginx<br/>Azure Monitor Agent"]
        end
        st[("Storage account<br/>TLS 1.2 · no public blob<br/>firewall: snet-app + admin IP")]
        law[("Log Analytics<br/>log-azlab · 30-day retention")]
        dcr["Data collection rule<br/>perf counters + syslog"]
        ag["Action group<br/>email"]
        rsv[("Recovery Services vault<br/>daily backup · 7-day retention")]
        gov["Governance<br/>Budget · Allowed-locations policy<br/>Reader RBAC (Entra group) · NSG-change alert"]
    end

    admin -- "SSH 22 / HTTP 80" --> vm
    HUB <-- "VNet peering" --> SPOKE
    vm --- app
    app -- "service endpoint" --> st
    vm -- "AMA" --> dcr --> law
    vm -. "CPU > 80% alert" .-> ag
    vm -- "daily backup" --> rsv
    gov -. "NSG rule change alert" .-> ag
```

## Design decisions

| Decision | Why |
|---|---|
| Hub-spoke instead of one VNet | Mirrors how enterprises separate shared services (hub) from workloads (spokes); peering and NSG reasoning are common interview topics. |
| Explicit `Deny-All-Other-Inbound` at priority 4000 | Default rules allow all VNet traffic (`AllowVnetInBound`, priority 65000). An explicit deny makes the allowed paths deliberate (least privilege). |
| SSH key only, source-IP restricted | Removes password brute-force risk; the NSG limits exposure to one address. Azure Bastion is more secure but too costly for a free-tier lab (documented as an upgrade). |
| GatewaySubnet reserved, no gateway deployed | A VPN gateway costs money every hour. Reserving the subnet shows the design without the cost. |
| Storage: service endpoint + firewall, shared-key access off | Data access is limited to the app subnet and the admin IP, and must use Microsoft Entra ID instead of account keys. |
| Azure Monitor Agent + DCR (not the legacy Log Analytics agent) | The legacy MMA/OMS agent is retired; AMA with data collection rules is the current approach. |
| LRS backup storage, soft delete disabled | Lab cost control and clean teardown only. In production keep soft delete on and choose GRS/ZRS as required. |
| Budget + allowed-locations policy + tags | Basic cost and governance controls that every customer environment needs. |
| Bicep modules + CI lint/build | Repeatable, reviewable infrastructure; the pipeline catches template errors before deployment. |
