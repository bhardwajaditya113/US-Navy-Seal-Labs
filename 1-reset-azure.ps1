# ============================================
# Azure Resource Cleanup Script
# Deletes ALL resources to reset to $1000 credits
# ============================================

param(
    [Parameter(Mandatory=$true)]
    [string]$SubscriptionId,
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroup = "infinityloop-prod"
)

Write-Host "`n========================================" -ForegroundColor Red
Write-Host "  AZURE RESOURCE CLEANUP" -ForegroundColor Red
Write-Host "  WARNING: This will DELETE ALL resources!" -ForegroundColor Red
Write-Host "========================================`n" -ForegroundColor Red

# Confirm deletion
$confirmation = Read-Host "Type 'DELETE ALL' to confirm deletion of all Azure resources"
if ($confirmation -ne "DELETE ALL") {
    Write-Host "`nCancelled. No resources were deleted." -ForegroundColor Yellow
    exit
}

# Set subscription
Write-Host "`nSetting subscription..." -ForegroundColor Cyan
az account set --subscription $SubscriptionId
$currentSub = az account show --query name -o tsv
Write-Host "Current subscription: $currentSub" -ForegroundColor Green

# Get all resource groups
Write-Host "`nFinding all resource groups..." -ForegroundColor Cyan
$resourceGroups = az group list --query "[].name" -o tsv

if ($resourceGroups) {
    Write-Host "Found resource groups:" -ForegroundColor Yellow
    $resourceGroups | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }
    
    foreach ($rg in $resourceGroups) {
        Write-Host "`nDeleting resource group: $rg" -ForegroundColor Red
        az group delete --name $rg --yes --no-wait
        Write-Host "  ✓ Deletion initiated for $rg" -ForegroundColor Green
    }
} else {
    Write-Host "No resource groups found." -ForegroundColor Yellow
}

# Delete App Service Plans (if not in resource groups)
Write-Host "`nChecking for standalone App Service Plans..." -ForegroundColor Cyan
$plans = az appservice plan list --query "[].name" -o tsv
if ($plans) {
    foreach ($plan in $plans) {
        Write-Host "Deleting App Service Plan: $plan" -ForegroundColor Red
        az appservice plan delete --name $plan --yes
    }
}

# Delete MySQL servers
Write-Host "`nChecking for MySQL servers..." -ForegroundColor Cyan
$mysqlServers = az mysql flexible-server list --query "[].name" -o tsv
if ($mysqlServers) {
    foreach ($server in $mysqlServers) {
        $serverRg = az mysql flexible-server show --name $server --query "resourceGroup" -o tsv
        Write-Host "Deleting MySQL server: $server (RG: $serverRg)" -ForegroundColor Red
        az mysql flexible-server delete --name $server --resource-group $serverRg --yes
    }
}

# Delete Storage Accounts
Write-Host "`nChecking for Storage Accounts..." -ForegroundColor Cyan
$storageAccounts = az storage account list --query "[].name" -o tsv
if ($storageAccounts) {
    foreach ($account in $storageAccounts) {
        $accountRg = az storage account show --name $account --query "resourceGroup" -o tsv
        Write-Host "Deleting Storage Account: $account (RG: $accountRg)" -ForegroundColor Red
        az storage account delete --name $account --resource-group $accountRg --yes
    }
}

# Delete Static Web Apps
Write-Host "`nChecking for Static Web Apps..." -ForegroundColor Cyan
$staticApps = az staticwebapp list --query "[].name" -o tsv
if ($staticApps) {
    foreach ($app in $staticApps) {
        $appRg = az staticwebapp show --name $app --query "resourceGroup" -o tsv
        Write-Host "Deleting Static Web App: $app (RG: $appRg)" -ForegroundColor Red
        az staticwebapp delete --name $app --resource-group $appRg --yes
    }
}

# Delete Function Apps
Write-Host "`nChecking for Function Apps..." -ForegroundColor Cyan
$functionApps = az functionapp list --query "[].name" -o tsv
if ($functionApps) {
    foreach ($app in $functionApps) {
        $appRg = az functionapp show --name $app --query "resourceGroup" -o tsv
        Write-Host "Deleting Function App: $app (RG: $appRg)" -ForegroundColor Red
        az functionapp delete --name $app --resource-group $appRg --yes
    }
}

# Wait for deletions to complete
Write-Host "`nWaiting for deletions to complete (this may take 5-10 minutes)..." -ForegroundColor Cyan
Start-Sleep -Seconds 30

# Check remaining resources
Write-Host "`nChecking remaining resources..." -ForegroundColor Cyan
$remainingRgs = az group list --query "[].name" -o tsv
if ($remainingRgs) {
    Write-Host "`nRemaining resource groups:" -ForegroundColor Yellow
    $remainingRgs | ForEach-Object { Write-Host "  - $_" -ForegroundColor White }
    Write-Host "`nSome resources may still be deleting. Check Azure Portal." -ForegroundColor Yellow
} else {
    Write-Host "`n✓ All resource groups deleted!" -ForegroundColor Green
}

# Check credits
Write-Host "`nChecking Azure credits..." -ForegroundColor Cyan
$credits = az consumption balance list --query "[0].properties.currentBalance" -o tsv
if ($credits) {
    Write-Host "Current Azure credits: `$$credits" -ForegroundColor Green
} else {
    Write-Host "Unable to retrieve credit balance. Check Azure Portal." -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  CLEANUP COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green
Write-Host "Next steps:" -ForegroundColor Cyan
Write-Host "1. Verify in Azure Portal that all resources are deleted" -ForegroundColor White
Write-Host "2. Wait 5-10 minutes for all deletions to finalize" -ForegroundColor White
Write-Host "3. Run: .\2-deploy-infrastructure.ps1" -ForegroundColor White
Write-Host "`n"

