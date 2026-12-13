param env string = 'dev'
param location string = 'uksouth'

module lake '../modules/dataLake.bicep' = {
  name: 'lake-deploy'
  params: { storageName: 'stnidlake${env}001', location: location }
}

module adf '../modules/dataFactory.bicep' = {
  name: 'adf-deploy'
  params: { adfName: 'adf-nid-${env}-001', location: location }
}

module dbw '../modules/databricks.bicep' = {
  name: 'dbw-deploy'
  params: { dbwName: 'dbw-nid-${env}', location: location, env: env }
}

module kv '../modules/keyVault.bicep' = {
  name: 'kv-deploy'
  params: { kvName: 'kv-nid-${env}-001', location: location }
}

output lakeName string = lake.outputs.lakeName
output databricksUrl string = dbw.outputs.workspaceUrl