// ---------------------------------------------------------------------------
// Azure Infrastructure Lab — entry point (subscription scope)
// Creates one resource group and deploys a small hub-spoke environment with
// networking, a Linux VM, storage, monitoring, backup and governance controls.
// ---------------------------------------------------------------------------
targetScope = 'subscription'

@description('Short prefix used in resource names (3–8 lowercase letters/numbers).')
@minLength(3)
@maxLength(8)
param prefix string = 'azlab'

@description('Azure region for all regional resources.')
param location string = 'centralindia'

@description('Environment label used in names and tags.')
@allowed([
  'lab'
  'dev'
])
param environment string = 'lab'

@description('Value for the "owner" tag (your name or alias).')
param ownerTag string

@description('Email address that receives alert and budget notifications.')
param alertEmail string

@description('Admin username for the Linux VM.')
param adminUsername string = 'azureuser'

@secure()
@description('SSH public key (contents of ~/.ssh/id_ed25519.pub or id_rsa.pub). Never commit this value.')
param sshPublicKey string

@description('Your public IPv4 address in CIDR form, e.g. 203.0.113.10/32. Only this address may SSH to the VM.')
param adminSourceIp string

@description('VM size. Standard_B1s is eligible for the Azure free account in most regions — verify current terms.')
param vmSize string = 'Standard_B1s'

@description('Monthly budget for the resource group, in the billing currency.')
param monthlyBudget int = 10

@description('Budget start date: first day of the current month (computed automatically).')
param budgetStartDate string = '${utcNow('yyyy-MM')}-01T00:00:00Z'

@description('Object ID of a Microsoft Entra ID group that should get Reader on the resource group. Leave empty to skip.')
param readerGroupObjectId string = ''

@description('Deploy Azure Backup for the VM (Recovery Services vault + daily policy).')
param deployBackup bool = true

var tags = {
  project: 'azure-infra-lab'
  environment: environment
  owner: ownerTag
  managedBy: 'bicep'
}

var rgName = 'rg-${prefix}-${environment}'

resource rg 'Microsoft.Resources/resourceGroups@2024-03-01' = {
  name: rgName
  location: location
  tags: tags
}

module monitoring 'modules/monitoring.bicep' = {
  scope: rg
  name: 'monitoring'
  params: {
    prefix: prefix
    location: location
    tags: tags
    alertEmail: alertEmail
  }
}

module network 'modules/network.bicep' = {
  scope: rg
  name: 'network'
  params: {
    prefix: prefix
    location: location
    tags: tags
    adminSourceIp: adminSourceIp
    workspaceId: monitoring.outputs.workspaceId
  }
}

module storage 'modules/storage.bicep' = {
  scope: rg
  name: 'storage'
  params: {
    prefix: prefix
    location: location
    tags: tags
    allowedSubnetId: network.outputs.appSubnetId
    adminSourceIp: adminSourceIp
  }
}

module vm 'modules/vm.bicep' = {
  scope: rg
  name: 'vm'
  params: {
    prefix: prefix
    location: location
    tags: tags
    subnetId: network.outputs.appSubnetId
    adminUsername: adminUsername
    sshPublicKey: sshPublicKey
    vmSize: vmSize
    dataCollectionRuleId: monitoring.outputs.dataCollectionRuleId
    actionGroupId: monitoring.outputs.actionGroupId
  }
}

module backup 'modules/backup.bicep' = if (deployBackup) {
  scope: rg
  name: 'backup'
  params: {
    prefix: prefix
    location: location
    tags: tags
    vmName: vm.outputs.vmName
  }
}

module governance 'modules/governance.bicep' = {
  scope: rg
  name: 'governance'
  params: {
    prefix: prefix
    tags: tags
    alertEmail: alertEmail
    monthlyBudget: monthlyBudget
    budgetStartDate: budgetStartDate
    allowedLocations: [
      location
    ]
    readerGroupObjectId: readerGroupObjectId
    actionGroupId: monitoring.outputs.actionGroupId
  }
}

// Send the subscription Activity Log to Log Analytics (who changed what, and when).
resource activityLogToWorkspace 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  name: 'activitylog-to-${prefix}-law'
  properties: {
    workspaceId: monitoring.outputs.workspaceId
    logs: [
      {
        category: 'Administrative'
        enabled: true
      }
      {
        category: 'Security'
        enabled: true
      }
      {
        category: 'Alert'
        enabled: true
      }
      {
        category: 'Policy'
        enabled: true
      }
    ]
  }
}

output resourceGroupName string = rg.name
output vmName string = vm.outputs.vmName
output vmPublicIp string = vm.outputs.publicIp
output vmPrivateIp string = vm.outputs.privateIp
output storageAccountName string = storage.outputs.storageAccountName
output logAnalyticsWorkspace string = monitoring.outputs.workspaceName
output recoveryVaultName string = deployBackup ? backup!.outputs.vaultName : 'not-deployed'
