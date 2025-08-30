# ====== 0) Vars (tweak as you like)
RG="rg-aca-demo-$(date +%Y%m%d)"
LOCATION="eastus"
TEMPLATE="main.bicep"
PARAMS="main.bicepparam"

# ====== 1) Create a new resource group
az group create -n "$RG" -l "$LOCATION" -o table

# (optional) set defaults so you can omit -g/-l later
az configure --defaults group="$RG" location="$LOCATION"

# ====== 2) Validate & deploy the Bicep
# What-if (preview the changes)
az deployment group what-if -f "$TEMPLATE" -p "$PARAMS"

# Deploy
az deployment group create -f "$TEMPLATE" -p "$PARAMS" -o table

# ====== 3) List all your resource groups
az group list -o table

# ====== 4) List everything inside a specific RG
az resource list -g "$RG" --query "[].{name:name,type:type,location:location}" -o table

# (handy filters)
az resource list -g "$RG" --resource-type Microsoft.App/managedEnvironments -o table
az resource list -g "$RG" --resource-type Microsoft.App/containerApps -o table

# ====== 5) Inspect the Container App & its containers
# ensure the CLI extension is present
az extension add --name containerapp --upgrade -y

# find your Container App name 
APP_NAME=$(az resource list -g "$RG" --resource-type Microsoft.App/containerApps --query "[0].name" -o tsv)

# show full app (pretty JSON)
az containerapp show -g "$RG" -n "$APP_NAME" -o jsonc

# list just the containers (name, image, CPU, memory)
az containerapp show -g "$RG" -n "$APP_NAME" \
  --query "properties.template.containers[].{name:name,image:image,cpu:resources.cpu,mem:resources.memory}" -o table

# get the public URL (FQDN) if ingress is enabled
az containerapp show -g "$RG" -n "$APP_NAME" \
  --query "properties.configuration.ingress.fqdn" -o tsv

# list revisions & scale info
az containerapp revision list -g "$RG" -n "$APP_NAME" \
  --query "[].{revision:name,active:properties.active,replicas:properties.replicas}" -o table

# tail logs (Ctrl+C to stop)
az containerapp logs show -g "$RG" -n "$APP_NAME" --follow
