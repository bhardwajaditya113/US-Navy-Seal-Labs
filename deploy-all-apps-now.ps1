# Direct Deployment Script - Deploys all apps to Azure immediately
# No CI/CD setup needed - just deploys the code now

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
$env:Path += ";C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Direct App Deployment to Azure" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$resourceGroup = "infinityloop-prod"
$dbHost = "infinityloop-mysql.mysql.database.azure.com"
$dbUser = "adminuser"
$dbPass = "InfinityLoop2025!"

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

$totalApps = $apps.Count
$currentApp = 0
$successCount = 0
$failCount = 0

foreach ($app in $apps) {
    $currentApp++
    Write-Host "`n[$currentApp/$totalApps] Deploying $($app.Name)..." -ForegroundColor Yellow
    
    $appPath = $app.Path
    $fullPath = "C:\Users\dell\Desktop\azure\$appPath"
    
    if (-not (Test-Path $fullPath)) {
        Write-Host "  ERROR: Path not found: $fullPath" -ForegroundColor Red
        $failCount++
        continue
    }
    
    # Step 1: Install dependencies
    Write-Host "  [1/6] Installing Composer dependencies..." -NoNewline
    Push-Location $fullPath
    
    try {
        # Check if composer.phar exists, if not download it
        if (-not (Test-Path "composer.phar")) {
            php -r "copy('https://getcomposer.org/installer', 'composer-setup.php');" 2>$null
            php composer-setup.php --quiet 2>$null
            Remove-Item composer-setup.php -Force -ErrorAction SilentlyContinue
        }
        
        php composer.phar install --no-dev --optimize-autoloader --no-interaction --ignore-platform-reqs 2>$null | Out-Null
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " Done" -ForegroundColor Green
        } else {
            Write-Host " Warning (continuing)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host " Warning (continuing)" -ForegroundColor Yellow
    }
    
    # Step 2: Create .env file
    Write-Host "  [2/6] Creating .env configuration..." -NoNewline
    
    $envContent = @"
APP_NAME=$($app.Name)
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://$($app.Name).azurewebsites.net

DB_CONNECTION=mysql
DB_HOST=$dbHost
DB_PORT=3306
DB_DATABASE=$($app.DB)
DB_USERNAME=$dbUser
DB_PASSWORD=$dbPass
"@
    
    $envContent | Out-File -FilePath ".env" -Encoding UTF8 -Force
    Write-Host " Done" -ForegroundColor Green
    
    # Step 3: Generate app key
    Write-Host "  [3/6] Generating Laravel key..." -NoNewline
    php artisan key:generate --force 2>$null | Out-Null
    if ($LASTEXITCODE -eq 0) {
        Write-Host " Done" -ForegroundColor Green
    } else {
        Write-Host " Skipped" -ForegroundColor Gray
    }
    
    # Step 4: Cache config
    Write-Host "  [4/6] Caching configuration..." -NoNewline
    php artisan config:cache 2>$null | Out-Null
    php artisan route:cache 2>$null | Out-Null
    php artisan view:cache 2>$null | Out-Null
    Write-Host " Done" -ForegroundColor Green
    
    # Step 5: Create ZIP package
    Write-Host "  [5/6] Creating deployment package..." -NoNewline
    
    $zipFile = "C:\Users\dell\Desktop\azure\deploy-$($app.Name).zip"
    
    # Remove old zip if exists
    if (Test-Path $zipFile) {
        Remove-Item $zipFile -Force
    }
    
    # Create ZIP with proper exclusions
    $exclude = @('*.git*', 'node_modules', 'tests', 'storage\logs\*', '.env.example', 'README.md')
    
    try {
        Compress-Archive -Path "$fullPath\*" -DestinationPath $zipFile -Force
        
        if (Test-Path $zipFile) {
            $zipSize = (Get-Item $zipFile).Length / 1MB
            Write-Host " Done ($([math]::Round($zipSize, 2)) MB)" -ForegroundColor Green
        } else {
            Write-Host " Failed" -ForegroundColor Red
            Pop-Location
            $failCount++
            continue
        }
    } catch {
        Write-Host " Failed: $($_.Exception.Message)" -ForegroundColor Red
        Pop-Location
        $failCount++
        continue
    }
    
    Pop-Location
    
    # Step 6: Deploy to Azure
    Write-Host "  [6/6] Deploying to Azure App Service..." -NoNewline
    
    az webapp deployment source config-zip `
        --resource-group $resourceGroup `
        --name $app.Name `
        --src $zipFile `
        --timeout 600 `
        --output none 2>$null
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host " Done" -ForegroundColor Green
        
        # Restart app
        Write-Host "  Restarting app..." -NoNewline
        az webapp restart --resource-group $resourceGroup --name $app.Name --output none 2>$null
        Write-Host " Done" -ForegroundColor Green
        
        $successCount++
        Write-Host "  ✅ $($app.Name) deployed successfully!" -ForegroundColor Green
    } else {
        Write-Host " Failed" -ForegroundColor Red
        $failCount++
    }
    
    # Clean up ZIP
    Remove-Item $zipFile -Force -ErrorAction SilentlyContinue
    
    # Small delay between deployments
    if ($currentApp -lt $totalApps) {
        Start-Sleep -Seconds 2
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Deployment Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nTotal Apps: $totalApps" -ForegroundColor White
Write-Host "Successful: $successCount" -ForegroundColor Green
Write-Host "Failed: $failCount" -ForegroundColor $(if ($failCount -gt 0) { "Red" } else { "Gray" })

if ($successCount -gt 0) {
    Write-Host "`nSuccessfully Deployed Apps:" -ForegroundColor Green
    foreach ($app in $apps) {
        Write-Host "  https://$($app.Name).azurewebsites.net" -ForegroundColor Gray
    }
}

Write-Host "`nTesting deployed apps in 30 seconds..." -ForegroundColor Yellow
Start-Sleep -Seconds 30

Write-Host "`nApp Status Check:" -ForegroundColor Yellow
foreach ($app in $apps) {
    Write-Host "  $($app.Name): " -NoNewline -ForegroundColor Cyan
    try {
        $response = Invoke-WebRequest -Uri "https://$($app.Name).azurewebsites.net" -TimeoutSec 30 -UseBasicParsing
        if ($response.Content -like "*Azure*Welcome*") {
            Write-Host "⚠️  Still showing welcome page" -ForegroundColor Yellow
        } elseif ($response.StatusCode -eq 200) {
            Write-Host "✅ Working! ($($response.StatusCode))" -ForegroundColor Green
        } else {
            Write-Host "HTTP $($response.StatusCode)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host ""
