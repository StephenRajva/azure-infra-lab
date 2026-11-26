# SOP-03 · Connectivity troubleshooting (NSG / routing)

**Symptom examples:** "SSH times out", "web page not loading", "VM can't reach storage".

## Step-by-step
1. **Is the VM running?** `az vm get-instance-view -g rg-azlab-lab -n vm-azlab-app01 --query "instanceView.statuses[1].displayStatus"`
2. **Did my public IP change?** Compare `curl -s https://api.ipify.org` with the NSG rule source (`adminSourceIp`). Home and college IPs change often; this is the most common cause.
3. **Which NSG rule wins?** Use **IP flow verify**:
   ```bash
   az network watcher test-ip-flow -g rg-azlab-lab --vm vm-azlab-app01 \
     --direction Inbound --protocol TCP \
     --local 10.20.1.4:22 --remote <your-ip>:50000
   ```
   It returns *Allow/Deny* and the rule name. (Network Watcher is enabled automatically per region when a VNet is created.)
4. **Effective rules on the NIC:** `az network nic list-effective-nsg -g rg-azlab-lab -n nic-vm-azlab-app01`
5. **Effective routes:** `az network nic show-effective-route-table -g rg-azlab-lab -n nic-vm-azlab-app01 -o table`. Check that the peered hub prefix (10.10.0.0/16) appears with next hop *VNetPeering*.
6. **Peering state:** `az network vnet peering list -g rg-azlab-lab --vnet-name vnet-azlab-spoke-app -o table` must show **Connected** in both directions.
7. **Inside the VM:** `sudo ss -tlnp` (is nginx listening on :80?), `sudo ufw status` (OS firewall), `curl -I localhost`.
8. **Storage access denied from the VM?** Confirm the subnet has the `Microsoft.Storage` service endpoint and the storage firewall lists `snet-app`. Remember that shared-key access is disabled, so use `--auth-mode login` with an identity that has a *Storage Blob Data* role.

## Fix and record
Any NSG change must follow `docs/change-checklist.md`. The activity-log alert `alert-azlab-nsg-rule-change` will email the team, which is expected and serves as the audit trail.
