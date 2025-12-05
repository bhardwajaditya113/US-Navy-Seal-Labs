$apps = @(
    @{name="infinityloop-api"; path="company_website/Project/backend"},
    @{name="infinityloop-directory"; path="directory_listing_website/source code"},
    @{name="infinityloop-hotel"; path="hotel_booking_reservation_system/hotel"},
    @{name="infinityloop-jobs"; path="job_portal/source code"},
    @{name="infinityloop-lms"; path="lms_marketplace/source code"},
    @{name="infinityloop-marketplace"; path="multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"},
    @{name="infinityloop-food"; path="multi_vendor_food_marketplace/food"},
    @{name="infinityloop-news"; path="news_portal/main_files"},
    @{name="infinityloop-charity"; path="non_profit_charity_website/charity_project"},
    @{name="infinityloop-pos"; path="pos_system/pos"}
)

$azPath = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

foreach ($app in $apps) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "Deploying: $($app.name)" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Cyan
    
    $appPath = Join-Path $PSScriptRoot $app.path
    $zipPath = "$env:TEMP\$($app.name)-deploy.zip"
    
    Write-Host "1. Creating package..." -NoNewline
    if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
    Compress-Archive -Path "$appPath\*" -DestinationPath $zipPath -Force
    $sizeMB = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
    Write-Host " $sizeMB MB" -ForegroundColor Green
    
    Write-Host "2. Deploying to Azure..." -ForegroundColor White
    & $azPath webapp deployment source config-zip --resource-group infinityloop-prod --name $app.name --src $zipPath
    
    Write-Host "✓ $($app.name) deployed" -ForegroundColor Green
    Start-Sleep -Seconds 5
}
