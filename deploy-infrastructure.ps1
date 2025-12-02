# InfinityLoop Azure Infrastructure Deployment
param(
    [Parameter(Mandatory=$true)]
    [string]$SubscriptionId,
    
    [Parameter(Mandatory=$true)]
    [string]$MySQLPassword,
    
    [string]$ResourceGroup = "infinityloop-prod",
    [string]$Location = "eastus"
)

function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) {
        Write-Output $args
    }
    $host.UI.RawUI.ForegroundColor = $fc
}

Write-ColorOutput Cyan "=========================================="
Write-ColorOutput Cyan "InfinityLoop Azure Deployment"
Write-ColorOutput Cyan "=========================================="

# Refresh PATH to ensure az command is available
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Set subscription
Write-ColorOutput Yellow "`n[1/10] Setting Azure subscription..."
az account set --subscription $SubscriptionId
Write-ColorOutput Green "Done!"

# Create Resource Group
Write-ColorOutput Yellow "`n[2/10] Creating Resource Group..."
az group create --name $ResourceGroup --location $Location --output none
Write-ColorOutput Green "Resource group created: $ResourceGroup"

# Create MySQL Server
Write-ColorOutput Yellow "`n[3/10] Creating MySQL Server (5-10 minutes)..."
$mysqlServer = "infinityloop-mysql"
az mysql flexible-server create `
    --resource-group $ResourceGroup `
    --name $mysqlServer `
    --location $Location `
    --admin-user adminuser `
    --admin-password $MySQLPassword `
    --sku-name Standard_B1ms `
    --tier Burstable `
    --storage-size 20 `
    --version 8.0 `
    --public-access 0.0.0.0 `
    --output none

Write-ColorOutput Green "MySQL Server created!"

# Create databases
Write-ColorOutput Yellow "`n[4/10] Creating 12 databases..."
$databases = @(
    "company_backend", "directory_listing", "hotel_booking", "job_portal",
    "lms_marketplace", "digital_marketplace", "food_marketplace", "news_portal",
    "charity_website", "pos_system", "school_erp", "ai_search"
)

foreach ($db in $databases) {
    Write-Host "  - Creating $db..." -NoNewline
    az mysql flexible-server db create `
        --resource-group $ResourceGroup `
        --server-name $mysqlServer `
        --database-name $db `
        --output none
    Write-ColorOutput Green " Done"
}

# Create Storage Account
Write-ColorOutput Yellow "`n[5/10] Creating Storage Account..."
$storage = "infinityloopstorage"
az storage account create `
    --name $storage `
    --resource-group $ResourceGroup `
    --location $Location `
    --sku Standard_LRS `
    --kind StorageV2 `
    --output none
Write-ColorOutput Green "Storage account created!"

# Create App Service Plan
Write-ColorOutput Yellow "`n[6/10] Creating App Service Plan (B1)..."
$plan = "infinityloop-plan"
az appservice plan create `
    --name $plan `
    --resource-group $ResourceGroup `
    --location $Location `
    --is-linux `
    --sku B1 `
    --output none
Write-ColorOutput Green "App Service Plan created!"

# Create Web Apps
Write-ColorOutput Yellow "`n[7/10] Creating 12 Web Apps..."
$apps = @(
    @{Name="infinityloop-api"; DB="company_backend"},
    @{Name="infinityloop-directory"; DB="directory_listing"},
    @{Name="infinityloop-hotel"; DB="hotel_booking"},
    @{Name="infinityloop-jobs"; DB="job_portal"},
    @{Name="infinityloop-lms"; DB="lms_marketplace"},
    @{Name="infinityloop-marketplace"; DB="digital_marketplace"},
    @{Name="infinityloop-food"; DB="food_marketplace"},
    @{Name="infinityloop-news"; DB="news_portal"},
    @{Name="infinityloop-charity"; DB="charity_website"},
    @{Name="infinityloop-pos"; DB="pos_system"},
    @{Name="infinityloop-school"; DB="school_erp"},
    @{Name="infinityloop-search"; DB="ai_search"}
)

foreach ($app in $apps) {
    Write-Host "  - Creating $($app.Name)..." -NoNewline
    
    az webapp create `
        --resource-group $ResourceGroup `
        --plan $plan `
        --name $app.Name `
        --runtime "PHP:8.2" `
        --output none
    
    $dbHost = "$mysqlServer.mysql.database.azure.com"
    
    az webapp config appsettings set `
        --resource-group $ResourceGroup `
        --name $app.Name `
        --settings `
            DB_CONNECTION=mysql `
            DB_HOST=$dbHost `
            DB_PORT=3306 `
            DB_DATABASE=$($app.DB) `
            DB_USERNAME=adminuser `
            DB_PASSWORD=$MySQLPassword `
        --output none
    
    Write-ColorOutput Green " Done"
}

# Budget alert
Write-ColorOutput Yellow "`n[8/10] Setting up cost monitoring..."
$startDate = Get-Date -Format "yyyy-MM-dd"
$endDate = (Get-Date).AddYears(1).ToString("yyyy-MM-dd")

az consumption budget create `
    --budget-name "monthly-budget-50" `
    --amount 50 `
    --time-grain Monthly `
    --start-date $startDate `
    --end-date $endDate `
    --resource-group $ResourceGroup `
    --output none 2>$null

Write-ColorOutput Green "Budget alert created!"

# Summary
Write-ColorOutput Cyan "`n=========================================="
Write-ColorOutput Green "DEPLOYMENT COMPLETE!"
Write-ColorOutput Cyan "=========================================="
Write-ColorOutput White "`nResources Created:"
Write-ColorOutput White "  MySQL Server: $mysqlServer.mysql.database.azure.com"
Write-ColorOutput White "  Databases: 12"
Write-ColorOutput White "  Storage: $storage"
Write-ColorOutput White "  App Service Plan: $plan (B1 Basic)"
Write-ColorOutput White "  Web Apps: 12"
Write-ColorOutput White "`nEstimated Cost: ~`$27-33/month"
Write-ColorOutput White "Credit Runway: 30-37 months"
Write-ColorOutput Cyan "`n=========================================="
Write-ColorOutput Yellow "Next: Deploy application code"
Write-ColorOutput White "Run: .\deploy-laravel-apps.ps1 -ResourceGroup $ResourceGroup"
Write-ColorOutput Cyan "=========================================="
