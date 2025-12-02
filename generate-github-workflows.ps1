# Generate GitHub Actions Workflows for All Apps

$apps = @(
    @{Name="api"; WebApp="infinityloop-api"; Path="company_website/company_website/Project"; DB="company_backend"},
    @{Name="directory"; WebApp="infinityloop-directory"; Path="directory_listing_website/directory_listing_website/source code"; DB="directory_listing"},
    @{Name="hotel"; WebApp="infinityloop-hotel"; Path="hotel_booking_reservation_system/hotel/hotel"; DB="hotel_booking"},
    @{Name="jobs"; WebApp="infinityloop-jobs"; Path="job_portal/job_portal/source code"; DB="job_portal"},
    @{Name="lms"; WebApp="infinityloop-lms"; Path="lms_marketplace/source_code/source code"; DB="lms_marketplace"},
    @{Name="marketplace"; WebApp="infinityloop-marketplace"; Path="multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"; DB="digital_marketplace"},
    @{Name="food"; WebApp="infinityloop-food"; Path="multi_vendor_food_marketplace/Food_Marketplace"; DB="food_marketplace"},
    @{Name="news"; WebApp="infinityloop-news"; Path="news_portal/news_portal"; DB="news_portal"},
    @{Name="charity"; WebApp="infinityloop-charity"; Path="non_profit_charity_website/charity_project"; DB="charity_website"},
    @{Name="pos"; WebApp="infinityloop-pos"; Path="pos_system/POS System"; DB="pos_system"},
    @{Name="school"; WebApp="infinityloop-school"; Path="school_erp/ERPschool"; DB="school_erp"}
)

$workflowDir = ".github\workflows"
if (-not (Test-Path $workflowDir)) {
    New-Item -ItemType Directory -Path $workflowDir -Force | Out-Null
}

Write-Host "`n=== GENERATING GITHUB ACTIONS WORKFLOWS ===" -ForegroundColor Cyan
Write-Host "Creating CI/CD pipelines for $($apps.Count) Laravel apps`n"

foreach ($app in $apps) {
    $workflowFile = "$workflowDir\deploy-$($app.Name).yml"
    
    Write-Host "[$($apps.IndexOf($app) + 1)/$($apps.Count)] Creating: $workflowFile" -NoNewline
    
    $workflowContent = @"
name: Deploy $($app.Name.ToUpper()) App

on:
  push:
    branches: [ main, master ]
    paths:
      - '$($app.Path)/**'
      - '.github/workflows/deploy-$($app.Name).yml'
  workflow_dispatch:

env:
  AZURE_WEBAPP_NAME: $($app.WebApp)
  PHP_VERSION: '8.2'
  APP_PATH: '$($app.Path)'

jobs:
  build-and-deploy:
    runs-on: ubuntu-latest
    
    steps:
    - name: Checkout code
      uses: actions/checkout@v4

    - name: Setup PHP
      uses: shivammathur/setup-php@v2
      with:
        php-version: `${{ env.PHP_VERSION }}
        extensions: mbstring, xml, ctype, iconv, intl, pdo, pdo_mysql, dom, filter, gd, json, mbstring, zip
        coverage: none

    - name: Check if Composer exists
      id: check_composer
      run: |
        if [ -f "`${{ env.APP_PATH }}/composer.json" ]; then
          echo "has_composer=true" >> `$GITHUB_OUTPUT
        else
          echo "has_composer=false" >> `$GITHUB_OUTPUT
        fi

    - name: Install Composer dependencies
      if: steps.check_composer.outputs.has_composer == 'true'
      working-directory: `${{ env.APP_PATH }}
      run: |
        composer install --no-dev --optimize-autoloader --no-interaction --prefer-dist

    - name: Create .env file
      working-directory: `${{ env.APP_PATH }}
      run: |
        cat > .env << 'EOF'
        APP_NAME=InfinityLoop
        APP_ENV=production
        APP_KEY=
        APP_DEBUG=false
        APP_URL=https://`${{ env.AZURE_WEBAPP_NAME }}.azurewebsites.net

        LOG_CHANNEL=stack
        LOG_LEVEL=error

        DB_CONNECTION=mysql
        DB_HOST=`${{ secrets.DB_HOST }}
        DB_PORT=3306
        DB_DATABASE=$($app.DB)
        DB_USERNAME=`${{ secrets.DB_USERNAME }}
        DB_PASSWORD=`${{ secrets.DB_PASSWORD }}

        BROADCAST_DRIVER=log
        CACHE_DRIVER=file
        FILESYSTEM_DRIVER=local
        QUEUE_CONNECTION=sync
        SESSION_DRIVER=file
        SESSION_LIFETIME=120
        EOF

    - name: Generate Application Key
      working-directory: `${{ env.APP_PATH }}
      run: |
        if [ -f "artisan" ]; then
          php artisan key:generate --force
          php artisan config:cache
          php artisan route:cache
          php artisan view:cache
        fi

    - name: Create deployment package
      run: |
        cd `${{ env.APP_PATH }}
        zip -r `${{ github.workspace }}/deploy.zip . -x "*.git*" "tests/*" "node_modules/*"

    - name: Deploy to Azure Web App
      uses: azure/webapps-deploy@v2
      with:
        app-name: `${{ env.AZURE_WEBAPP_NAME }}
        publish-profile: `${{ secrets.AZURE_WEBAPP_PUBLISH_PROFILE_$($app.Name.ToUpper()) }}
        package: deploy.zip

    - name: Run Database Migrations
      run: |
        echo "Database migrations should be run manually via Kudu console:"
        echo "ssh to https://`${{ env.AZURE_WEBAPP_NAME }}.scm.azurewebsites.net"
        echo "Run: cd /home/site/wwwroot && php artisan migrate --force"
"@

    Set-Content -Path $workflowFile -Value $workflowContent -Force
    Write-Host " ✅" -ForegroundColor Green
}

Write-Host "`n=== SETUP INSTRUCTIONS ===" -ForegroundColor Cyan
Write-Host @"

1. GET AZURE PUBLISH PROFILES
   Run this script to download all publish profiles:
   .\get-publish-profiles.ps1

2. ADD GITHUB SECRETS
   Go to: https://github.com/infinty-loop/company_website/settings/secrets/actions
   Add these secrets:
   
   - DB_HOST: infinityloop-mysql.mysql.database.azure.com
   - DB_USERNAME: adminuser
   - DB_PASSWORD: InfinityLoop2025!
   
   - AZURE_WEBAPP_PUBLISH_PROFILE_API (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_DIRECTORY (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_HOTEL (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_JOBS (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_LMS (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_MARKETPLACE (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_FOOD (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_NEWS (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_CHARITY (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_POS (from step 1)
   - AZURE_WEBAPP_PUBLISH_PROFILE_SCHOOL (from step 1)

3. PUSH TO GITHUB
   git add .
   git commit -m "Add GitHub Actions CI/CD workflows"
   git push origin main

4. AUTOMATIC DEPLOYMENT
   - Every push to main branch triggers deployment
   - Or manually trigger via GitHub Actions tab
   - Each app deploys only when its files change

"@ -ForegroundColor Yellow

Write-Host "✅ All $($apps.Count) workflow files created!" -ForegroundColor Green
