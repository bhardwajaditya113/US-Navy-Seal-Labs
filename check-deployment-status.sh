#!/bin/bash
# Quick status check script

export PATH="$HOME/.local/bin:$PATH"

echo "=== Azure Deployment Status ==="
echo ""

echo "Subscription:"
az account show --query "{Name:name, ID:id}" -o table
echo ""

echo "Resource Group Status:"
az group list --query "[?name=='infinityloop-prod'].{Name:name, Location:location, State:properties.provisioningState}" -o table
echo ""

echo "Web Apps:"
az webapp list --resource-group infinityloop-prod --query "[].{Name:name, State:state, URL:defaultHostName}" -o table 2>/dev/null || echo "No web apps found yet"
echo ""

echo "MySQL Server:"
az mysql flexible-server list --resource-group infinityloop-prod --query "[].{Name:name, State:state}" -o table 2>/dev/null || echo "No MySQL server found yet"
echo ""

echo "App Service Plan:"
az appservice plan list --resource-group infinityloop-prod --query "[].{Name:name, SKU:sku.name, Location:location}" -o table 2>/dev/null || echo "No App Service Plan found yet"


