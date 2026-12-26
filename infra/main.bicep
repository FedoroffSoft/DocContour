targetScope = 'resourceGroup'

@allowed([
  'dev'
  'prod'
])
param stage string
param enrichmentImage string
param location string = resourceGroup().location

resource hosting 'Microsoft.App/managedEnvironments@2025-01-01' = {
  name: 'cae-doccontour-${stage}'
  location: location
  properties: {
    appLogsConfiguration: {
      destination: 'none'
    }
    workloadProfiles: [
      {
        name: 'Consumption'
        workloadProfileType: 'Consumption'
      }
    ]
  }
}

module enrichment './modules/enrichment.bicep' = {
  name: 'enrichment-${stage}'
  params: {
    appName: 'ca-doccontour-enrich-${stage}'
    location: location
    environmentId: hosting.id
    image: enrichmentImage
  }
}