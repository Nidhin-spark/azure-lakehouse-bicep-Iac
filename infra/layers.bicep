param env string = 'dev'
param layers array = ['landing', 'bronze', 'silver', 'gold']

var activeLayers = env == 'prod' ? filter(layers, l => l != 'landing') : layers

// point at what already exists
resource lake 'Microsoft.Storage/storageAccounts@2023-01-01' existing = {
  name: 'stnidlakedev001'
}
resource blob 'Microsoft.Storage/storageAccounts/blobServices@2023-01-01' existing = {
  parent: lake
  name: 'default'
}

// one container per layer
resource containers 'Microsoft.Storage/storageAccounts/blobServices/containers@2023-01-01' = [for layer in activeLayers: {
  parent: blob
  name: layer
}]

output containerNames array = [for (layer, i) in activeLayers: containers[i].name]