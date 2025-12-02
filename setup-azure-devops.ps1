# Setup Azure DevOps Pipelines for All Apps
param(
    [string]$AzureDevOpsOrg = "infinty-loop",
    [string]$ProjectName = "InfinityLoop-Apps"
)

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
$env:Path += ";C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Azure DevOps Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# App configurations
$apps = @(
    @{Name="infinityloop-api"; Path="company_website/company_website/Project/backend"; DB="company_backend"},
    @{Name="infinityloop-directory"; Path="directory_listing_website/directory_listing_website/source code"; DB="directory_listing"},
    @{Name="infinityloop-hotel"; Path="hotel_booking_reservation_system/hotel/hotel"; DB="hotel_booking"},
    @{Name="infinityloop-jobs"; Path="job_portal/job_portal/source code"; DB="job_portal"},
    @{Name="infinityloop-lms"; Path="lms_marketplace/source_code/source code"; DB="lms_marketplace"},
    @{Name="infinityloop-marketplace"; Path="multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"; DB="digital_marketplace"},
    @{Name="infinityloop-food"; Path="multi_vendor_food_marketplace/Food_Marketplace"; DB="food_marketplace"},
    @{Name="infinityloop-news"; Path="news_portal/news_portal"; DB="news_portal"},
    @{Name="infinityloop-charity"; Path="non_profit_charity_website/charity_project"; DB="charity_website"},
    @{Name="infinityloop-pos"; Path="pos_system/POS System"; DB="pos_system"},
    @{Name="infinityloop-school"; Path="school_erp/ERPschool"; DB="school_erp"}
)

Write-Host "`n[Step 1/2] Creating Azure Pipeline YAML files..." -ForegroundColor Yellow

foreach ($app in $apps) {
    $appNameShort = $app.Name -replace "infinityloop-", ""
    $pipelineFile = "azure-pipelines-$appNameShort.yml"
    
    Write-Host "  Creating pipeline for $appNameShort..." -NoNewline
    
    $pipelineYaml = @"
# Azure DevOps Pipeline - $($app.Name)
trigger:
  branches:
    include:
    - main
    - master
  paths:
    include:
    - '$($app.Path)/**'

pool:
  vmImage: 'ubuntu-latest'

variables:
  appName: '$($app.Name)'
  appPath: '$($app.Path)'
  databaseName: '$($app.DB)'
  phpVersion: '8.2'

stages:
- stage: Build
  displayName: 'Build Laravel Application'
  jobs:
  - job: BuildJob
    displayName: 'Build'
    steps:
    - task: UsePhpVersion@1
      inputs:
        versionSpec: `$(phpVersion)
      displayName: 'Setup PHP `$(phpVersion)'
    
    - script: |
        cd `$(appPath)
        php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');"
        php composer-setup.php --quiet
        rm composer-setup.php
        php composer.phar install --no-dev --optimize-autoloader --no-interaction
      displayName: 'Install Composer Dependencies'
    
    - script: |
        cd `$(appPath)
        cat > .env << EOF
        APP_NAME="`$(appName)"
        APP_ENV=production
        APP_KEY=
        APP_DEBUG=false
        APP_URL=https://`$(appName).azurewebsites.net
        
        DB_CONNECTION=mysql
        DB_HOST=`$(DB_HOST)
        DB_PORT=3306
        DB_DATABASE=`$(databaseName)
        DB_USERNAME=`$(DB_USERNAME)
        DB_PASSWORD=`$(DB_PASSWORD)
        EOF
        
        php artisan key:generate --force
        php artisan config:cache
        php artisan route:cache
        php artisan view:cache
      displayName: 'Configure Laravel Application'
      env:
        DB_HOST: `$(DB_HOST)
        DB_USERNAME: `$(DB_USERNAME)
        DB_PASSWORD: `$(DB_PASSWORD)
    
    - task: ArchiveFiles@2
      inputs:
        rootFolderOrFile: '`$(appPath)'
        includeRootFolder: false
        archiveType: 'zip'
        archiveFile: '`$(Build.ArtifactStagingDirectory)/`$(appName).zip'
        replaceExistingArchive: true
      displayName: 'Create Deployment Package'
    
    - publish: `$(Build.ArtifactStagingDirectory)/`$(appName).zip
      artifact: drop
      displayName: 'Publish Artifact'

- stage: Deploy
  displayName: 'Deploy to Azure'
  dependsOn: Build
  condition: succeeded()
  jobs:
  - deployment: DeployJob
    displayName: 'Deploy'
    environment: 'production'
    strategy:
      runOnce:
        deploy:
          steps:
          - task: AzureWebApp@1
            inputs:
              azureSubscription: 'Azure-Connection'
              appType: 'webAppLinux'
              appName: '`$(appName)'
              package: '`$(Pipeline.Workspace)/drop/`$(appName).zip'
              runtimeStack: 'PHP|8.2'
            displayName: 'Deploy to Azure App Service'
          
          - task: AzureAppServiceManage@0
            inputs:
              azureSubscription: 'Azure-Connection'
              Action: 'Restart Azure App Service'
              WebAppName: '`$(appName)'
            displayName: 'Restart App Service'

- stage: Migrate
  displayName: 'Run Database Migrations'
  dependsOn: Deploy
  condition: succeeded()
  jobs:
  - job: MigrateJob
    displayName: 'Migrate Database'
    steps:
    - task: AzureCLI@2
      inputs:
        azureSubscription: 'Azure-Connection'
        scriptType: 'bash'
        scriptLocation: 'inlineScript'
        inlineScript: |
          echo "Running migrations for `$(appName)..."
          az webapp ssh --name `$(appName) --resource-group infinityloop-prod --command "cd /home/site/wwwroot && php artisan migrate --force"
      displayName: 'Run Artisan Migrate'
"@
    
    $pipelineYaml | Out-File -FilePath $pipelineFile -Encoding UTF8 -Force
    Write-Host " Done" -ForegroundColor Green
}

Write-Host "`n[Step 2/2] Creating setup instructions..." -ForegroundColor Yellow

$instructions = @"
# Azure DevOps Setup Instructions

## Quick Start (5 Minutes!)

### Step 1: Create Azure DevOps Organization & Project (2 minutes)

1. **Go to:** https://dev.azure.com
2. **Sign in** with your Azure account (same as Azure Portal)
3. **Click:** "Create new organization" or use existing
   - Organization name: `infinty-loop` (or your choice)
4. **Click:** "+ New project"
   - Project name: `InfinityLoop-Apps`
   - Visibility: Private
   - Click "Create"

### Step 2: Connect to Azure Subscription (1 minute)

1. **In your project**, go to: Project Settings (bottom left)
2. **Click:** Service connections
3. **Click:** "Create service connection"
4. **Select:** "Azure Resource Manager"
5. **Select:** "Service principal (automatic)"
6. **Choose:**
   - Subscription: Your Azure subscription
   - Resource group: `infinityloop-prod`
   - Service connection name: `Azure-Connection`
7. **Check:** "Grant access permission to all pipelines"
8. **Click:** Save

### Step 3: Import Code from GitHub (1 minute)

1. **Go to:** Repos → Files
2. **Click:** Import repository
3. **Enter:**
   - Clone URL: `https://github.com/infinty-loop/company_website`
   - Name: `company_website`
4. **Click:** Import

OR keep using GitHub and just add pipelines there.

### Step 4: Add Pipeline Variables (1 minute)

1. **Go to:** Pipelines → Library
2. **Click:** "+ Variable group"
3. **Name:** `Database-Config`
4. **Add these variables:**

| Variable Name | Value | Secret? |
|--------------|-------|---------|
| DB_HOST | infinityloop-mysql.mysql.database.azure.com | No |
| DB_USERNAME | adminuser | No |
| DB_PASSWORD | InfinityLoop2025! | Yes ✓ |

5. **Click:** Save

---

## Deploy Your First App (5 Minutes!)

### Option A: Create Pipeline in Azure DevOps

1. **Go to:** Pipelines → Pipelines
2. **Click:** "Create Pipeline"
3. **Select:** "Azure Repos Git" (if you imported) OR "GitHub" (if using GitHub)
4. **Select:** your repository
5. **Select:** "Existing Azure Pipelines YAML file"
6. **Choose:** `/azure-pipelines-api.yml`
7. **Click:** Run

🎉 Your first app will deploy in 3-5 minutes!

### Option B: Create All 11 Pipelines at Once

For each app, repeat the above process with these pipeline files:
- azure-pipelines-api.yml
- azure-pipelines-directory.yml
- azure-pipelines-hotel.yml
- azure-pipelines-jobs.yml
- azure-pipelines-lms.yml
- azure-pipelines-marketplace.yml
- azure-pipelines-food.yml
- azure-pipelines-news.yml
- azure-pipelines-charity.yml
- azure-pipelines-pos.yml
- azure-pipelines-school.yml

**OR** run them in parallel by queueing all at once!

---

## What Happens When You Run a Pipeline?

1. ✅ **Build Stage:**
   - Checks out code from repository
   - Installs PHP 8.2
   - Runs `composer install`
   - Creates .env with database credentials
   - Generates Laravel app key
   - Caches config/routes/views
   - Creates ZIP package

2. ✅ **Deploy Stage:**
   - Uploads ZIP to Azure App Service
   - Extracts files to /home/site/wwwroot
   - Restarts the app

3. ✅ **Migrate Stage:**
   - SSHs into app container
   - Runs `php artisan migrate --force`
   - Updates database schema

**Total Time:** 3-5 minutes per app

---

## Monitor Your Deployments

**View Pipeline Runs:**
- https://dev.azure.com/$AzureDevOpsOrg/$ProjectName/_build

**View Logs:**
- Click any pipeline run
- Expand stages to see detailed logs
- Green checkmark = success!

**Test Your Apps:**
After deployment completes, visit:
- https://infinityloop-api.azurewebsites.net
- https://infinityloop-directory.azurewebsites.net
- (etc. for all 11 apps)

---

## Automatic Deployments (Set and Forget!)

Once pipelines are created, every time you:
1. Push code to GitHub/Azure Repos
2. On `main` or `master` branch
3. In the app's folder path

→ Pipeline automatically runs and deploys!

**No manual work needed ever again!** 🎉

---

## Troubleshooting

### Issue: "Service connection not found"
**Fix:** Make sure you created service connection named exactly: `Azure-Connection`

### Issue: "Database variables not found"
**Fix:** 
1. Go to Pipelines → Edit pipeline
2. Click "Variables" button
3. Link variable group: `Database-Config`

### Issue: "Composer install fails"
**Fix:** Check composer.json in your app - might need platform requirements
Add to pipeline script: `--ignore-platform-reqs`

### Issue: "Migration fails"
**Fix:** SSH isn't enabled by default. To enable:
``````bash
az webapp config set --name infinityloop-api --resource-group infinityloop-prod --linux-fx-version "PHP|8.2"
``````

---

## Cost

**Azure DevOps Pricing:**
- ✅ **FREE** for first 5 users
- ✅ **FREE** 1,800 build minutes/month
- ✅ **FREE** unlimited private repositories
- ✅ **FREE** unlimited build pipelines

**Your Usage:**
- 11 apps × 5 min each = 55 minutes
- Well within free tier!
- Deploy 30+ times per month for free

---

## Advantages Over Other Options

| Feature | Azure DevOps | GitHub Actions | Jenkins |
|---------|--------------|----------------|---------|
| Setup time | 5 min | 10 min | 2 hours |
| Azure integration | ⭐⭐⭐⭐⭐ Native | ⭐⭐⭐⭐ Good | ⭐⭐⭐ Manual |
| Cost | FREE | FREE (2000 min) | \$30/mo VM |
| Maintenance | Zero | Zero | High |
| Authentication | Automatic | Secrets | Complex |
| Parallel builds | Yes | Yes | Limited |

---

## Next Steps After Setup

1. ✅ Deploy all 11 apps (one-time, 20 minutes total)
2. ✅ Verify all apps work
3. ✅ Setup custom domains
4. ✅ Enable HTTPS
5. ✅ Enjoy automatic deployments forever!

---

## Support

**Azure DevOps Documentation:**
- https://docs.microsoft.com/azure/devops/pipelines/

**Azure App Service Deployment:**
- https://docs.microsoft.com/azure/devops/pipelines/targets/webapp

**PHP on Azure:**
- https://docs.microsoft.com/azure/app-service/quickstart-php

---

## Summary

**Total Setup Time:** ~10 minutes
**Total Deployment Time:** ~5 minutes per app (or all in parallel)
**Monthly Cost:** \$0 (free tier)
**Future Deployments:** Automatic on git push

**You'll have all 11 apps deployed and working within 30 minutes!**

Good luck! 🚀
"@

$instructions | Out-File -FilePath "AZURE-DEVOPS-SETUP.md" -Encoding UTF8 -Force

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nCreated:" -ForegroundColor Yellow
Write-Host "  - 11 Azure Pipeline YAML files" -ForegroundColor White
Write-Host "  - AZURE-DEVOPS-SETUP.md (complete guide)" -ForegroundColor White

Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "Step 1: Go to https://dev.azure.com" -ForegroundColor White
Write-Host "Step 2: Create organization and project" -ForegroundColor White
Write-Host "Step 3: Create Azure service connection" -ForegroundColor White
Write-Host "Step 4: Import your GitHub repo" -ForegroundColor White
Write-Host "Step 5: Create first pipeline with azure-pipelines-api.yml" -ForegroundColor White
Write-Host "Step 6: Watch it deploy automatically" -ForegroundColor White

Write-Host "`nTotal time to first deployed app: 10 minutes" -ForegroundColor Green
Write-Host "Total time for all 11 apps: 30 minutes" -ForegroundColor Green

Write-Host ""
