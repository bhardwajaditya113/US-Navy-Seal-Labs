# Deploy using Kudu ZipDeploy API
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"
$appName = "infinityloop-api"

Write-Host "Getting deployment credentials..." -ForegroundColor Cyan
$user = & $AZ_PATH webapp deployment list-publishing-credentials `
    --name $appName `
    --resource-group infinityloop-prod `
    --query "publishingUserName" `
    --output tsv

$pass = & $AZ_PATH webapp deployment list-publishing-credentials `
    --name $appName `
    --resource-group infinityloop-prod `
    --query "publishingPassword" `
    --output tsv

Write-Host "User: $user" -ForegroundColor Gray

$cred = "$user`:$pass"
$bytes = [System.Text.Encoding]::ASCII.GetBytes($cred)
$base64 = [System.Convert]::ToBase64String($bytes)

$zipPath = "$env:TEMP\deploy-quick.zip"
if (-not (Test-Path $zipPath)) {
    Write-Host "Error: ZIP file not found at $zipPath" -ForegroundColor Red
    exit 1
}

Write-Host "Deploying via Kudu API..." -ForegroundColor Cyan
$uri = "https://$appName.scm.azurewebsites.net/api/zipdeploy"
$headers = @{
    Authorization = "Basic $base64"
}

try {
    $result = Invoke-RestMethod -Uri $uri -Method Post -InFile $zipPath -Headers $headers -ContentType "application/zip" -TimeoutSec 600
    Write-Host "Deployment successful!" -ForegroundColor Green
    Write-Host "Result: $result" -ForegroundColor Green
} catch {
    Write-Host "Deployment failed!" -ForegroundColor Red
    Write-Host "Error: $($_.Exception.Message)" -ForegroundColor Red
    if ($_.Exception.Response) {
        $reader = New-Object System.IO.StreamReader($_.Exception.Response.GetResponseStream())
        $responseBody = $reader.ReadToEnd()
        Write-Host "Response: $responseBody" -ForegroundColor Red
    }
    exit 1
}
