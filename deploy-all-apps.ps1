# ================================================================
# InfinityLoop Azure Deployment Script
# ================================================================
# This script deploys all 13 applications to Azure optimally
# Cost: ~$30/month for unlimited runtime
# ================================================================

param(
    [Parameter(Mandatory = $true)]
    [string]$SubscriptionId,
    
    [Parameter(Mandatory = $true)]
    [string]$MySQLPassword,
    
    [Parameter(Mandatory = $false)]
    [string]$ResourceGroup = "infinityloop-prod",
    
    [Parameter(Mandatory = $false)]
    [string]$Location = "eastus"
)

# Color output functions
function Write-Success { Write-Host $args -ForegroundColor Green }
function Write-Info { Write-Host $args -ForegroundColor Cyan }
function Write-Warning { Write-Host $args -ForegroundColor Yellow }
function Write-Error { Write-Host $args -ForegroundColor Red }

Write-Info "=========================================="
Write-Info "  InfinityLoop Azure Deployment Script"
Write-Info "=========================================="

# Check if Azure CLI is installed
Write-Info "`n[1/10] Checking Azure CLI installation..."
try {
    $null = az --version 2>&1
    Write-Success "✓ Azure CLI is installed"
}
catch {
    Write-Error "✗ Azure CLI not found. Please install it first."
    exit 1
}

# Set Azure subscription
Write-Info "`n[2/10] Setting Azure subscription..."
az account set --subscription $SubscriptionId
Write-Success "✓ Azure subscription set"

# Create Resource Group
Write-Info "`n[3/10] Creating Resource Group..."
az group create --name $ResourceGroup --location $Location --output none
Write-Success "✓ Resource group '$ResourceGroup' created"

# Create MySQL Flexible Server
Write-Info "`n[4/10] Creating MySQL Flexible Server (this may take 5-10 minutes)..."
$mysqlServerName = "infinityloop-mysql"
az mysql flexible-server create `
    --resource-group $ResourceGroup `
    --name $mysqlServerName `
    --location $Location `
    --admin-user adminuser `
    --admin-password $MySQLPassword `
    --sku-name Standard_B1ms `
    --tier Burstable `
    --storage-size 20 `
    --version 8.0 `
    --public-access 0.0.0.0 `
    --output none

Write-Success "✓ MySQL Server created: $mysqlServerName.mysql.database.azure.com"

# Create databases for each application
Write-Info "`n[5/10] Creating databases for all applications..."
$databases = @(
    "company_backend",
    "directory_listing",
    "hotel_booking",
    "job_portal",
    "lms_marketplace",
    "digital_marketplace",
    "food_marketplace",
    "news_portal",
    "charity_website",
    "pos_system",
    "school_erp",
    "ai_search"
)

foreach ($db in $databases) {
    Write-Info "  Creating database: $db"
    az mysql flexible-server db create `
        --resource-group $ResourceGroup `
        --server-name $mysqlServerName `
        --database-name $db `
        --output none
}
Write-Success "✓ All 12 databases created"

# Create Storage Account
Write-Info "`n[6/10] Creating Storage Account..."
$storageAccountName = "infinityloopstorage"
az storage account create `
    --name $storageAccountName `
    --resource-group $ResourceGroup `
    --location $Location `
    --sku Standard_LRS `
    --kind StorageV2 `
    --output none
Write-Success "✓ Storage account created: $storageAccountName"

# Create App Service Plan (Linux B1)
Write-Info "`n[7/10] Creating App Service Plan (B1 Basic - Linux)..."
$appServicePlan = "infinityloop-plan"
az appservice plan create `
    --name $appServicePlan `
    --resource-group $ResourceGroup `
    --location $Location `
    --is-linux `
    --sku B1 `
    --output none
Write-Success "✓ App Service Plan created: $appServicePlan"

# Create Web Apps for all Laravel applications
Write-Info "`n[8/10] Creating Web Apps for all applications..."
$apps = @(
    @{Name = "infinityloop-api"; Subdomain = "api"; Database = "company_backend" },
    @{Name = "infinityloop-directory"; Subdomain = "directory"; Database = "directory_listing" },
    @{Name = "infinityloop-hotel"; Subdomain = "hotel"; Database = "hotel_booking" },
    @{Name = "infinityloop-jobs"; Subdomain = "jobs"; Database = "job_portal" },
    @{Name = "infinityloop-lms"; Subdomain = "lms"; Database = "lms_marketplace" },
    @{Name = "infinityloop-marketplace"; Subdomain = "marketplace"; Database = "digital_marketplace" },
    @{Name = "infinityloop-food"; Subdomain = "food"; Database = "food_marketplace" },
    @{Name = "infinityloop-news"; Subdomain = "news"; Database = "news_portal" },
    @{Name = "infinityloop-charity"; Subdomain = "charity"; Database = "charity_website" },
    @{Name = "infinityloop-pos"; Subdomain = "pos"; Database = "pos_system" },
    @{Name = "infinityloop-school"; Subdomain = "school"; Database = "school_erp" },
    @{Name = "infinityloop-search"; Subdomain = "search"; Database = "ai_search" }
)

foreach ($app in $apps) {
    Write-Info "  Creating Web App: $($app.Name)"
    az webapp create `
        --resource-group $ResourceGroup `
        --plan $appServicePlan `
        --name $app.Name `
        --runtime "PHP:8.2" `
        --output none
    
    # Configure database connection strings
    $dbHost = "$mysqlServerName.mysql.database.azure.com"
    $connectionString = "Database=$($app.Database);Server=$dbHost;User Id=adminuser;Password=$MySQLPassword"
    
    az webapp config connection-string set `
        --resource-group $ResourceGroup `
        --name $app.Name `
        --connection-string-type MySql `
        --settings DefaultConnection=$connectionString `
        --output none
    
    # Configure app settings
    az webapp config appsettings set `
        --resource-group $ResourceGroup `
        --name $app.Name `
        --settings `
        DB_CONNECTION=mysql `
        DB_HOST=$dbHost `
        DB_PORT=3306 `
        DB_DATABASE=$($app.Database) `
        DB_USERNAME=adminuser `
        DB_PASSWORD=$MySQLPassword `
        --output none
}
Write-Success "✓ All 12 Web Apps created and configured"

# Create Static Web App for Next.js frontend
Write-Info "`n[9/10] Creating Static Web App for Next.js frontend..."
Write-Warning "Note: You'll need to connect this to your GitHub repository manually"
Write-Info "Run this command after pushing your code to GitHub:"
Write-Info "az staticwebapp create --name infinityloop-frontend --resource-group $ResourceGroup --source https://github.com/infinty-loop/company_website --location eastus2 --branch main --app-location '/company_website/Project/website' --output-location '.next' --login-with-github"

# Set up Azure Cost Management Budget
Write-Info "`n[10/10] Setting up cost monitoring and alerts..."
$currentDate = Get-Date -Format "yyyy-MM-dd"
$endDate = (Get-Date).AddYears(1).ToString("yyyy-MM-dd")

az consumption budget create `
    --budget-name "monthly-budget-50" `
    --amount 50 `
    --time-grain Monthly `
    --start-date $currentDate `
    --end-date $endDate `
    --resource-group $ResourceGroup `
    --output none

Write-Success "✓ Budget alert set at $50/month"

# Output summary
Write-Info "`n=========================================="
Write-Success "  Deployment Complete!"
Write-Info "=========================================="
Write-Info "`nResources Created:"
Write-Info "  • Resource Group: $ResourceGroup"
Write-Info "  • MySQL Server: $mysqlServerName.mysql.database.azure.com"
Write-Info "  • Storage Account: $storageAccountName"
Write-Info "  • App Service Plan: $appServicePlan (B1 Basic)"
Write-Info "  • Web Apps: 12 applications"
Write-Info "`nEstimated Monthly Cost: ~$27-33"
Write-Info "Credit Runway: 30-37 months"

Write-Info "`n=========================================="
Write-Info "  Next Steps:"
Write-Info "=========================================="
Write-Info "1. Configure DNS records for infinityloop.online"
Write-Info "2. Deploy application code to each Web App"
Write-Info "3. Set up Static Web App with GitHub"
Write-Info "4. Run database migrations"
Write-Info "5. Configure custom domains"
Write-Info "`nSee AZURE_DEPLOYMENT_STRATEGY.md for detailed instructions"

Write-Info "`n=========================================="
Write-Info "  Web App URLs:"
Write-Info "=========================================="
foreach ($app in $apps) {
    Write-Info "  $($app.Subdomain).infinityloop.online -> https://$($app.Name).azurewebsites.net"
}

Write-Success "`n✓ Setup complete! Check your Azure Portal for all resources."
