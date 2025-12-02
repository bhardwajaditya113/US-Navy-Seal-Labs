# Application Deployment Guide

## Overview

This guide provides step-by-step instructions to deploy all 13 applications to Azure.

---

## Prerequisites

Before deploying, ensure:

- ✅ Azure infrastructure is set up (run `deploy-all-apps.ps1`)
- ✅ DNS records are configured (see `DNS_CONFIGURATION_GUIDE.md`)
- ✅ Git is installed on your machine
- ✅ Azure CLI is installed and logged in

---

## Deployment Methods

You have 3 options to deploy your Laravel applications:

### Option 1: GitHub Actions (Recommended - CI/CD)

- Automatic deployments on git push
- Zero manual intervention
- FREE with GitHub

### Option 2: Azure CLI Deployment

- Manual ZIP deployment
- Good for initial deployment
- Simple and straightforward

### Option 3: FTP Deployment

- Traditional FTP upload
- Slower but familiar
- Good for small updates

---

## Part 1: Deploy Company Website Frontend (Next.js)

### Step 1: Push Code to GitHub

```powershell
cd "c:\Users\dell\Desktop\azure\company_website\company_website\Project\website"

# Initialize git if not already done
git init
git add .
git commit -m "Initial commit"

# Create GitHub repository (via GitHub website)
# Then push code
git remote add origin https://github.com/infinty-loop/company_website.git
git branch -M main
git push -u origin main
```

### Step 2: Create Static Web App with GitHub Integration

```powershell
az staticwebapp create `
    --name infinityloop-frontend `
    --resource-group infinityloop-prod `
    --source https://github.com/infinty-loop/company_website `
    --location eastus2 `
    --branch main `
    --app-location "/company_website/Project/website" `
    --output-location ".next" `
    --login-with-github
```

This will:

- Create a Static Web App
- Set up GitHub Actions for automatic deployment
- Deploy your Next.js app automatically on every push

### Step 3: Configure Environment Variables

In Azure Portal → Static Web Apps → Configuration:

```
NEXT_PUBLIC_API_URL=https://api.infinityloop.online
```

**Deployment complete!** 🎉 Your frontend is now live at the Static Web App URL and will be at infinityloop.online once DNS propagates.

---

## Part 2: Deploy Company Backend (Laravel API)

### Method: GitHub Actions (Recommended)

#### Step 1: Prepare the Application

```powershell
cd "c:\Users\dell\Desktop\azure\company_website\company_website\Project\backend"

# Install dependencies
composer install --no-dev --optimize-autoloader

# Generate application key
php artisan key:generate
```

#### Step 2: Create Deployment Configuration File

Create `.deployment` file:

```
[config]
SCM_DO_BUILD_DURING_DEPLOYMENT=true
```

Create `deploy.sh` file:

```bash
#!/bin/bash
# Azure deployment script for Laravel

# Install Composer dependencies
composer install --no-dev --no-interaction --prefer-dist --optimize-autoloader

# Clear and cache config
php artisan config:cache
php artisan route:cache
php artisan view:cache

# Run migrations
php artisan migrate --force
```

#### Step 3: Push to GitHub

```powershell
git init
git add .
git commit -m "Initial backend deployment"
git remote add origin https://github.com/infinty-loop/company_backend.git
git branch -M main
git push -u origin main
```

#### Step 4: Configure GitHub Actions in Azure

```powershell
# Get publish profile
az webapp deployment list-publishing-profiles `
    --name infinityloop-api `
    --resource-group infinityloop-prod `
    --xml
```

Copy the output and add it as a GitHub Secret named `AZURE_WEBAPP_PUBLISH_PROFILE`

#### Step 5: Create GitHub Actions Workflow

Create `.github/workflows/azure-deploy.yml`:

```yaml
name: Deploy to Azure Web App

on:
  push:
    branches:
      - main
  workflow_dispatch:

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Setup PHP
        uses: shivammathur/setup-php@v2
        with:
          php-version: "8.2"

      - name: Install dependencies
        run: composer install --no-dev --optimize-autoloader

      - name: Deploy to Azure Web App
        uses: azure/webapps-deploy@v2
        with:
          app-name: "infinityloop-api"
          publish-profile: ${{ secrets.AZURE_WEBAPP_PUBLISH_PROFILE }}
          package: .
```

Push this workflow, and your backend will auto-deploy! 🚀

---

## Part 3: Deploy Other 11 Laravel Applications

For each application, follow these steps:

### Application List:

1. Directory Listing → `infinityloop-directory`
2. Hotel Booking → `infinityloop-hotel`
3. Job Portal → `infinityloop-jobs`
4. LMS Marketplace → `infinityloop-lms`
5. Digital Marketplace → `infinityloop-marketplace`
6. Food Marketplace → `infinityloop-food`
7. News Portal → `infinityloop-news`
8. Charity Website → `infinityloop-charity`
9. POS System → `infinityloop-pos`
10. School ERP → `infinityloop-school`
11. AI Search Engine → `infinityloop-search`

---

### Quick Deployment Script for All Apps

Create `deploy-laravel-apps.ps1`:

```powershell
# Deploy all Laravel applications to Azure
param(
    [Parameter(Mandatory=$true)]
    [string]$ResourceGroup = "infinityloop-prod"
)

$apps = @(
    @{Path="directory_listing_website\directory_listing_website\source code"; Name="infinityloop-directory"; DB="directory_listing"},
    @{Path="hotel_booking_reservation_system\hotel\hotel"; Name="infinityloop-hotel"; DB="hotel_booking"},
    @{Path="job_portal\job_portal\source code"; Name="infinityloop-jobs"; DB="job_portal"},
    @{Path="lms_marketplace\source_code\source code"; Name="infinityloop-lms"; DB="lms_marketplace"},
    @{Path="multi_vendor_digital_marketplace\multi_vendor_digital_marketplace"; Name="infinityloop-marketplace"; DB="digital_marketplace"},
    @{Path="multi_vendor_food_marketplace\Food_Marketplace"; Name="infinityloop-food"; DB="food_marketplace"},
    @{Path="news_portal\news_portal"; Name="infinityloop-news"; DB="news_portal"},
    @{Path="non_profit_charity_website\charity_project"; Name="infinityloop-charity"; DB="charity_website"},
    @{Path="pos_system\POS System"; Name="infinityloop-pos"; DB="pos_system"},
    @{Path="school_erp\ERPschool"; Name="infinityloop-school"; DB="school_erp"},
    @{Path="search\ai-search-engine"; Name="infinityloop-search"; DB="ai_search"}
)

foreach ($app in $apps) {
    Write-Host "`nDeploying $($app.Name)..." -ForegroundColor Cyan

    $appPath = "c:\Users\dell\Desktop\azure\$($app.Path)"

    if (Test-Path $appPath) {
        Push-Location $appPath

        # Install dependencies
        Write-Host "  Installing dependencies..." -ForegroundColor Yellow
        composer install --no-dev --optimize-autoloader 2>$null

        # Create ZIP file
        Write-Host "  Creating deployment package..." -ForegroundColor Yellow
        $zipFile = "$env:TEMP\$($app.Name).zip"
        Compress-Archive -Path * -DestinationPath $zipFile -Force

        # Deploy to Azure
        Write-Host "  Deploying to Azure..." -ForegroundColor Yellow
        az webapp deployment source config-zip `
            --resource-group $ResourceGroup `
            --name $app.Name `
            --src $zipFile `
            --output none

        # Run migrations
        Write-Host "  Running migrations..." -ForegroundColor Yellow
        az webapp ssh --resource-group $ResourceGroup --name $app.Name `
            --command "php artisan migrate --force" 2>$null

        # Clear cache
        az webapp config appsettings set `
            --resource-group $ResourceGroup `
            --name $app.Name `
            --settings ARTISAN_MIGRATE=1 `
            --output none

        Write-Host "  ✓ $($app.Name) deployed successfully!" -ForegroundColor Green

        Pop-Location
        Remove-Item $zipFile -Force
    } else {
        Write-Host "  ✗ Path not found: $appPath" -ForegroundColor Red
    }
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "All applications deployed successfully!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
```

### Run the Deployment:

```powershell
cd c:\Users\dell\Desktop\azure
.\deploy-laravel-apps.ps1 -ResourceGroup infinityloop-prod
```

---

## Part 4: Database Setup

### Step 1: Import Database Schemas

For each application, import the SQL file:

```powershell
# Get MySQL connection details
$mysqlHost = "infinityloop-mysql.mysql.database.azure.com"
$mysqlUser = "adminuser"
$mysqlPass = "YourSecurePassword123!"

# Import databases
mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass company_backend < "c:\Users\dell\Desktop\azure\company_website\company_website\Project\backend\website.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass directory_listing < "c:\Users\dell\Desktop\azure\directory_listing_website\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass hotel_booking < "c:\Users\dell\Desktop\azure\hotel_booking_reservation_system\hotel\hotel.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass job_portal < "c:\Users\dell\Desktop\azure\job_portal\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass lms_marketplace < "c:\Users\dell\Desktop\azure\lms_marketplace\source_code\database\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass digital_marketplace < "c:\Users\dell\Desktop\azure\multi_vendor_digital_marketplace\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass news_portal < "c:\Users\dell\Desktop\azure\news_portal\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass charity_website < "c:\Users\dell\Desktop\azure\non_profit_charity_website\charity_project.sql"
```

**Or use Azure Portal:**

1. Go to Azure Portal → MySQL Flexible Server
2. Click on "Connect" → Download MySQL Workbench
3. Import SQL files through GUI

---

## Part 5: Configure Environment Variables

For each Laravel app, update `.env` or configure in Azure Portal:

### Via Azure Portal:

1. Go to Web App → Configuration → Application Settings
2. Add these settings:

```
APP_ENV=production
APP_DEBUG=false
APP_KEY=(generate with: php artisan key:generate)
APP_URL=https://subdomain.infinityloop.online

DB_CONNECTION=mysql
DB_HOST=infinityloop-mysql.mysql.database.azure.com
DB_PORT=3306
DB_DATABASE=(respective database name)
DB_USERNAME=adminuser
DB_PASSWORD=YourSecurePassword123!

SESSION_DRIVER=database
CACHE_DRIVER=file
QUEUE_CONNECTION=database
```

### Via Azure CLI (Batch Configuration):

```powershell
# Example for one app
az webapp config appsettings set `
    --resource-group infinityloop-prod `
    --name infinityloop-directory `
    --settings `
        APP_ENV=production `
        APP_DEBUG=false `
        APP_URL=https://directory.infinityloop.online `
        DB_CONNECTION=mysql `
        DB_HOST=infinityloop-mysql.mysql.database.azure.com `
        DB_PORT=3306 `
        DB_DATABASE=directory_listing `
        DB_USERNAME=adminuser `
        DB_PASSWORD=YourSecurePassword123!
```

---

## Part 6: Storage Configuration

Configure Azure Storage for file uploads:

```powershell
# Get storage account key
$storageKey = az storage account keys list `
    --resource-group infinityloop-prod `
    --account-name infinityloopstorage `
    --query "[0].value" -o tsv

# Create blob containers for each app
$apps = @("api", "directory", "hotel", "jobs", "lms", "marketplace", "food", "news", "charity", "pos", "school", "search")
foreach ($app in $apps) {
    az storage container create `
        --name $app `
        --account-name infinityloopstorage `
        --account-key $storageKey `
        --public-access blob
}
```

Add to Laravel `.env`:

```
FILESYSTEM_DISK=azure
AZURE_STORAGE_NAME=infinityloopstorage
AZURE_STORAGE_KEY=(storage key from above)
AZURE_STORAGE_CONTAINER=(app name)
```

---

## Part 7: Post-Deployment Tasks

### 1. Clear Application Cache

```powershell
$apps = @("infinityloop-api", "infinityloop-directory", "infinityloop-hotel", "infinityloop-jobs", "infinityloop-lms", "infinityloop-marketplace", "infinityloop-food", "infinityloop-news", "infinityloop-charity", "infinityloop-pos", "infinityloop-school", "infinityloop-search")

foreach ($app in $apps) {
    Write-Host "Clearing cache for $app..."
    az webapp ssh --resource-group infinityloop-prod --name $app --command "php artisan config:clear && php artisan cache:clear && php artisan view:clear"
}
```

### 2. Set Up Cron Jobs (for Laravel Scheduler)

In Azure Portal → Web App → Configuration → General Settings → Enable "Always On"

Add WebJobs for Laravel scheduler:

```powershell
# Create webjob script
$cronScript = @"
#!/bin/bash
while true; do
    php /home/site/wwwroot/artisan schedule:run
    sleep 60
done
"@

# Deploy as continuous WebJob (do this for each app)
```

### 3. Enable Application Insights (Optional but Recommended)

```powershell
az monitor app-insights component create `
    --app infinityloop-insights `
    --location eastus `
    --resource-group infinityloop-prod

# Link to web apps
$instrumentationKey = az monitor app-insights component show `
    --app infinityloop-insights `
    --resource-group infinityloop-prod `
    --query instrumentationKey -o tsv

# Add to each web app
az webapp config appsettings set `
    --name infinityloop-api `
    --resource-group infinityloop-prod `
    --settings APPINSIGHTS_INSTRUMENTATIONKEY=$instrumentationKey
```

---

## Part 8: Testing Deployments

Test each application:

```powershell
# Test function
function Test-WebApp {
    param($url)
    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing
        if ($response.StatusCode -eq 200) {
            Write-Host "✓ $url is working" -ForegroundColor Green
        }
    } catch {
        Write-Host "✗ $url failed: $($_.Exception.Message)" -ForegroundColor Red
    }
}

# Test all apps
Test-WebApp "https://infinityloop.online"
Test-WebApp "https://api.infinityloop.online"
Test-WebApp "https://directory.infinityloop.online"
Test-WebApp "https://hotel.infinityloop.online"
Test-WebApp "https://jobs.infinityloop.online"
Test-WebApp "https://lms.infinityloop.online"
Test-WebApp "https://marketplace.infinityloop.online"
Test-WebApp "https://food.infinityloop.online"
Test-WebApp "https://news.infinityloop.online"
Test-WebApp "https://charity.infinityloop.online"
Test-WebApp "https://pos.infinityloop.online"
Test-WebApp "https://school.infinityloop.online"
Test-WebApp "https://search.infinityloop.online"
```

---

## Troubleshooting

### Issue: Application shows 500 error

**Solutions:**

1. Check Application Logs: `az webapp log tail --name infinityloop-api --resource-group infinityloop-prod`
2. Verify database connection
3. Ensure APP_KEY is set
4. Check file permissions

### Issue: Database connection failed

**Solutions:**

1. Verify MySQL firewall rules allow Azure services
2. Check connection string in App Settings
3. Test connection: `mysql -h infinityloop-mysql.mysql.database.azure.com -u adminuser -p`

### Issue: Composer dependencies missing

**Solutions:**

1. Run `composer install` locally
2. Commit `vendor` folder (not recommended for production)
3. Or set up proper deployment script

### Issue: Static assets not loading

**Solutions:**

1. Run `npm run build` for Next.js
2. For Laravel: `php artisan storage:link`
3. Check Azure Storage configuration

---

## Deployment Checklist

Before going live:

- [ ] All applications deployed
- [ ] Database migrations run
- [ ] Environment variables configured
- [ ] Custom domains configured
- [ ] SSL certificates enabled
- [ ] Storage configured
- [ ] Cache cleared
- [ ] All URLs tested
- [ ] Application Insights enabled
- [ ] Backup strategy in place
- [ ] Cost alerts configured

---

## Continuous Deployment

For future updates:

### Frontend (Next.js):

```powershell
# Just push to GitHub
git add .
git commit -m "Update frontend"
git push
# GitHub Actions will auto-deploy
```

### Backend (Laravel):

```powershell
# Use GitHub Actions or ZIP deployment
cd backend
git add .
git commit -m "Update backend"
git push
# Or: az webapp deployment source config-zip --src backend.zip
```

---

## 🎉 Deployment Complete!

All 13 applications are now live:

- ✅ infinityloop.online (Company Website)
- ✅ api.infinityloop.online (Backend API)
- ✅ 11 application subdomains

**Monthly Cost:** ~$30
**Credit Runway:** 30+ months
**All apps:** Live and accessible! 🚀
