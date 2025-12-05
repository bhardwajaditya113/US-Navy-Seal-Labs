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
$jobs = @()

Write-Host "`n🚀 Parallel Deployment - All 10 Apps" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Start all deployments in parallel
foreach ($app in $apps) {
    $jobs += Start-Job -ScriptBlock {
        param($appName, $appPath, $azPath)
        
        $zipPath = "$env:TEMP\$appName-deploy.zip"
        
        # Create package
        if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
        Compress-Archive -Path "$appPath\*" -DestinationPath $zipPath -Force
        $sizeMB = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
        
        # Deploy
        & $azPath webapp deploy --resource-group infinityloop-prod --name $appName --src-path $zipPath --type zip --async false 2>&1
        
        return @{name=$appName; size=$sizeMB; success=$?}
    } -ArgumentList $app.name, (Join-Path "C:\Users\dell\Desktop\azure" $app.path), $azPath
    
    Write-Host "Started: $($app.name)" -ForegroundColor Yellow
}

Write-Host "`n⏳ All deployments running in parallel..." -ForegroundColor Cyan
Write-Host "Waiting for completion (this will take ~5-10 minutes)...`n" -ForegroundColor White

# Wait for all jobs and show progress
$completed = 0
while ($jobs | Where-Object { $_.State -eq 'Running' }) {
    $running = ($jobs | Where-Object { $_.State -eq 'Running' }).Count
    $done = $jobs.Count - $running
    if ($done -ne $completed) {
        $completed = $done
        Write-Host "Progress: $completed / $($jobs.Count) completed" -ForegroundColor Yellow
    }
    Start-Sleep -Seconds 5
}

# Get results
Write-Host "`n📊 Deployment Results:" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
foreach ($job in $jobs) {
    $result = Receive-Job -Job $job
    if ($result.success) {
        Write-Host "✓ $($result.name) - $($result.size) MB" -ForegroundColor Green
    } else {
        Write-Host "✗ $($result.name) - Failed" -ForegroundColor Red
    }
    Remove-Job -Job $job
}

Write-Host "`n🎉 Deployment Complete!" -ForegroundColor Green
