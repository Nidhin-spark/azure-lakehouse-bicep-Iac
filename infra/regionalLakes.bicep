// INPUT: a list of lakes to build. Each { } is one lake.
// suffix = short code used in the name
// location and sku are OPTIONAL (defaults are used if missing)
param regions array = [
  { suffix: 'uk', location: 'uksouth', sku: 'Standard_GRS' }   // lake 1: everything given
  { suffix: 'eu' }                                             // lake 2: only suffix, so defaults are used
]

// LOOP: build one storage account for EACH entry in 'regions'
//   r = the current entry (e.g. { suffix: 'uk', ... })
//   i = its position in the list (0 for uk, 1 for eu)
resource lakes 'Microsoft.Storage/storageAccounts@2023-01-01' = [for (r, i) in regions: {

  // Name = 'stlake' + suffix + position + a random-looking code unique to this RG
  // e.g. stlakeuk0abc123xyz4567 (keeps names globally unique)
  name: 'stlake${r.suffix}${i}${uniqueString(resourceGroup().id)}'

  // r.?location = "take location IF this entry has one, otherwise null"
  // ?? = "if null, use this instead": the resource group's region
  location: r.?location ?? resourceGroup().location

  // Same idea: use the entry's sku if given, otherwise the cheap 'Standard_LRS'
  sku: { name: r.?sku ?? 'Standard_LRS' }

  kind: 'StorageV2'                  // general-purpose storage account
  properties: {
    isHnsEnabled: true               // makes it ADLS Gen2 (folders)
    minimumTlsVersion: 'TLS1_2'      // secure connections only
    allowBlobPublicAccess: false     // no public access
  }
}]