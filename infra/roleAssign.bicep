resource lake 'Microsoft.Storage/storageAccounts@2023-01-01' existing = {
    name: 'stnidlakedev001'     
}

resource adf 'Microsoft.DataFactory/factories@2018-06-01' existing = {
  name: 'adf-nid-dev-001'       // your real ADF name
}

resource adfCanWrite 'Microsoft.Authorization/roleAssignments@2022-04-01' = {
  name: guid(lake.id, adf.id, 'blob-contributor')
  scope: lake
  properties: {
    principalId: adf.identity.principalId
    principalType: 'ServicePrincipal'
    roleDefinitionId: subscriptionResourceId('Microsoft.Authorization/roleDefinitions', 'ba92f5b4-2d11-453d-a403-e96b0029c9fe')
  }
}