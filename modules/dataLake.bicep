param storageName string
param location string
param layers array = ['bronze', 'silver', 'gold']

resource lake 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: storageName
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: { isHnsEnabled: true, minimumTlsVersion: 'TLS1_2', allowBlobPublicAccess: false }
}

resource blob 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' = {
  parent: lake
  name: 'default'
}

resource containers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for l in layers: {
  parent: blob
  name: l
}]

output lakeId string = lake.id
output lakeName string = lake.name
output dfsEndpoint string = lake.properties.primaryEndpoints.dfs