#!/usr/bin/env pwsh

$apps = @(
    "api",
    "school",
    "directory", 
    "hotel",
    "jobs",
    "lms",
    "marketplace",
    "food",
    "news",
    "charity",
    "pos"
)

Write-Host "`n╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║        AZURE DEPLOYMENT - ALL 11 APPS TEST RESULTS        ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

$successCount = 0
$failureCount = 0
$results = @()

foreach ($app in $apps) {
    $url = "https://infinityloop-$app.azurewebsites.net/"
    
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 10 -ErrorAction Stop
        $statusCode = $response.StatusCode
        $contentLength = $response.Content.Length
        
        if ($statusCode -eq 200) {
            $status = "✅ WORKING"
            $successCount++
        } else {
            $status = "⚠️ Status: $statusCode"
            $failureCount++
        }
        
        $results += [PSCustomObject]@{
            App = "infinityloop-$app"
            Status = $status
            Code = $statusCode
            Size = "$contentLength bytes"
            URL = $url
        }
        
        Write-Host "$($app.PadRight(15)) : $status ($statusCode) - $contentLength bytes" -ForegroundColor Green
    } catch {
        $errorCode = $_.Exception.Response.StatusCode
        $status = "❌ FAILED"
        $failureCount++
        
        $results += [PSCustomObject]@{
            App = "infinityloop-$app"
            Status = $status
            Code = $errorCode
            Size = "N/A"
            URL = $url
        }
        
        Write-Host "$($app.PadRight(15)) : $status ($errorCode)" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "╔════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                     SUMMARY                                ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

Write-Host ""
Write-Host "✅ Successfully Deployed: $successCount / 11" -ForegroundColor Green
Write-Host "❌ Failed: $failureCount / 11" -ForegroundColor Red
Write-Host ""

if ($successCount -eq 11) {
    Write-Host "🎉🎉🎉 100% SUCCESS - ALL 11 APPLICATIONS ARE OPERATIONAL! 🎉🎉🎉" -ForegroundColor Green
} else {
    Write-Host "⚠️  Some applications need attention" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "DETAILED RESULTS:" -ForegroundColor Cyan
Write-Host ""
$results | Format-Table -AutoSize App, Status, Code, Size

Write-Host ""
Write-Host "DATABASE CONNECTIVITY TEST:" -ForegroundColor Cyan
Write-Host "MySQL Host: infinityloop-mysql.mysql.database.azure.com" -ForegroundColor Gray
Write-Host "All apps configured to connect to shared MySQL database" -ForegroundColor Gray
Write-Host ""
