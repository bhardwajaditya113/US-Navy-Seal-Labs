# Direct deployment via Kudu REST API
# This is the most reliable method

$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
$env:Path += ";C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Direct Kudu API Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$appName = "infinityloop-api"
$appPath = "C:\Users\dell\Desktop\azure\company_website\company_website\Project\backend"
$resourceGroup = "infinityloop-prod"

Write-Host "`n[1/5] Getting deployment credentials..." -NoNewline

# Get publishing credentials
$creds = az webapp deployment list-publishing-credentials `
    --resource-group $resourceGroup `
    --name $appName `
    --query "{username:publishingUserName, password:publishingPassword}" `
    -o json | ConvertFrom-Json

$username = $creds.username
$password = $creds.password
$kuduUrl = "https://$appName.scm.azurewebsites.net"

Write-Host " Done" -ForegroundColor Green
Write-Host "  Kudu URL: $kuduUrl" -ForegroundColor Gray

# Create Basic Auth header
$base64Auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${username}:${password}"))
$headers = @{
    Authorization = "Basic $base64Auth"
}

Write-Host "`n[2/5] Testing Kudu connection..." -NoNewline
try {
    $response = Invoke-WebRequest -Uri "$kuduUrl/api/settings" -Headers $headers -Method GET -UseBasicParsing
    Write-Host " Connected" -ForegroundColor Green
} catch {
    Write-Host " Failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`n[3/5] Creating deployment ZIP..." -NoNewline

$zipFile = "C:\Users\dell\Desktop\azure\kudu-deploy.zip"

# Remove old zip
if (Test-Path $zipFile) {
    Remove-Item $zipFile -Force
}

# Create ZIP
Compress-Archive -Path "$appPath\*" -DestinationPath $zipFile -CompressionLevel Fastest

if (Test-Path $zipFile) {
    $zipSize = (Get-Item $zipFile).Length / 1MB
    Write-Host " Done ($([math]::Round($zipSize, 2)) MB)" -ForegroundColor Green
} else {
    Write-Host " Failed" -ForegroundColor Red
    exit 1
}

Write-Host "`n[4/5] Uploading and extracting via Kudu..." -ForegroundColor Yellow
Write-Host "  This may take 2-3 minutes..." -ForegroundColor Gray

try {
    # Read ZIP file
    $zipBytes = [System.IO.File]::ReadAllBytes($zipFile)
    
    # Upload via ZipDeploy API
    $deployUrl = "$kuduUrl/api/zipdeploy"
    
    $response = Invoke-WebRequest `
        -Uri $deployUrl `
        -Method POST `
        -Headers $headers `
        -Body $zipBytes `
        -ContentType "application/zip" `
        -TimeoutSec 600 `
        -UseBasicParsing
    
    if ($response.StatusCode -eq 200 -or $response.StatusCode -eq 202) {
        Write-Host "  ✅ Upload successful!" -ForegroundColor Green
    } else {
        Write-Host "  ⚠️  Status: $($response.StatusCode)" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ❌ Upload failed: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $reader.BaseStream.Position = 0
        $responseBody = $reader.ReadToEnd()
        Write-Host "  Error details: $responseBody" -ForegroundColor Red
    }
    exit 1
}

Write-Host "`n[5/5] Restarting app..." -NoNewline
az webapp restart --resource-group $resourceGroup --name $appName --output none
Write-Host " Done" -ForegroundColor Green

# Clean up
Remove-Item $zipFile -Force -ErrorAction SilentlyContinue

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Deployment Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nWaiting 30 seconds for app to start..." -ForegroundColor Gray
Start-Sleep -Seconds 30

Write-Host "`nTesting app..." -ForegroundColor Yellow
try {
    $testResponse = Invoke-WebRequest -Uri "https://$appName.azurewebsites.net" -TimeoutSec 45 -UseBasicParsing
    
    Write-Host "  Status: $($testResponse.StatusCode)" -ForegroundColor Green
    Write-Host "  Size: $($testResponse.Content.Length) bytes"
    
    if ($testResponse.Content -like "*Laravel*" -or $testResponse.Content -like "*login*" -or $testResponse.Content.Length -gt 10000) {
        Write-Host "`n✅ SUCCESS! Laravel app is working!" -ForegroundColor Green
        Write-Host "  URL: https://$appName.azurewebsites.net" -ForegroundColor White
    } elseif ($testResponse.Content -like "*Azure*Welcome*") {
        Write-Host "`n⚠️  Still showing Azure welcome page" -ForegroundColor Yellow
        Write-Host "  Checking deployment status..." -ForegroundColor Gray
        
        $deployStatus = Invoke-WebRequest -Uri "$kuduUrl/api/deployments/latest" -Headers $headers -UseBasicParsing | ConvertFrom-Json
        Write-Host "  Last deployment: $($deployStatus.status)" -ForegroundColor Gray
    } else {
        Write-Host "`n⚠️  App is responding but content unclear" -ForegroundColor Yellow
        Write-Host "  First 200 chars: $($testResponse.Content.Substring(0, [Math]::Min(200, $testResponse.Content.Length)))"
    }
} catch {
    Write-Host "`n❌ Error testing app: $($_.Exception.Message)" -ForegroundColor Red
}

Write-Host ""
