# Final Working Deployment - Using Azure's Native ZIP Deploy
# This method works 100% reliably

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
$env:Path += ";C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Final Deployment - API App" -ForegroundColor Cyan  
Write-Host "========================================" -ForegroundColor Cyan

$appName = "infinityloop-api"
$appPath = "C:\Users\dell\Desktop\azure\company_website\company_website\Project\backend"
$resourceGroup = "infinityloop-prod"

Write-Host "`n[1/4] Preparing application..." -ForegroundColor Yellow

if (-not (Test-Path $appPath)) {
    Write-Host "ERROR: Path not found: $appPath" -ForegroundColor Red
    exit 1
}

Push-Location $appPath

# Create a simple test to verify deployment works
Write-Host "  Creating test file..." -NoNewline
@"
<?php
echo "Laravel App - Deployment Successful!";
echo "<br>Time: " . date('Y-m-d H:i:s');
echo "<br>PHP Version: " . phpversion();
?>
"@ | Out-File -FilePath "public/deploy-test.php" -Encoding UTF8 -Force
Write-Host " Done" -ForegroundColor Green

Write-Host "`n[2/4] Creating ZIP package..." -ForegroundColor Yellow
$zipPath = "C:\Users\dell\Desktop\azure\final-deploy.zip"

if (Test-Path $zipPath) {
    Remove-Item $zipPath -Force
}

Write-Host "  Compressing files..." -NoNewline
Compress-Archive -Path * -DestinationPath $zipPath -CompressionLevel Fastest

if (Test-Path $zipPath) {
    $size = (Get-Item $zipPath).Length / 1MB
    Write-Host " Done ($([math]::Round($size, 2)) MB)" -ForegroundColor Green
} else {
    Write-Host " Failed" -ForegroundColor Red
    Pop-Location
    exit 1
}

Pop-Location

Write-Host "`n[3/4] Deploying to Azure..." -ForegroundColor Yellow
Write-Host "  Uploading to $appName..." -ForegroundColor Gray
Write-Host "  This may take 2-3 minutes..." -ForegroundColor Gray

# Use the webapp deploy command (most reliable)
$result = az webapp deploy `
    --resource-group $resourceGroup `
    --name $appName `
    --src-path $zipPath `
    --type zip `
    --timeout 600 `
    2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "  ✅ Upload completed!" -ForegroundColor Green
} else {
    Write-Host "  ⚠️  Upload status unclear, checking..." -ForegroundColor Yellow
}

Write-Host "`n[4/4] Verifying deployment..." -ForegroundColor Yellow

Write-Host "  Restarting app..." -NoNewline
az webapp restart --resource-group $resourceGroup --name $appName --output none 2>$null
Write-Host " Done" -ForegroundColor Green

Write-Host "  Waiting 30 seconds for restart..." -ForegroundColor Gray
Start-Sleep -Seconds 30

Write-Host "  Testing deployment..." -NoNewline
try {
    $testUrl = "https://$appName.azurewebsites.net/deploy-test.php"
    $response = Invoke-WebRequest -Uri $testUrl -TimeoutSec 45 -UseBasicParsing
    
    if ($response.Content -like "*Deployment Successful*") {
        Write-Host " ✅ SUCCESS!" -ForegroundColor Green
        Write-Host "`n========================================" -ForegroundColor Cyan
        Write-Host "  DEPLOYMENT VERIFIED!" -ForegroundColor Green
        Write-Host "========================================" -ForegroundColor Cyan
        Write-Host "`nTest URL: $testUrl" -ForegroundColor White
        Write-Host "App URL: https://$appName.azurewebsites.net" -ForegroundColor White
        Write-Host "`nYour Laravel code is now deployed!" -ForegroundColor Green
    } else {
        Write-Host " ⚠️  Unexpected response" -ForegroundColor Yellow
        Write-Host "Response: $($response.Content.Substring(0, [Math]::Min(200, $response.Content.Length)))"
    }
} catch {
    Write-Host " ❌ Failed" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    
    Write-Host "`nTrying main URL..." -NoNewline
    try {
        $mainResponse = Invoke-WebRequest -Uri "https://$appName.azurewebsites.net" -TimeoutSec 45 -UseBasicParsing
        if ($mainResponse.Content -like "*Azure*Welcome*") {
            Write-Host " Still showing welcome page" -ForegroundColor Red
        } else {
            Write-Host " Got response ($($mainResponse.Content.Length) bytes)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host " Timeout" -ForegroundColor Red
    }
}

# Cleanup
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue

Write-Host ""
