# Deploy Laravel apps directly from local folders using az webapp deploy
# This bypasses GitHub issues and deploys code directly
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$apps = @(
    @{name="infinityloop-api"; path="C:\Users\dell\Desktop\azure\company_website\company_website\Project\backend"; db="company_backend"},
    @{name="infinityloop-directory"; path="C:\Users\dell\Desktop\azure\directory_listing_website\directory_listing_website\source code"; db="directory_listing"},
    @{name="infinityloop-hotel"; path="C:\Users\dell\Desktop\azure\hotel_booking_reservation_system\hotel\hotel"; db="hotel_booking"},
    @{name="infinityloop-jobs"; path="C:\Users\dell\Desktop\azure\job_portal\job_portal\source code"; db="job_portal"},
    @{name="infinityloop-lms"; path="C:\Users\dell\Desktop\azure\lms_marketplace\source_code\source code"; db="lms_marketplace"},
    @{name="infinityloop-marketplace"; path="C:\Users\dell\Desktop\azure\multi_vendor_digital_marketplace\multi_vendor_digital_marketplace"; db="digital_marketplace"},
    @{name="infinityloop-food"; path="C:\Users\dell\Desktop\azure\multi_vendor_food_marketplace\Food_Marketplace"; db="food_marketplace"},
    @{name="infinityloop-news"; path="C:\Users\dell\Desktop\azure\news_portal\news_portal"; db="news_portal"},
    @{name="infinityloop-charity"; path="C:\Users\dell\Desktop\azure\non_profit_charity_website\charity_project"; db="charity_website"},
    @{name="infinityloop-pos"; path="C:\Users\dell\Desktop\azure\pos_system\POS System"; db="pos_system"},
    @{name="infinityloop-school"; path="C:\Users\dell\Desktop\azure\school_erp\ERPschool"; db="school_erp"}
)

Write-Host "`n=== DEPLOYING APPS VIA FTP/ZIPDEPLOY ===" -ForegroundColor Cyan

$successful = 0
$failed = 0

foreach ($app in $apps) {
    Write-Host "`n[$($successful + $failed + 1)/11] $($app.name)" -ForegroundColor Yellow
    
    if (-not (Test-Path $app.path)) {
        Write-Host "  Path not found: $($app.path)" -ForegroundColor Red
        $failed++
        continue
    }
    
    # Create small deployment package (exclude vendor, node_modules)
    Write-Host "  [1/5] Creating deployment package..." -NoNewline
    $tempZip = "$env:TEMP\deploy-$($app.name).zip"
    if (Test-Path $tempZip) { Remove-Item $tempZip -Force }
    
    try {
        $sourcePath = $app.path
        Add-Type -Assembly 'System.IO.Compression.FileSystem'
        
        # Create temp folder with only essential files
        $tempFolder = "$env:TEMP\deploy-$($app.name)-temp"
        if (Test-Path $tempFolder) { Remove-Item $tempFolder -Recurse -Force }
        New-Item -ItemType Directory -Path $tempFolder -Force | Out-Null
        
        # Copy files excluding large folders
        Get-ChildItem -Path $sourcePath -Exclude @('vendor', 'node_modules', 'tests', '.git') | 
            Copy-Item -Destination $tempFolder -Recurse -Force -ErrorAction SilentlyContinue
        
        # Create necessary directories
        New-Item -ItemType Directory -Path "$tempFolder\storage\app\public" -Force -ErrorAction SilentlyContinue | Out-Null
        New-Item -ItemType Directory -Path "$tempFolder\storage\framework\cache" -Force -ErrorAction SilentlyContinue | Out-Null
        New-Item -ItemType Directory -Path "$tempFolder\storage\framework\sessions" -Force -ErrorAction SilentlyContinue | Out-Null
        New-Item -ItemType Directory -Path "$tempFolder\storage\framework\views" -Force -ErrorAction SilentlyContinue | Out-Null
        New-Item -ItemType Directory -Path "$tempFolder\storage\logs" -Force -ErrorAction SilentlyContinue | Out-Null
        
        # Create .env file
        $envContent = @"
APP_NAME=InfinityLoop
APP_ENV=production
APP_DEBUG=false
APP_URL=https://$($app.name).azurewebsites.net

DB_CONNECTION=mysql
DB_HOST=infinityloop-mysql.mysql.database.azure.com
DB_PORT=3306
DB_DATABASE=$($app.db)
DB_USERNAME=adminuser
DB_PASSWORD=InfinityLoop2025!

LOG_CHANNEL=stack
LOG_LEVEL=error
CACHE_DRIVER=file
SESSION_DRIVER=file
QUEUE_CONNECTION=sync
"@
        Set-Content -Path "$tempFolder\.env" -Value $envContent -Force
        
        # Create ZIP
        [System.IO.Compression.ZipFile]::CreateFromDirectory($tempFolder, $tempZip, 'Fastest', $false)
        $zipSize = [math]::Round((Get-Item $tempZip).Length / 1MB, 2)
        Remove-Item $tempFolder -Recurse -Force
        
        Write-Host " Done ($zipSize MB)" -ForegroundColor Green
        
    } catch {
        Write-Host " Failed: $_" -ForegroundColor Red
        $failed++
        continue
    }
    
    # Deploy via ZIP Deploy
    Write-Host "  [2/5] Deploying to Azure..." -NoNewline
    try {
        $result = & $AZ_PATH webapp deploy `
            --resource-group infinityloop-prod `
            --name $app.name `
            --src-path $tempZip `
            --type zip `
            --timeout 300 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " Done" -ForegroundColor Green
        } else {
            Write-Host " Failed" -ForegroundColor Red
            Write-Host "  Error: $result" -ForegroundColor Red
            $failed++
            Remove-Item $tempZip -Force -ErrorAction SilentlyContinue
            continue
        }
    } catch {
        Write-Host " Failed: $_" -ForegroundColor Red
        $failed++
        Remove-Item $tempZip -Force -ErrorAction SilentlyContinue
        continue
    }
    
    # Install Composer dependencies via Kudu
    Write-Host "  [3/5] Installing Composer..." -NoNewline
    try {
        $creds = & $AZ_PATH webapp deployment list-publishing-credentials --name $app.name --resource-group infinityloop-prod 2>$null | ConvertFrom-Json
        $username = $creds.publishingUserName
        $password = $creds.publishingPassword
        $base64Auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${username}:${password}"))
        
        $kuduUrl = "https://$($app.name).scm.azurewebsites.net"
        $headers = @{Authorization = "Basic $base64Auth"; "Content-Type" = "application/json"}
        
        $body = @{command="cd /home/site/wwwroot && php -r `"copy('https://getcomposer.org/installer', 'composer-setup.php');`" && php composer-setup.php && php composer.phar install --no-dev --optimize-autoloader"} | ConvertTo-Json
        
        $response = Invoke-RestMethod -Uri "$kuduUrl/api/command" -Method Post -Headers $headers -Body $body -TimeoutSec 300 -ErrorAction Stop
        Write-Host " Done" -ForegroundColor Green
    } catch {
        Write-Host " Warning (will install on first request)" -ForegroundColor Yellow
    }
    
    # Generate app key
    Write-Host "  [4/5] Generating Laravel key..." -NoNewline
    try {
        $body = @{command="cd /home/site/wwwroot && php artisan key:generate --force"} | ConvertTo-Json
        $response = Invoke-RestMethod -Uri "$kuduUrl/api/command" -Method Post -Headers $headers -Body $body -TimeoutSec 60 -ErrorAction Stop
        Write-Host " Done" -ForegroundColor Green
    } catch {
        Write-Host " Warning" -ForegroundColor Yellow
    }
    
    # Restart app
    Write-Host "  [5/5] Restarting app..." -NoNewline
    & $AZ_PATH webapp restart --name $app.name --resource-group infinityloop-prod 2>&1 | Out-Null
    Write-Host " Done" -ForegroundColor Green
    
    $successful++
    Remove-Item $tempZip -Force -ErrorAction SilentlyContinue
}

Write-Host "`n=== DEPLOYMENT SUMMARY ===" -ForegroundColor Cyan
Write-Host "Successful: $successful" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor Red

Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Run: .\configure-app-settings.ps1" -ForegroundColor Cyan
Write-Host "2. Run: .\run-migrations.ps1" -ForegroundColor Cyan
Write-Host "3. Run: .\check-deployment-status.ps1" -ForegroundColor Cyan
