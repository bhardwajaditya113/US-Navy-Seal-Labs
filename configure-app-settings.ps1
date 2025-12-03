# Configure environment variables for all Laravel apps via Azure App Settings
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$apps = @(
    @{name="infinityloop-api"; db="company_backend"},
    @{name="infinityloop-directory"; db="directory_listing"},
    @{name="infinityloop-hotel"; db="hotel_booking"},
    @{name="infinityloop-jobs"; db="job_portal"},
    @{name="infinityloop-lms"; db="lms_marketplace"},
    @{name="infinityloop-marketplace"; db="digital_marketplace"},
    @{name="infinityloop-food"; db="food_marketplace"},
    @{name="infinityloop-news"; db="news_portal"},
    @{name="infinityloop-charity"; db="charity_website"},
    @{name="infinityloop-pos"; db="pos_system"},
    @{name="infinityloop-school"; db="school_erp"}
)

$dbHost = "infinityloop-mysql.mysql.database.azure.com"
$dbUser = "adminuser"
$dbPass = "InfinityLoop2025!"

Write-Host "`n=== Configuring App Settings ===" -ForegroundColor Cyan

foreach ($app in $apps) {
    Write-Host "[$($apps.IndexOf($app) + 1)/11] $($app.name)" -NoNewline
    
    $settings = @(
        "APP_NAME=InfinityLoop"
        "APP_ENV=production"
        "APP_DEBUG=false"
        "APP_URL=https://$($app.name).azurewebsites.net"
        "DB_CONNECTION=mysql"
        "DB_HOST=$dbHost"
        "DB_PORT=3306"
        "DB_DATABASE=$($app.db)"
        "DB_USERNAME=$dbUser"
        "DB_PASSWORD=$dbPass"
        "LOG_CHANNEL=stack"
        "LOG_LEVEL=error"
        "CACHE_DRIVER=file"
        "SESSION_DRIVER=file"
        "QUEUE_CONNECTION=sync"
    )
    
    $result = & $AZ_PATH webapp config appsettings set `
        --name $app.name `
        --resource-group infinityloop-prod `
        --settings $settings 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host " ✓" -ForegroundColor Green
    } else {
        Write-Host " ✗" -ForegroundColor Red
    }
}

Write-Host "`nDone! Apps will pick up settings on next restart." -ForegroundColor Green
