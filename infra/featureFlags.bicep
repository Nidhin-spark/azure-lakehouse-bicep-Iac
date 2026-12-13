// ---------- INPUTS ----------
@allowed(['dev', 'test', 'prod'])
param env string = 'dev'

param forceDatabricks bool = false          // flag: true = build Databricks even outside prod

@allowed(['new', 'existing'])
param lakeMode string = 'existing'          // 'new' = create a lake, 'existing' = reuse yours

param location string = resourceGroup().location

// ---------- RULES ----------
var deployDatabricks = env =~ 'prod' || forceDatabricks   // =~ ignores case (PROD = prod)
var lakeName = lakeMode == 'new' ? 'stnidflag${env}001' : 'stnidlake${env}001'

// ---------- (b) LAKE: create only if lakeMode = 'new' ----------
resource newLake 'Microsoft.Storage/storageAccounts@2023-01-01' = if (lakeMode == 'new') {
  name: lakeName
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: { isHnsEnabled: true, minimumTlsVersion: 'TLS1_2', allowBlobPublicAccess: false }
}

// One pointer to "whichever lake is used" (the new one OR your existing one)
resource lake 'Microsoft.Storage/storageAccounts@2023-01-01' existing = {
  name: lakeName
}

// ---------- (a) DATABRICKS: only in prod, or when forced ----------
resource dbw 'Microsoft.Databricks/workspaces@2023-02-01' = if (deployDatabricks) {
  name: 'dbw-nidflag-${env}'
  location: location
  sku: { name: 'premium' }
  properties: {
    managedResourceGroupId: subscriptionResourceId('Microsoft.Resources/resourceGroups', 'rg-dbw-flag-${env}')
  }
}

// ---------- (c) ADF gets write access on whichever lake ----------
resource adf 'Microsoft.DataFactory/factories@2018-06-01' existing = {
  name: 'adf-nid-${env}-001'               // your existing ADF
}

resource adfCanWrite 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(lake.id, adf.id, 'blob-contributor')
  scope: lake
  properties: {
    principalId: adf.identity.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'ba92f5b4-2d11-453d-a403-e96b0029c9fe')
  }
  dependsOn: [ newLake ]                    // if a new lake is created, wait for it first
}

// ---------- OUTPUTS ----------
output lakeUsed string = lakeName
output databricksDeployed bool = deployDatabricks