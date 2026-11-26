// Governance: resource-group budget, allowed-locations policy, optional Reader RBAC for an
// Entra ID group, and an activity-log alert when NSG rules change (change-management audit).

param prefix string
param tags object
param alertEmail string
param monthlyBudget int
param budgetStartDate string
param allowedLocations array
param readerGroupObjectId string
param actionGroupId string

resource budget 'Microsoft.Consumption/budgets@2023-11-01' = {
  name: 'budget-${prefix}-monthly'
  properties: {
    category: 'Cost'
    amount: monthlyBudget
    timeGrain: 'Monthly'
    timePeriod: {
      startDate: budgetStartDate
    }
    notifications: {
      actual80: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 80
        thresholdType: 'Actual'
        contactEmails: [
          alertEmail
        ]
      }
      forecast100: {
        enabled: true
        operator: 'GreaterThan'
        threshold: 100
        thresholdType: 'Forecasted'
        contactEmails: [
          alertEmail
        ]
      }
    }
  }
}

// Built-in policy: "Allowed locations"
resource allowedLocationsAssignment 'Microsoft.Authorization/policyAssignments@2024-04-01' = {
  name: 'pa-${prefix}-allowed-locations'
  properties: {
    displayName: 'Lab: allowed locations'
    description: 'Resources in this resource group may only be created in the approved region(s).'
    policyDefinitionId: tenantResourceId('Microsoft.Authorization/policyDefinitions', 'e56962a6-4747-49cd-b67b-bf8b01975c4c')
    parameters: {
      listOfAllowedLocations: {
        value: allowedLocations
      }
    }
  }
}

// Built-in role: Reader
var readerRoleDefinitionId = subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'acdd72a7-3385-48ef-bd42-f606fba81ae7')

resource readerAssignment 'Microsoft.Authorization/roleAssignments@2022-04-01' = if (!empty(readerGroupObjectId)) {
  name: guid(resourceGroup().id, readerGroupObjectId, 'Reader')
  properties: {
    roleDefinitionId: readerRoleDefinitionId
    principalId: readerGroupObjectId
    principalType: 'Group'
    description: 'Least-privilege, read-only access for the lab reviewers group.'
  }
}

resource nsgChangeAlert 'Microsoft.Insights/activityLogAlerts@2020-10-01' = {
  name: 'alert-${prefix}-nsg-rule-change'
  location: 'Global'
  tags: tags
  properties: {
    description: 'Fires when an NSG security rule is created or modified in this resource group.'
    enabled: true
    scopes: [
      resourceGroup().id
    ]
    condition: {
      allOf: [
        {
          field: 'category'
          equals: 'Administrative'
        }
        {
          field: 'operationName'
          equals: 'Microsoft.Network/networkSecurityGroups/securityRules/write'
        }
      ]
    }
    actions: {
      actionGroups: [
        {
          actionGroupId: actionGroupId
        }
      ]
    }
  }
}

output budgetName string = budget.name
output policyAssignmentName string = allowedLocationsAssignment.name
