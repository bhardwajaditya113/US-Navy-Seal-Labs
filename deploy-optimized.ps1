# Optimized Laravel App Deployment Script
# This script deploys Laravel apps efficiently using Azure's native deployment

$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

# Define all apps with their configurations
$apps = @(
    @{Name="infinityloop-api"; Path="company_website/company_website/Project"; DB="company_backend"},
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

Write-Host "`n=== OPTIMIZED LARAVEL DEPLOYMENT ===" -ForegroundColor Cyan
Write-Host "This will deploy all 11 Laravel apps using Azure CLI native deployment`n"

$successful = 0
$failed = 0
$deploymentResults = @()

foreach ($app in $apps) {
    Write-Host "`n[$($apps.IndexOf($app) + 1)/11] Deploying: $($app.Name)" -ForegroundColor Yellow
    Write-Host "Path: $($app.Path)" -ForegroundColor Gray
    
    $appPath = "C:\Users\dell\Desktop\azure\$($app.Path)"
    
    if (-not (Test-Path $appPath)) {
        Write-Host "  ❌ Path not found: $appPath" -ForegroundColor Red
        $failed++
        $deploymentResults += @{App=$app.Name; Status="Failed"; Reason="Path not found"}
        continue
    }
    
    try {
        # Step 1: Create temporary deployment directory
        $tempDir = "$env:TEMP\azure-deploy-$($app.Name)"
        if (Test-Path $tempDir) { Remove-Item $tempDir -Recurse -Force }
        New-Item -ItemType Directory -Path $tempDir -Force | Out-Null
        
        Write-Host "  [1/6] Copying files..." -NoNewline
        # Copy only essential Laravel files (exclude heavy directories)
        $excludeDirs = @('node_modules', 'tests', '.git', '.github', 'storage/logs/*', 'storage/framework/sessions/*', 'storage/framework/views/*')
        Copy-Item -Path "$appPath\*" -Destination $tempDir -Recurse -Force -Exclude $excludeDirs
        Write-Host " Done" -ForegroundColor Green
        
        # Step 2: Install dependencies
        Write-Host "  [2/6] Installing Composer..." -NoNewline
        Push-Location $tempDir
        if (Test-Path "composer.json") {
            $composerOutput = composer install --no-dev --optimize-autoloader --no-interaction 2>&1
            if ($LASTEXITCODE -ne 0) {
                Write-Host " Warning (continuing)" -ForegroundColor Yellow
            } else {
                Write-Host " Done" -ForegroundColor Green
            }
        } else {
            Write-Host " Skipped (no composer.json)" -ForegroundColor Yellow
        }
        Pop-Location
        
        # Step 3: Create .env file with database placeholder
        Write-Host "  [3/6] Creating .env..." -NoNewline
        $envContent = @"
APP_NAME=InfinityLoop
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://$($app.Name).azurewebsites.net

LOG_CHANNEL=stack
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=infinityloop-mysql.mysql.database.azure.com
DB_PORT=3306
DB_DATABASE=$($app.DB)
DB_USERNAME=adminuser
DB_PASSWORD=InfinityLoop2025!

BROADCAST_DRIVER=log
CACHE_DRIVER=file
FILESYSTEM_DRIVER=local
QUEUE_CONNECTION=sync
SESSION_DRIVER=file
SESSION_LIFETIME=120
"@
        Set-Content -Path "$tempDir\.env" -Value $envContent -Force
        Write-Host " Done" -ForegroundColor Green
        
        # Step 4: Generate app key
        Write-Host "  [4/6] Generating key..." -NoNewline
        Push-Location $tempDir
        if (Test-Path "artisan") {
            php artisan key:generate --force 2>&1 | Out-Null
            if ($LASTEXITCODE -eq 0) {
                Write-Host " Done" -ForegroundColor Green
            } else {
                Write-Host " Skipped" -ForegroundColor Yellow
            }
        } else {
            Write-Host " Skipped (no artisan)" -ForegroundColor Yellow
        }
        Pop-Location
        
        # Step 5: Create ZIP package
        Write-Host "  [5/6] Creating ZIP..." -NoNewline
        $zipPath = "$env:TEMP\deploy-$($app.Name).zip"
        if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
        
        # Use faster compression
        Add-Type -Assembly 'System.IO.Compression.FileSystem'
        [System.IO.Compression.ZipFile]::CreateFromDirectory($tempDir, $zipPath, 'Fastest', $false)
        
        $zipSize = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
        Write-Host " Done ($zipSize MB)" -ForegroundColor Green
        
        # Step 6: Deploy via Azure CLI
        Write-Host "  [6/6] Deploying to Azure..." -NoNewline
        $deployOutput = & $AZ_PATH webapp deploy `
            --resource-group infinityloop-prod `
            --name $app.Name `
            --src-path $zipPath `
            --type zip `
            --async true 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " Done" -ForegroundColor Green
            
            # Restart app
            & $AZ_PATH webapp restart --name $app.Name --resource-group infinityloop-prod 2>&1 | Out-Null
            
            $successful++
            $deploymentResults += @{App=$app.Name; Status="Success"; Size="$zipSize MB"}
            Write-Host "  ✅ $($app.Name) deployed successfully!" -ForegroundColor Green
        } else {
            Write-Host " Failed" -ForegroundColor Red
            $failed++
            $deploymentResults += @{App=$app.Name; Status="Failed"; Reason="Deployment error"}
            Write-Host "  ❌ Deployment failed" -ForegroundColor Red
        }
        
        # Cleanup
        Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
        Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
        
    } catch {
        Write-Host " Error" -ForegroundColor Red
        Write-Host "  ❌ Exception: $($_.Exception.Message)" -ForegroundColor Red
        $failed++
        $deploymentResults += @{App=$app.Name; Status="Failed"; Reason=$_.Exception.Message}
    }
}

# Summary
Write-Host "`n=== DEPLOYMENT SUMMARY ===" -ForegroundColor Cyan
Write-Host "Total Apps: $($apps.Count)"
Write-Host "Successful: $successful" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor $(if($failed -gt 0){"Red"}else{"Green"})

Write-Host "`nDeployment Details:" -ForegroundColor Cyan
foreach ($result in $deploymentResults) {
    $status = if($result.Status -eq "Success"){"✅"}else{"❌"}
    Write-Host "  $status $($result.App) - $($result.Status)"
    if ($result.Reason) {
        Write-Host "      Reason: $($result.Reason)" -ForegroundColor Gray
    }
    if ($result.Size) {
        Write-Host "      Size: $($result.Size)" -ForegroundColor Gray
    }
}

Write-Host "`nNext Steps:" -ForegroundColor Cyan
if ($successful -gt 0) {
    Write-Host "1. Wait for MySQL server to complete creation"
    Write-Host "2. Create databases for each app"
    Write-Host "3. Run migrations: php artisan migrate --force"
    Write-Host "4. Test apps at: https://{appname}.azurewebsites.net"
}
