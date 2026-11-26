# SOP-02 · Backup and restore validation

**Goal:** prove the VM backup is not just *configured* but *restorable*. Use the lab (non-production) environment only.

## 1. Verify protection
```bash
az backup item list -g rg-azlab-lab -v rsv-azlab -o table
```
Expected: `vm-azlab-app01`, protection status **Healthy**, policy `policy-daily-7d`.

## 2. Take an on-demand backup
```bash
./scripts/backup-check.sh rg-azlab-lab rsv-azlab vm-azlab-app01
```
Wait until the job shows **Completed** (`az backup job list ... -o table`). The first backup can take 30+ minutes.

## 3. Restore test (file-level, lowest risk)
1. Portal → Recovery Services vault → Backup items → Azure Virtual Machine → `vm-azlab-app01` → **File Recovery**.
2. Select the latest recovery point and download the script.
3. Run the script on the VM (it mounts the recovery point as a disk), copy `/var/www/html/index.html` from the mounted recovery volume, then **Unmount disks** in the portal.
4. Compare the recovered file with the live file (`diff`).

## 4. (Optional) Full restore to a new VM
Restore → *Create new* VM → new name such as `vm-azlab-restore01` in the same resource group. Confirm it boots and nginx serves the page, then **delete the restored VM** to stop charges.

## 5. Record evidence
Fill in the backup section of `docs/lab-evidence.md`: job ID, recovery point time, restore type, result, and the time the restore took.
