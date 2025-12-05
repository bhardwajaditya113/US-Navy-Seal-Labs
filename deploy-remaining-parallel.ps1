$apps = @(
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

Write-Host "`n🚀 Deploying 8 Apps in Parallel" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$jobs = @()
foreach ($app in $apps) {
    Write-Host "Starting deployment: $($app.name)" -ForegroundColor Yellow
    
    $job = Start-Job -ScriptBlock {
        param($appName, $appPath, $azPath, $baseDir)
        
        $sourcePath = Join-Path $baseDir $appPath
        $zipPath = "$env:TEMP\$appName-deploy.zip"
        
        if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
        Compress-Archive -Path "$sourcePath\*" -DestinationPath $zipPath -Force
        
        $result = & $azPath webapp deploy --resource-group infinityloop-prod --name $appName --src-path $zipPath --type zip --async false 2>&1
        
        return @{
            AppName = $appName
            Success = $LASTEXITCODE -eq 0
            Output = $result
        }
    } -ArgumentList $app.name, $app.path, $azPath, $PSScriptRoot
    
    $jobs += @{Job = $job; Name = $app.name}
}

Write-Host "`n⏳ Waiting for all deployments to complete..." -ForegroundColor Yellow
Write-Host "This will take 5-10 minutes`n" -ForegroundColor White

$completed = 0
while ($completed -lt $jobs.Count) {
    Start-Sleep -Seconds 10
    $completed = ($jobs | Where-Object { $_.Job.State -ne 'Running' }).Count
    Write-Host "Progress: $completed / $($jobs.Count) apps deployed" -ForegroundColor Cyan
}

Write-Host "`n✅ All deployments complete!`n" -ForegroundColor Green
Write-Host "Results:" -ForegroundColor Yellow
foreach ($jobInfo in $jobs) {
    $result = Receive-Job -Job $jobInfo.Job
    Remove-Job -Job $jobInfo.Job
    
    $status = if ($result.Success) { "✓" } else { "❌" }
    $color = if ($result.Success) { "Green" } else { "Red" }
    Write-Host "  $status $($jobInfo.Name)" -ForegroundColor $color
}

Write-Host "`n🌐 Testing all apps..." -ForegroundColor Cyan
foreach ($app in $apps) {
    Start-Process "https://$($app.name).azurewebsites.net"
}
