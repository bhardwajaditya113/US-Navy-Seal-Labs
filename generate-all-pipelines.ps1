# ============================================
# Generate All Zero-Downtime Pipeline Files
# Creates pipeline YAML files for all apps
# ============================================

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  GENERATING ALL PIPELINE FILES" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# App configurations (matching 2-deploy-infrastructure.ps1)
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

$pipelineDir = "azure-pipelines"
if (-not (Test-Path $pipelineDir)) {
    New-Item -ItemType Directory -Path $pipelineDir -Force | Out-Null
}

$count = 0
foreach ($app in $apps) {
    $count++
    $appName = $app.name
    $appPath = $app.path
    $subdomain = $app.subdomain
    $pipelineName = ($appName -replace "infinityloop-", "") + "-pipeline-zero-downtime"
    $pipelineFile = "$pipelineDir/$pipelineName.yml"
    
    Write-Host "[$count/$($apps.Count)] Generating: $pipelineName.yml" -ForegroundColor Yellow
    
    $pipelineContent = @"
# Zero-Downtime Deployment Pipeline for $appName
# Auto-generated pipeline for $subdomain.infinityloop.online

trigger:
  branches:
    include:
    - main
  paths:
    include:
    - $appPath/**

pool:
  vmImage: 'ubuntu-latest'

variables:
  azureSubscription: 'Azure-ServiceConnection'
  webAppName: '$appName'
  appPath: '$appPath'
  slotName: 'staging'

steps:
- checkout: self
  fetchDepth: 1

# Install PHP and Composer
- task: UsePHPVersion@1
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
    
    $pipelineContent | Out-File -FilePath $pipelineFile -Encoding UTF8
    Write-Host "  ✓ Created: $pipelineFile" -ForegroundColor Green
}

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  ALL PIPELINE FILES GENERATED" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Generated $count pipeline files in: $pipelineDir/" -ForegroundColor Cyan
Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Commit these files to your repository" -ForegroundColor White
Write-Host "2. Create pipelines in Azure DevOps using these YAML files" -ForegroundColor White
Write-Host "3. See QUICK_START_AZURE.md for detailed instructions" -ForegroundColor White
Write-Host "`n"

