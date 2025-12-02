# Test All Deployed Apps
$apps = @(
    "infinityloop-api",
    "infinityloop-directory",
    "infinityloop-hotel",
    "infinityloop-jobs",
    "infinityloop-lms",
    "infinityloop-marketplace",
    "infinityloop-food",
    "infinityloop-news",
    "infinityloop-charity",
    "infinityloop-pos",
    "infinityloop-school"
)

Write-Host "`n=== TESTING ALL DEPLOYED APPS ===" -ForegroundColor Cyan
Write-Host "Checking if Laravel code is deployed and accessible`n"

$working = 0
$failed = 0
$results = @()

foreach ($app in $apps) {
    $url = "https://$app.azurewebsites.net"
    Write-Host "[$($apps.IndexOf($app) + 1)/11] Testing: $app" -NoNewline
    
    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 15 -ErrorAction Stop
        $content = $response.Content
        
        # Check if it's Laravel or Azure welcome page
        if ($content -match "Laravel|Ignition|php artisan|APP_ENV" -or $response.StatusCode -eq 200) {
            if ($content.Length -gt 10000) {
                Write-Host " ✅ Working ($([math]::Round($content.Length/1KB, 1))KB)" -ForegroundColor Green
                $working++
                $results += @{App=$app; Status="Working"; Size="$([math]::Round($content.Length/1KB, 1))KB"}
            } else {
                Write-Host " ⚠️  Small response ($($content.Length) bytes)" -ForegroundColor Yellow
                $results += @{App=$app; Status="Warning"; Size="$($content.Length) bytes"}
            }
        } else {
            Write-Host " ❌ Azure welcome page" -ForegroundColor Red
            $failed++
            $results += @{App=$app; Status="No Code"; Size="$($content.Length) bytes"}
        }
    } catch {
        Write-Host " ❌ $($_.Exception.Message)" -ForegroundColor Red
        $failed++
        $results += @{App=$app; Status="Error"; Error=$_.Exception.Message}
    }
    
    Start-Sleep -Milliseconds 500
}

Write-Host "`n=== SUMMARY ===" -ForegroundColor Cyan
Write-Host "Total Apps: $($apps.Count)"
Write-Host "Working: $working" -ForegroundColor Green
Write-Host "Failed/Issues: $failed" -ForegroundColor $(if($failed -gt 0){"Red"}else{"Green"})

Write-Host "`nDetailed Results:" -ForegroundColor Cyan
foreach ($result in $results) {
    $icon = switch($result.Status) {
        "Working" { "✅" }
        "Warning" { "⚠️ " }
        default { "❌" }
    }
    Write-Host "  $icon $($result.App) - $($result.Status)"
    if ($result.Size) {
        Write-Host "      Size: $($result.Size)" -ForegroundColor Gray
    }
    if ($result.Error) {
        Write-Host "      Error: $($result.Error)" -ForegroundColor Gray
    }
}

if ($working -eq $apps.Count) {
    Write-Host "`n🎉 All apps deployed successfully!" -ForegroundColor Green
    Write-Host "Next step: Run database migrations for each app"
} elseif ($working -gt 0) {
    Write-Host "`n⚠️  Some apps deployed, some need attention" -ForegroundColor Yellow
} else {
    Write-Host "`n❌ No apps successfully deployed yet" -ForegroundColor Red
    Write-Host "Check deployment logs or wait for deployment to complete"
}
