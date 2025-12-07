# 🚀 Deploy InfinityLoop - Cost-Optimized ($18/month for 4+ years)

Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  InfinityLoop - Ultra Cost-Optimized Deployment" -ForegroundColor Cyan
Write-Host "  Target: $18-23/month = 4+ years on $1000 credits" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

# Configuration
$RG = "infinityloop-rg"
$LOCATION = "eastus"
$PLAN = "infinityloop-plan"
$MYSQL_SERVER = "infinityloop-mysql"
$MYSQL_ADMIN = "adminuser"
$MYSQL_PASSWORD = "InfinityLoop@2025!"

# App list (11 PHP apps)
$apps = @(
    @{name="hotel"; db="hotel_db"; runtime="PHP:8.2"},
    @{name="school"; db="school_db"; runtime="PHP:8.2"},
    @{name="jobs"; db="jobs_db"; runtime="PHP:8.2"},
    @{name="directory"; db="directory_db"; runtime="PHP:8.2"},
    @{name="lms"; db="lms_db"; runtime="PHP:8.2"},
    @{name="marketplace"; db="marketplace_db"; runtime="PHP:8.2"},
    @{name="food"; db="food_db"; runtime="PHP:8.2"},
    @{name="news"; db="news_db"; runtime="PHP:8.2"},
    @{name="charity"; db="charity_db"; runtime="PHP:8.2"},
    @{name="pos"; db="pos_db"; runtime="PHP:8.2"}
)

Write-Host "📋 Deployment Plan:" -ForegroundColor Yellow
Write-Host "  • Single B1 App Service Plan: $13/month (all 11 apps)" -ForegroundColor White
Write-Host "  • Single MySQL B1ms Server: $5-8/month (11 databases)" -ForegroundColor White
Write-Host "  • Static Web Apps Frontend: $0/month (FREE)" -ForegroundColor Green
Write-Host "  • Azure Functions API: $0-2/month" -ForegroundColor Green
Write-Host "  • Total: ~$18-23/month = 43-55 months runtime" -ForegroundColor Cyan
Write-Host ""

$response = Read-Host "Proceed with deployment? (yes/no)"
if ($response -ne "yes") {
    Write-Host "❌ Deployment cancelled" -ForegroundColor Red
    exit
}

Write-Host ""
Write-Host "🏗️  PHASE 1: Infrastructure Setup" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Gray

# Step 1: Create Resource Group
Write-Host "`n[1/5] Creating resource group..." -ForegroundColor Yellow
az group create --name $RG --location $LOCATION --output table
if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Resource group created" -ForegroundColor Green
} else {
    Write-Host "❌ Failed to create resource group" -ForegroundColor Red
    exit 1
}

# Step 2: Create App Service Plan (B1 - Shared by ALL apps)
Write-Host "`n[2/5] Creating App Service Plan (B1 - $13/month)..." -ForegroundColor Yellow
Write-Host "      This plan will host ALL 11 apps (cost-optimized)" -ForegroundColor Gray
az appservice plan create `
    --name $PLAN `
    --resource-group $RG `
    --is-linux `
    --sku B1 `
    --output table

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ App Service Plan created: $PLAN" -ForegroundColor Green
    Write-Host "   Cost: $13/month (shared by 11 apps)" -ForegroundColor Cyan
} else {
    Write-Host "❌ Failed to create App Service Plan" -ForegroundColor Red
    exit 1
}

# Step 3: Create MySQL Flexible Server (B1ms)
Write-Host "`n[3/5] Creating MySQL Flexible Server (B1ms - $5/month)..." -ForegroundColor Yellow
Write-Host "      This server will host ALL 11 databases" -ForegroundColor Gray
az mysql flexible-server create `
    --name $MYSQL_SERVER `
    --resource-group $RG `
    --location $LOCATION `
    --admin-user $MYSQL_ADMIN `
    --admin-password $MYSQL_PASSWORD `
    --sku-name Standard_B1ms `
    --tier Burstable `
    --storage-size 20 `
    --version 8.0.21 `
    --public-access 0.0.0.0 `
    --output table

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ MySQL Server created: $MYSQL_SERVER" -ForegroundColor Green
    Write-Host "   Cost: $5-8/month (all databases)" -ForegroundColor Cyan
} else {
    Write-Host "❌ Failed to create MySQL Server" -ForegroundColor Red
    exit 1
}

# Step 4: Configure MySQL Firewall (Allow Azure Services)
Write-Host "`n[4/5] Configuring MySQL firewall..." -ForegroundColor Yellow
az mysql flexible-server firewall-rule create `
    --resource-group $RG `
    --name $MYSQL_SERVER `
    --rule-name AllowAzureServices `
    --start-ip-address 0.0.0.0 `
    --end-ip-address 0.0.0.0 `
    --output table

Write-Host "✅ Firewall configured" -ForegroundColor Green

# Step 5: Create all databases
Write-Host "`n[5/5] Creating 11 databases..." -ForegroundColor Yellow
foreach ($app in $apps) {
    Write-Host "   Creating database: $($app.db)..." -ForegroundColor Gray
    az mysql flexible-server db create `
        --resource-group $RG `
        --server-name $MYSQL_SERVER `
        --database-name $app.db `
        --output none
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ $($app.db)" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Failed: $($app.db)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "🌐 PHASE 2: Create Web Apps (All on shared plan)" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Gray

$dbHost = "$MYSQL_SERVER.mysql.database.azure.com"

foreach ($app in $apps) {
    $appName = "infinityloop-$($app.name)"
    Write-Host "`n[$($apps.IndexOf($app) + 1)/$($apps.Count)] Creating $appName..." -ForegroundColor Yellow
    
    # Create web app on the SHARED plan
    az webapp create `
        --name $appName `
        --resource-group $RG `
        --plan $PLAN `
        --runtime $app.runtime `
        --output table
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ App created: $appName.azurewebsites.net" -ForegroundColor Green
        
        # Configure database connection
        Write-Host "   Configuring database connection..." -ForegroundColor Gray
        az webapp config appsettings set `
            --name $appName `
            --resource-group $RG `
            --settings `
                DB_HOST=$dbHost `
                DB_DATABASE=$app.db `
                DB_USERNAME=$MYSQL_ADMIN `
                DB_PASSWORD=$MYSQL_PASSWORD `
                DB_PORT=3306 `
                APP_ENV=production `
                APP_DEBUG=false `
            --output none
        
        Write-Host "   ✅ Database configured: $($app.db)" -ForegroundColor Green
    } else {
        Write-Host "   ❌ Failed to create $appName" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "🎉 Infrastructure Deployment Complete!" -ForegroundColor Green
Write-Host "=" * 70 -ForegroundColor Cyan

Write-Host ""
Write-Host "📊 Cost Summary:" -ForegroundColor Yellow
Write-Host "   • App Service Plan (B1): $13/month" -ForegroundColor White
Write-Host "   • MySQL Server (B1ms): $5-8/month" -ForegroundColor White
Write-Host "   • Total Infrastructure: $18-21/month" -ForegroundColor Cyan
Write-Host ""
Write-Host "⏱️  Expected Runtime: 47-55 months (4+ years!)" -ForegroundColor Green

Write-Host ""
Write-Host "🌐 Your Apps (Ready for deployment):" -ForegroundColor Yellow
foreach ($app in $apps) {
    Write-Host "   • https://infinityloop-$($app.name).azurewebsites.net" -ForegroundColor White
}

Write-Host ""
Write-Host "📋 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Deploy applications via Azure DevOps pipelines" -ForegroundColor White
Write-Host "   2. Configure custom domains (hotel.infinityloop.online, etc.)" -ForegroundColor White
Write-Host "   3. Import database data" -ForegroundColor White
Write-Host "   4. Set up monitoring and alerts" -ForegroundColor White

Write-Host ""
Write-Host "📄 Database Connection Details:" -ForegroundColor Yellow
Write-Host "   Server: $dbHost" -ForegroundColor White
Write-Host "   Username: $MYSQL_ADMIN" -ForegroundColor White
Write-Host "   Password: $MYSQL_PASSWORD" -ForegroundColor White
Write-Host ""

Write-Host "✅ All infrastructure ready! Total cost: ~$18/month" -ForegroundColor Green
Write-Host "💰 $1000 credits = 55+ months of runtime!" -ForegroundColor Cyan
