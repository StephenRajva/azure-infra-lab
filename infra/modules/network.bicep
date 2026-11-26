// Hub-spoke networking: two VNets, bidirectional peering, least-privilege NSGs,
// a reserved GatewaySubnet (for a future VPN gateway) and NSG logs to Log Analytics.

param prefix string
param location string
param tags object

@description('Admin public IP in CIDR form allowed to SSH into the app subnet.')
param adminSourceIp string

@description('Log Analytics workspace resource ID for NSG diagnostic logs.')
param workspaceId string

param hubAddressSpace string = '10.10.0.0/16'
param hubSharedSubnet string = '10.10.1.0/24'
param hubGatewaySubnet string = '10.10.255.0/27'
param spokeAddressSpace string = '10.20.0.0/16'
param spokeAppSubnet string = '10.20.1.0/24'

resource hubNsg 'Microsoft.Network/networkSecurityGroups@2024-01-01' = {
  name: 'nsg-${prefix}-hub-shared'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'Deny-Internet-Inbound'
        properties: {
          priority: 4000
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: 'Internet'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

resource appNsg 'Microsoft.Network/networkSecurityGroups@2024-01-01' = {
  name: 'nsg-${prefix}-spoke-app'
  location: location
  tags: tags
  properties: {
    securityRules: [
      {
        name: 'Allow-SSH-From-Admin-IP'
        properties: {
          description: 'SSH only from the administrator public IP.'
          priority: 100
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: adminSourceIp
          sourcePortRange: '*'
          destinationAddressPrefix: spokeAppSubnet
          destinationPortRange: '22'
        }
      }
      {
        name: 'Allow-HTTP-From-Admin-IP'
        properties: {
          description: 'Test web page (nginx) reachable only from the administrator IP.'
          priority: 110
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: adminSourceIp
          sourcePortRange: '*'
          destinationAddressPrefix: spokeAppSubnet
          destinationPortRange: '80'
        }
      }
      {
        name: 'Allow-HTTP-From-Hub'
        properties: {
          description: 'Shared services in the hub may reach the app tier on port 80.'
          priority: 120
          direction: 'Inbound'
          access: 'Allow'
          protocol: 'Tcp'
          sourceAddressPrefix: hubAddressSpace
          sourcePortRange: '*'
          destinationAddressPrefix: spokeAppSubnet
          destinationPortRange: '80'
        }
      }
      {
        name: 'Deny-All-Other-Inbound'
        properties: {
          description: 'Explicit deny overrides the default AllowVnetInBound rule (least privilege).'
          priority: 4000
          direction: 'Inbound'
          access: 'Deny'
          protocol: '*'
          sourceAddressPrefix: '*'
          sourcePortRange: '*'
          destinationAddressPrefix: '*'
          destinationPortRange: '*'
        }
      }
    ]
  }
}

resource hubVnet 'Microsoft.Network/virtualNetworks@2024-01-01' = {
  name: 'vnet-${prefix}-hub'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        hubAddressSpace
      ]
    }
    subnets: [
      {
        name: 'snet-shared'
        properties: {
          addressPrefix: hubSharedSubnet
          networkSecurityGroup: {
            id: hubNsg.id
          }
        }
      }
      {
        // Reserved for a future VPN gateway. NSGs are not supported on GatewaySubnet.
        name: 'GatewaySubnet'
        properties: {
          addressPrefix: hubGatewaySubnet
        }
      }
    ]
  }
}

resource spokeVnet 'Microsoft.Network/virtualNetworks@2024-01-01' = {
  name: 'vnet-${prefix}-spoke-app'
  location: location
  tags: tags
  properties: {
    addressSpace: {
      addressPrefixes: [
        spokeAddressSpace
      ]
    }
    subnets: [
      {
        name: 'snet-app'
        properties: {
          addressPrefix: spokeAppSubnet
          networkSecurityGroup: {
            id: appNsg.id
          }
          serviceEndpoints: [
            {
              service: 'Microsoft.Storage'
            }
          ]
        }
      }
    ]
  }
}

resource hubToSpoke 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-01-01' = {
  parent: hubVnet
  name: 'peer-hub-to-spoke'
  properties: {
    remoteVirtualNetwork: {
      id: spokeVnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

resource spokeToHub 'Microsoft.Network/virtualNetworks/virtualNetworkPeerings@2024-01-01' = {
  parent: spokeVnet
  name: 'peer-spoke-to-hub'
  properties: {
    remoteVirtualNetwork: {
      id: hubVnet.id
    }
    allowVirtualNetworkAccess: true
    allowForwardedTraffic: true
    allowGatewayTransit: false
    useRemoteGateways: false
  }
}

resource appNsgDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: appNsg
  name: 'nsg-to-law'
  properties: {
    workspaceId: workspaceId
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
      }
    ]
  }
}

resource hubNsgDiagnostics 'Microsoft.Insights/diagnosticSettings@2021-05-01-preview' = {
  scope: hubNsg
  name: 'nsg-to-law'
  properties: {
    workspaceId: workspaceId
    logs: [
      {
        categoryGroup: 'allLogs'
        enabled: true
      }
    ]
  }
}

output hubVnetId string = hubVnet.id
output spokeVnetId string = spokeVnet.id
output appSubnetId string = '${spokeVnet.id}/subnets/snet-app'
output appNsgName string = appNsg.name
