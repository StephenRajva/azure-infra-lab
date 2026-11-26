// Storage account locked down to the app subnet (service endpoint) and the admin IP.

param prefix string
param location string
param tags object

@description('Subnet allowed through the storage firewall (via the Microsoft.Storage service endpoint).')
param allowedSubnetId string

@description('Admin public IP in CIDR form; /32 is converted to a single-IP rule as the storage firewall requires.')
param adminSourceIp string

var storageName = take(toLower('st${prefix}${uniqueString(resourceGroup().id)}'), 24)
var adminIp = replace(adminSourceIp, '/32', '')

resource storageAccount 'Microsoft.Storage/storageAccounts@2023-05-01' = {
  name: storageName
  location: location
  tags: tags
  sku: {
    name: 'Standard_LRS'
  }
  kind: 'StorageV2'
  properties: {
    accessTier: 'Hot'
    minimumTlsVersion: 'TLS1_2'
    supportsHttpsTrafficOnly: true
    allowBlobPublicAccess: false
    allowSharedKeyAccess: false // use Entra ID (az ... --auth-mode login) instead of account keys
    networkAcls: {
      defaultAction: 'Deny'
      bypass: 'AzureServices'
      virtualNetworkRules: [
        {
          id: allowedSubnetId
          action: 'Allow'
        }
      ]
      ipRules: [
        {
          value: adminIp
          action: 'Allow'
        }
      ]
    }
  }
}

resource blobService 'Microsoft.Storage/storageAccounts/blobServices@2023-05-01' = {
  parent: storageAccount
  name: 'default'
  properties: {
    deleteRetentionPolicy: {
      enabled: true
      days: 7
    }
    containerDeleteRetentionPolicy: {
      enabled: true
      days: 7
    }
  }
}

resource opsContainer 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-05-01' = {
  parent: blobService
  name: 'ops-artifacts'
  properties: {
    publicAccess: 'None'
  }
}

output storageAccountName string = storageAccount.name
output storageAccountId string = storageAccount.id
