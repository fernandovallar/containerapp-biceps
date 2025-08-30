using 'main.bicep'

param location = 'eastus'
param appSufix = 'demoContainerApp'
param logAnalyticsWorkspaceName = 'log-${appSufix}'
param applicationInsightsName = 'appInsights-${appSufix}'
param containerAppEnvironmentName = 'env-${appSufix}'
param containerAppName = 'demo-container-app'
param containers = [
  // sensible default; override in .bicepparam
  {
    name: containerAppName
    image: 'mcr.microsoft.com/k8se/quickstart:latest'
    cpu:json('1.0') 
    memory: '2Gi'
    env: []  
  }
]
