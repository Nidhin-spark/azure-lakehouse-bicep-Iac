param location string = resourceGroup().location
@allowed(['dev', 'prod'])
param env string = 'dev'

resource lake 'Microsoft.Storage/storageAccounts@2023-01-01' = {
  name: 'st${env}lake${uniqueString(resourceGroup().id)}'
  location: location
  sku: { name: 'Standard_LRS' }
  kind: 'StorageV2'
  properties: {
    isHnsEnabled: true
    minimumTlsVersion: 'TLS1_2'
    allowBlobPublicAccess: false
  }
}

output lakeName string = lake.name
