param location string = 'uksouth'
param env string = 'dev'
param storageName string            // e.g. stnidlake001

// 1. Data lake
resource lake 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageName
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    isHnsEnabled: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
}

// 2. Medallion containers
resource blob 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
  parent: lake
  name: 'default'
}
resource layers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for layer in ['bronze', 'silver', 'gold']: {
  parent: blob
  name: layer
}]

// 3. Data Factory
resource adf 'Microsoft.DataFactory/factories@2018-06-01' = {
  name: 'adf-nid-${env}-001'
  location: location
  identity: { type: 'SystemAssigned' }
}

// 4. Databricks
resource dbw 'Microsoft.Databricks/workspaces@2023-02-01' = {
  name: 'dbw-nid-${env}'
  location: location
  sku: { name: 'premium' }
  properties: {
    managedResourceGroupId: subscriptionResourceId('Microsoft.Resources/resourceGroups', 'rg-dbw-managed-${env}')
  }
}

// 5. Key Vault
resource kv 'Microsoft.KeyVault/vaults@2023-07-01' = {
  name: 'kv-nid-${env}-001'
  location: location
  properties: {
    tenantId: subscription().tenantId
    sku: { family: 'A', name: 'standard' }
    enableRbacAuthorization: true
  }
}

output lakeName string = lake.name
output databricksUrl string = dbw.properties.workspaceUrl