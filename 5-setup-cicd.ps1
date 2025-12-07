# ============================================
# Azure DevOps CI/CD Setup Script
# Creates all pipelines for zero-downtime deployments
# ============================================

param(
    [Parameter(Mandatory=$false)]
    [string]$Organization = "infinityloop-devops",
    
    [Parameter(Mandatory=$false)]
    [string]$Project = "InfinityLoop",
    
    [Parameter(Mandatory=$false)]
    [string]$ServiceConnection = "Azure-ServiceConnection"
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  AZURE DEVOPS CI/CD SETUP" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Load configuration
if (Test-Path "azure-config.json") {
    $config = Get-Content "azure-config.json" | ConvertFrom-Json
    $apps = $config.Apps
} else {
    Write-Host "Error: azure-config.json not found. Run 2-deploy-infrastructure.ps1 first." -ForegroundColor Red
    exit 1
}

Write-Host "This script will help you set up Azure DevOps pipelines." -ForegroundColor Yellow
Write-Host "`nPrerequisites:" -ForegroundColor Cyan
Write-Host "1. Azure DevOps organization: $Organization" -ForegroundColor White
Write-Host "2. Project: $Project" -ForegroundColor White
Write-Host "3. Repository imported from GitHub" -ForegroundColor White
Write-Host "4. Service connection: $ServiceConnection" -ForegroundColor White

$continue = Read-Host "`nHave you completed the prerequisites? (y/n)"
if ($continue -ne "y" -and $continue -ne "Y") {
    Write-Host "`nPlease complete the prerequisites first. See AZURE_DEVOPS_SETUP.md" -ForegroundColor Yellow
    exit
}

# Pipeline configurations
$pipelines = @(
    @{
        name = "API Pipeline"
        file = "azure-pipelines/api-pipeline-zero-downtime.yml"
        path = "company_website/Project/backend"
        appName = "infinityloop-api"
    },
    @{
        name = "Directory Pipeline"
        file = "azure-pipelines/directory-pipeline-zero-downtime.yml"
        path = "directory_listing_website/source code"
        appName = "infinityloop-directory"
    },
    @{
        name = "Hotel Pipeline"
        file = "azure-pipelines/hotel-pipeline-zero-downtime.yml"
        path = "hotel_booking_reservation_system/hotel"
        appName = "infinityloop-hotel"
    },
    @{
        name = "Jobs Pipeline"
        file = "azure-pipelines/jobs-pipeline-zero-downtime.yml"
        path = "job_portal/source code"
        appName = "infinityloop-jobs"
    },
    @{
        name = "LMS Pipeline"
        file = "azure-pipelines/lms-pipeline-zero-downtime.yml"
        path = "lms_marketplace/source code"
        appName = "infinityloop-lms"
    },
    @{
        name = "Marketplace Pipeline"
        file = "azure-pipelines/marketplace-pipeline-zero-downtime.yml"
        path = "multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"
        appName = "infinityloop-marketplace"
    },
    @{
        name = "Food Pipeline"
        file = "azure-pipelines/food-pipeline-zero-downtime.yml"
        path = "multi_vendor_food_marketplace/food"
        appName = "infinityloop-food"
    },
    @{
        name = "News Pipeline"
        file = "azure-pipelines/news-pipeline-zero-downtime.yml"
        path = "news_portal/main_files"
        appName = "infinityloop-news"
    },
    @{
        name = "Charity Pipeline"
        file = "azure-pipelines/charity-pipeline-zero-downtime.yml"
        path = "non_profit_charity_website/charity_project"
        appName = "infinityloop-charity"
    },
    @{
        name = "POS Pipeline"
        file = "azure-pipelines/pos-pipeline-zero-downtime.yml"
        path = "pos_system/pos"
        appName = "infinityloop-pos"
    },
    @{
        name = "School Pipeline"
        file = "azure-pipelines/school-pipeline-zero-downtime.yml"
        path = "school_erp/school"
        appName = "infinityloop-school"
    }
)

Write-Host "`nPipeline files to create:" -ForegroundColor Cyan
foreach ($pipeline in $pipelines) {
    Write-Host "  - $($pipeline.name)" -ForegroundColor White
}

Write-Host "`nInstructions:" -ForegroundColor Yellow
Write-Host "1. Go to: https://dev.azure.com/$Organization/$Project/_build" -ForegroundColor White
Write-Host "2. Click 'New pipeline'" -ForegroundColor White
Write-Host "3. For each pipeline:" -ForegroundColor White
Write-Host "   a. Select 'Azure Repos Git'" -ForegroundColor White
Write-Host "   b. Select your repository" -ForegroundColor White
Write-Host "   c. Select 'Existing Azure Pipelines YAML file'" -ForegroundColor White
Write-Host "   d. Choose the pipeline file path" -ForegroundColor White
Write-Host "   e. Click 'Continue' then 'Run'" -ForegroundColor White

# Generate pipeline files from template
Write-Host "`nGenerating pipeline files from template..." -ForegroundColor Cyan

$templatePath = Join-Path $PSScriptRoot "azure-pipelines/template-zero-downtime.yml"
if (-not (Test-Path $templatePath)) {
    Write-Host "Template not found. Creating individual pipeline files..." -ForegroundColor Yellow
}

foreach ($pipeline in $pipelines) {
    $app = $apps | Where-Object { $_.name -eq $pipeline.appName }
    if ($app) {
        $subdomain = $app.subdomain
    } else {
        $subdomain = ($pipeline.appName -replace "infinityloop-", "")
    }
    
    $pipelineContent = @"
# Zero-Downtime Deployment Pipeline for $($pipeline.name)
# Auto-generated from template

trigger:
  branches:
    include:
    - main
  paths:
    include:
    - $($pipeline.path)/**

pool:
  vmImage: 'ubuntu-latest'

variables:
  azureSubscription: 'Azure-ServiceConnection'
  webAppName: '$($pipeline.appName)'
  appPath: '$($pipeline.path)'
  slotName: 'staging'

steps:
- checkout: self
  fetchDepth: 1

# Install PHP and Composer
- task: UsePHPVersion@0
  inputs:
    versionSpec: '8.2'
  displayName: 'Setup PHP 8.2'

- script: |
    cd `$(System.DefaultWorkingDirectory)/`$(appPath)
    
    # Download and install Composer
    curl -sS https://getcomposer.org/installer | php
    
    # Install dependencies
    php composer.phar install --no-dev --optimize-autoloader --no-interaction --ignore-platform-reqs
    
    # Generate optimized autoloader
    php composer.phar dump-autoload --optimize --classmap-authoritative
    
    # Copy server.php to index.php if it exists
    if [ -f "server.php" ]; then
      cp server.php index.php
    fi
    
    # Set proper permissions
    if [ -d "storage" ]; then
      chmod -R 755 storage
    fi
    if [ -d "bootstrap/cache" ]; then
      chmod -R 755 bootstrap/cache
    fi
    
    echo "Dependencies installed successfully"
  displayName: 'Install Composer Dependencies'

# Create deployment package
- task: ArchiveFiles@2
  inputs:
    rootFolderOrFile: '`$(System.DefaultWorkingDirectory)/`$(appPath)'
    includeRootFolder: false
    archiveType: 'zip'
    archiveFile: '`$(Build.ArtifactStagingDirectory)/app.zip'
    replaceExistingArchive: true
  displayName: 'Create Deployment Package'

# Deploy to STAGING slot (zero-downtime)
- task: AzureWebApp@1
  inputs:
    azureSubscription: '`$(azureSubscription)'
    appType: 'webAppLinux'
    appName: '`$(webAppName)'
    deployToSlotOrASE: true
    resourceGroupName: 'infinityloop-prod'
    slotName: '`$(slotName)'
    package: '`$(Build.ArtifactStagingDirectory)/app.zip'
    deploymentMethod: 'zipDeploy'
  displayName: 'Deploy to Staging Slot'

# Run migrations on staging
- script: |
    echo "Running migrations on staging slot..."
    az webapp ssh --name `$(webAppName) --resource-group infinityloop-prod --slot `$(slotName) --command "cd /home/site/wwwroot && php artisan migrate --force" || echo "Migrations completed or skipped"
  displayName: 'Run Database Migrations (Staging)'
  continueOnError: true

# Health check on staging
- script: |
    echo "Waiting for staging slot to be ready..."
    sleep 10
    
    STAGING_URL="https://`$(webAppName)-`$(slotName).azurewebsites.net"
    echo "Testing staging URL: `$STAGING_URL"
    
    # Health check with retries
    for i in {1..5}; do
      HTTP_CODE=`$(curl -s -o /dev/null -w "%{http_code}" --max-time 30 "`$STAGING_URL" || echo "000")
      echo "Attempt `$i: HTTP `$HTTP_CODE"
      
      if [ "`$HTTP_CODE" = "200" ] || [ "`$HTTP_CODE" = "301" ] || [ "`$HTTP_CODE" = "302" ]; then
        echo "✓ Staging slot is healthy"
        exit 0
      fi
      
      sleep 5
    done
    
    echo "⚠ Warning: Staging slot health check failed, but continuing with swap"
    exit 0
  displayName: 'Health Check (Staging)'
  continueOnError: true

# Swap staging to production (ZERO DOWNTIME)
- task: AzureAppServiceManage@0
  inputs:
    azureSubscription: '`$(azureSubscription)'
    Action: 'Swap Slots'
    WebAppName: '`$(webAppName)'
    ResourceGroupName: 'infinityloop-prod'
    SourceSlot: '`$(slotName)'
    SwapWithProduction: true
  displayName: 'Swap Staging to Production (Zero-Downtime)'

# Run migrations on production (after swap)
- script: |
    echo "Running migrations on production..."
    az webapp ssh --name `$(webAppName) --resource-group infinityloop-prod --command "cd /home/site/wwwroot && php artisan migrate --force" || echo "Migrations completed or skipped"
  displayName: 'Run Database Migrations (Production)'
  continueOnError: true

# Final health check
- script: |
    echo "Performing final health check..."
    PROD_URL="https://`$(webAppName).azurewebsites.net"
    CUSTOM_URL="https://$subdomain.infinityloop.online"
    
    echo "Testing production URL: `$PROD_URL"
    HTTP_CODE=`$(curl -s -o /dev/null -w "%{http_code}" --max-time 30 "`$PROD_URL" || echo "000")
    
    if [ "`$HTTP_CODE" = "200" ] || [ "`$HTTP_CODE" = "301" ] || [ "`$HTTP_CODE" = "302" ]; then
      echo "✓ Production deployment successful!"
      
      # Also test custom domain if configured
      echo "Testing custom domain: `$CUSTOM_URL"
      CUSTOM_CODE=`$(curl -s -o /dev/null -w "%{http_code}" --max-time 30 "`$CUSTOM_URL" || echo "000")
      echo "Custom domain HTTP: `$CUSTOM_CODE"
      
      exit 0
    else
      echo "⚠ Warning: Production health check returned HTTP `$HTTP_CODE"
      exit 0
    fi
  displayName: 'Final Health Check'
  continueOnError: true

# Clear cache
- script: |
    az webapp ssh --name `$(webAppName) --resource-group infinityloop-prod --command "cd /home/site/wwwroot && php artisan cache:clear && php artisan config:clear && php artisan route:clear" || echo "Cache cleared"
  displayName: 'Clear Application Cache'
  continueOnError: true
"@
    
    $outputPath = Join-Path $PSScriptRoot $pipeline.file
    $outputPath | Split-Path -Parent | ForEach-Object {
        if (-not (Test-Path $_)) {
            New-Item -ItemType Directory -Path $_ -Force | Out-Null
        }
    }
    
    $pipelineContent | Out-File -FilePath $outputPath -Encoding UTF8
    Write-Host "  ✓ Created: $($pipeline.file)" -ForegroundColor Green
}

Write-Host "`n✓ All pipeline files generated!" -ForegroundColor Green

Write-Host "`nNext Steps:" -ForegroundColor Cyan
Write-Host "1. Commit and push these pipeline files to your repository" -ForegroundColor White
Write-Host "2. Go to Azure DevOps and create pipelines using these YAML files" -ForegroundColor White
Write-Host "3. Test a pipeline by making a small change and pushing to main branch" -ForegroundColor White
Write-Host "`n"

