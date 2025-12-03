# Deploy using credentials from publish profile XML
$appName = "infinityloop-api"
$profilePath = "C:\Users\dell\Desktop\azure\publish-profiles\API.xml"
$zipPath = "$env:TEMP\deploy-quick.zip"

if (-not (Test-Path $zipPath)) {
    Write-Host "Error: ZIP file not found" -ForegroundColor Red
    exit 1
}

Write-Host "Reading publish profile..." -ForegroundColor Cyan
[xml]$profile = Get-Content $profilePath
$zipProfile = $profile.publishData.publishProfile | Where-Object { $_.publishMethod -eq 'ZipDeploy' }

$user = $zipProfile.userName
$pass = $zipProfile.userPWD

Write-Host "Deploying to $appName..." -ForegroundColor Cyan

$cred = "$user`:$pass"
$bytes = [System.Text.Encoding]::ASCII.GetBytes($cred)
$base64 = [System.Convert]::ToBase64String($bytes)

$uri = "https://$appName.scm.azurewebsites.net/api/zipdeploy"
$headers = @{
    Authorization = "Basic $base64"
}

try {
    Write-Host "Uploading ZIP (this may take a few minutes)..." -ForegroundColor Yellow
    $result = Invoke-RestMethod -Uri $uri -Method Post -InFile $zipPath -Headers $headers -ContentType "application/zip" -TimeoutSec 900
    Write-Host "Deployment successful!" -ForegroundColor Green
} catch {
    Write-Host "Deployment failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host "`nRestarting app..." -ForegroundColor Cyan
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"
& $AZ_PATH webapp restart --name $appName --resource-group infinityloop-prod 2>&1 | Out-Null

Write-Host "Done! Test at: https://$appName.azurewebsites.net" -ForegroundColor Green
