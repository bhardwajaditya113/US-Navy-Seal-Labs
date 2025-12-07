# ============================================
# Cost-Optimized Azure Infrastructure Deployment
# Creates all resources for 13-14 apps at minimal cost
# ============================================

param(
    [Parameter(Mandatory=$true)]
    [string]$SubscriptionId,
    
    [Parameter(Mandatory=$true)]
    [string]$MySQLPassword,
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroup = "infinityloop-prod",
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "eastus"
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  DEPLOYING COST-OPTIMIZED INFRASTRUCTURE" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Set subscription
az account set --subscription $SubscriptionId
$subName = az account show --query name -o tsv
Write-Host "Subscription: $subName" -ForegroundColor Green

# Create Resource Group
Write-Host "`n[1/8] Creating Resource Group..." -ForegroundColor Yellow
az group create --name $ResourceGroup --location $Location --output none
Write-Host "  ✓ Resource group created" -ForegroundColor Green

# Create Storage Account (for deployments and static assets)
Write-Host "`n[2/8] Creating Storage Account..." -ForegroundColor Yellow
$storageName = "infinityloopstorage$(Get-Random -Maximum 9999)"
az storage account create `
    --name $storageName `
    --resource-group $ResourceGroup `
    --location $Location `
    --sku Standard_LRS `
    --kind StorageV2 `
    --access-tier Hot `
    --output none
Write-Host "  ✓ Storage account created: $storageName" -ForegroundColor Green

# Create MySQL Flexible Server (B1ms - $5-8/month)
Write-Host "`n[3/8] Creating MySQL Flexible Server..." -ForegroundColor Yellow
$mysqlServer = "infinityloop-mysql"
az mysql flexible-server create `
    --name $mysqlServer `
    --resource-group $ResourceGroup `
    --location $Location `
    --admin-user adminuser `
    --admin-password $MySQLPassword `
    --sku-name Standard_B1ms `
    --tier Burstable `
    --storage-size 32 `
    --version 8.0.21 `
    --public-access 0.0.0.0 `
    --output none
Write-Host "  ✓ MySQL server created: $mysqlServer" -ForegroundColor Green

# Create App Service Plan (B1 - $13/month, shared by all apps)
Write-Host "`n[4/8] Creating App Service Plan (B1 - Shared)..." -ForegroundColor Yellow
$appPlan = "infinityloop-plan"
az appservice plan create `
    --name $appPlan `
    --resource-group $ResourceGroup `
    --location $Location `
    --is-linux `
    --sku B1 `
    --output none
Write-Host "  ✓ App Service Plan created: $appPlan (B1 - `$13/month)" -ForegroundColor Green

# Define all applications
$apps = @(
    @{name="infinityloop-api"; subdomain="api"; path="company_website/Project/backend"},
    @{name="infinityloop-directory"; subdomain="directory"; path="directory_listing_website/source code"},
    @{name="infinityloop-hotel"; subdomain="hotel"; path="hotel_booking_reservation_system/hotel"},
    @{name="infinityloop-jobs"; subdomain="jobs"; path="job_portal/source code"},
    @{name="infinityloop-lms"; subdomain="lms"; path="lms_marketplace/source code"},
    @{name="infinityloop-marketplace"; subdomain="marketplace"; path="multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"},
    @{name="infinityloop-food"; subdomain="food"; path="multi_vendor_food_marketplace/food"},
    @{name="infinityloop-news"; subdomain="news"; path="news_portal/main_files"},
    @{name="infinityloop-charity"; subdomain="charity"; path="non_profit_charity_website/charity_project"},
    @{name="infinityloop-pos"; subdomain="pos"; path="pos_system/pos"},
    @{name="infinityloop-school"; subdomain="school"; path="school_erp/school"}
)

# Create Web Apps (all on same B1 plan)
Write-Host "`n[5/8] Creating Web Apps (all on shared B1 plan)..." -ForegroundColor Yellow
$appCount = 0
foreach ($app in $apps) {
    $appCount++
    Write-Host "  [$appCount/$($apps.Count)] Creating $($app.name)..." -NoNewline
    az webapp create `
        --name $app.name `
        --resource-group $ResourceGroup `
        --plan $appPlan `
        --runtime "PHP:8.2" `
        --output none
    Write-Host " ✓" -ForegroundColor Green
}

# Create databases for each app
Write-Host "`n[6/8] Creating Databases..." -ForegroundColor Yellow
$dbCount = 0
foreach ($app in $apps) {
    $dbCount++
    $dbName = ($app.name -replace "infinityloop-", "") + "_db"
    Write-Host "  [$dbCount/$($apps.Count)] Creating database: $dbName..." -NoNewline
    az mysql flexible-server db create `
        --resource-group $ResourceGroup `
        --server-name $mysqlServer `
        --database-name $dbName `
        --output none
    Write-Host " ✓" -ForegroundColor Green
}

# Configure App Settings for each app
Write-Host "`n[7/8] Configuring App Settings..." -ForegroundColor Yellow
$mysqlHost = "$mysqlServer.mysql.database.azure.com"
$appCount = 0
foreach ($app in $apps) {
    $appCount++
    $dbName = ($app.name -replace "infinityloop-", "") + "_db"
    Write-Host "  [$appCount/$($apps.Count)] Configuring $($app.name)..." -NoNewline
    
    az webapp config appsettings set `
        --name $app.name `
        --resource-group $ResourceGroup `
        --settings `
            DB_HOST="$mysqlHost" `
            DB_DATABASE="$dbName" `
            DB_USERNAME="adminuser" `
            DB_PASSWORD="$MySQLPassword" `
            APP_ENV="production" `
            APP_DEBUG="false" `
            APP_URL="https://$($app.subdomain).infinityloop.online" `
            WEBSITE_TIME_ZONE="UTC" `
            WEBSITE_ENABLE_SYNC_UPDATE_SITE="true" `
            --output none
    Write-Host " ✓" -ForegroundColor Green
}

# Enable deployment slots for zero-downtime (staging slot)
Write-Host "`n[8/8] Creating Staging Slots for Zero-Downtime Deployments..." -ForegroundColor Yellow
$slotCount = 0
foreach ($app in $apps) {
    $slotCount++
    Write-Host "  [$slotCount/$($apps.Count)] Creating staging slot for $($app.name)..." -NoNewline
    az webapp deployment slot create `
        --name $app.name `
        --resource-group $ResourceGroup `
        --slot staging `
        --configuration-source $app.name `
        --output none 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host " ✓" -ForegroundColor Green
    } else {
        Write-Host " (skipped - may need B2+ plan)" -ForegroundColor Yellow
    }
}

# Create Static Web App for frontend (FREE)
Write-Host "`n[9/9] Creating Static Web App for Frontend (FREE)..." -ForegroundColor Yellow
$staticAppName = "infinityloop-frontend"
# Note: Static Web App creation requires GitHub connection, so we'll create it manually or via portal
Write-Host "  ⚠ Static Web App must be created via Azure Portal or GitHub Actions" -ForegroundColor Yellow
Write-Host "  See: https://portal.azure.com → Create Static Web App" -ForegroundColor White

# Summary
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  INFRASTRUCTURE DEPLOYED SUCCESSFULLY" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Resources Created:" -ForegroundColor Cyan
Write-Host "  ✓ Resource Group: $ResourceGroup" -ForegroundColor White
Write-Host "  ✓ Storage Account: $storageName" -ForegroundColor White
Write-Host "  ✓ MySQL Server: $mysqlServer (B1ms - `$5-8/month)" -ForegroundColor White
Write-Host "  ✓ App Service Plan: $appPlan (B1 - `$13/month)" -ForegroundColor White
Write-Host "  ✓ Web Apps: $($apps.Count) apps (all on shared plan)" -ForegroundColor White
Write-Host "  ✓ Databases: $($apps.Count) databases" -ForegroundColor White
Write-Host "  ✓ Static Web App: Create manually via Portal" -ForegroundColor White

Write-Host "`nEstimated Monthly Cost: `$18-23/month" -ForegroundColor Green
Write-Host "Credit Runway: 43-55 months (3.6-4.6 years)" -ForegroundColor Green

Write-Host "`nNext Steps:" -ForegroundColor Cyan
Write-Host "1. Run: .\3-configure-domains.ps1" -ForegroundColor White
Write-Host "2. Set up Azure DevOps pipelines (see AZURE_DEVOPS_SETUP.md)" -ForegroundColor White
Write-Host "3. Deploy applications: .\4-deploy-apps.ps1" -ForegroundColor White
Write-Host "`n"

# Save configuration
$config = @{
    ResourceGroup = $ResourceGroup
    Location = $Location
    MySQLServer = $mysqlServer
    MySQLPassword = $MySQLPassword
    AppPlan = $appPlan
    StorageAccount = $storageName
    Apps = $apps
} | ConvertTo-Json -Depth 10

$config | Out-File -FilePath "azure-config.json" -Encoding UTF8
Write-Host "Configuration saved to: azure-config.json" -ForegroundColor Green

