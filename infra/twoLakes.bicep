param location string = 'uksouth'

// Lake 1: finance, default layers (bronze, silver, gold)
module finance '../modules/dataLake.bicep' = {
  name: 'lake-finance'                     // must be different from the other module
  params: {
    storageName: 'stfin${uniqueString(resourceGroup().id)}'
    location: location
  }
}

// Lake 2: mortgages, with an extra landing layer (same module, different inputs)
module mortgages '../modules/dataLake.bicep' = {
  name: 'lake-mortgages'
  params: {
    storageName: 'stmtg${uniqueString(resourceGroup().id)}'
    location: location
    layers: ['landing', 'bronze', 'silver', 'gold']
  }
}

output financeDfs string   = finance.outputs.dfsEndpoint
output mortgagesDfs string = mortgages.outputs.dfsEndpoint