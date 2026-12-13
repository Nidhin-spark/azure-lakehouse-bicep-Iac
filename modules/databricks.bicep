param dbwName string
param location string
param env string

resource dbw 'Microsoft.Databricks/workspaces@2023-02-01' = {
  name: dbwName
  location: location
  sku: { name: 'premium' }
  properties: {
    managedResourceGroupId: subscriptionResourceId('Microsoft.Resources/resourceGroups', 'rg-dbw-managed-${env}')
  }
}
output workspaceUrl string = dbw.properties.workspaceUrl