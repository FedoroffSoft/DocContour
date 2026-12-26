using '../main.bicep'

param stage = 'prod'
// Offline validation only. The release workflow must supply a real image.
param enrichmentImage = 'example.invalid/doccontour/enrichment:seed'