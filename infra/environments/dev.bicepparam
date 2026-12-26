using '../main.bicep'

param stage = 'dev'
// Offline validation only. The release workflow must supply a real image.
param enrichmentImage = 'example.invalid/doccontour/enrichment:seed'