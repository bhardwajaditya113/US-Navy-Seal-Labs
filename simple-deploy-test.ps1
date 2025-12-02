# Simple deployment using az webapp up
# This is the simplest method for deploying Laravel apps to Azure

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
$env:Path += ";C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Simple Laravel Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Deploy first app as test
$appName = "infinityloop-api"
$appPath = "company_website\company_website\Project\backend"
$resourceGroup = "infinityloop-prod"

Write-Host "`nDeploying $appName..." -ForegroundColor Yellow

Push-Location "C:\Users\dell\Desktop\azure\$appPath"

Write-Host "Current directory: $(Get-Location)" -ForegroundColor Gray

# Create a simple index.php to test
Write-Host "`nCreating test file..." -NoNewline
"<?php phpinfo(); ?>" | Out-File -FilePath "test.php" -Encoding UTF8
Write-Host " Done" -ForegroundColor Green

# Use az webapp up (simplest method)
Write-Host "`nDeploying using az webapp up..." -ForegroundColor Yellow
Write-Host "This may take 2-3 minutes..." -ForegroundColor Gray

az webapp up `
    --resource-group $resourceGroup `
    --name $appName `
    --runtime "PHP:8.2" `
    --os-type Linux `
    --sku B1 `
    --location eastus

if ($LASTEXITCODE -eq 0) {
    Write-Host "`n✅ Deployment completed!" -ForegroundColor Green
    
    Write-Host "`nRestarting app..." -NoNewline
    az webapp restart --resource-group $resourceGroup --name $appName --output none
    Write-Host " Done" -ForegroundColor Green
    
    Write-Host "`nWaiting 30 seconds for app to start..." -ForegroundColor Gray
    Start-Sleep -Seconds 30
    
    Write-Host "`nTesting app..." -ForegroundColor Yellow
    try {
        $response = Invoke-WebRequest -Uri "https://$appName.azurewebsites.net/test.php" -TimeoutSec 30 -UseBasicParsing
        if ($response.Content -like "*PHP Version*") {
            Write-Host "✅ PHP is working!" -ForegroundColor Green
            Write-Host "`nNow testing Laravel..." -NoNewline
            
            $laravelTest = Invoke-WebRequest -Uri "https://$appName.azurewebsites.net" -TimeoutSec 30 -UseBasicParsing
            if ($laravelTest.Content -like "*Laravel*" -or $laravelTest.Content.Length -gt 5000) {
                Write-Host " ✅ Laravel is working!" -ForegroundColor Green
            } else {
                Write-Host " ⚠️  Need to configure" -ForegroundColor Yellow
            }
        }
    } catch {
        Write-Host "❌ Error: $($_.Exception.Message)" -ForegroundColor Red
    }
} else {
    Write-Host "`n❌ Deployment failed" -ForegroundColor Red
}

Pop-Location

Write-Host ""
