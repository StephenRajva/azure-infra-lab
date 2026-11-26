// Example parameters. Secrets and personal values are read from environment variables,
// so nothing sensitive is committed to Git. See scripts/deploy.sh.
using './main.bicep'

param prefix = 'azlab'
param location = readEnvironmentVariable('AZLAB_LOCATION', 'centralindia')
param environment = 'lab'
param ownerTag = readEnvironmentVariable('AZLAB_OWNER', 'stephen')
param alertEmail = readEnvironmentVariable('AZLAB_ALERT_EMAIL', '')
param adminUsername = 'azureuser'
param sshPublicKey = readEnvironmentVariable('AZLAB_SSH_PUBLIC_KEY', '')
param adminSourceIp = readEnvironmentVariable('AZLAB_ADMIN_IP', '')
param vmSize = 'Standard_B1s'
param monthlyBudget = 10
param readerGroupObjectId = readEnvironmentVariable('AZLAB_READER_GROUP_ID', '')
param deployBackup = true
