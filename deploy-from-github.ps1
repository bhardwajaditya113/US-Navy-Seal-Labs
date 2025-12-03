# Deploy one Laravel app to Azure - API (Company Backend)
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$appName = "infinityloop-api"
$sourcePath = "C:\Users\dell\Desktop\azure\company_website\company_website\Project\backend"
$dbName = "company_backend"

Write-Host "`nDeploying $appName from GitHub..." -ForegroundColor Cyan

# Step 1: Get publishing credentials
Write-Host "[1/5] Getting deployment credentials..." -NoNewline
$creds = & $AZ_PATH webapp deployment list-publishing-credentials --name $appName --resource-group infinityloop-prod 2>$null | ConvertFrom-Json
$kuduUrl = "https://$appName.scm.azurewebsites.net"
$username = $creds.publishingUserName
$password = $creds.publishingPassword
$base64Auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${username}:${password}"))
Write-Host " Done" -ForegroundColor Green

# Step 2: Deploy from GitHub
Write-Host "[2/5] Triggering GitHub deployment..." -NoNewline
try {
    $body = @{
        properties = @{
            repoUrl = "https://github.com/bhardwajaditya113/company_website.git"
            branch = "main"
            isManualIntegration = $true
        }
    } | ConvertTo-Json

    $headers = @{
        Authorization = "Basic $base64Auth"
        "Content-Type" = "application/json"
    }
    
    $deployUrl = "$kuduUrl/api/settings"
    $result = Invoke-RestMethod -Uri $deployUrl -Method Post -Body $body -Headers $headers -ErrorAction Stop
    Write-Host " Done" -ForegroundColor Green
} catch {
    Write-Host " Failed" -ForegroundColor Red
    Write-Host "Error: $_" -ForegroundColor Red
}

Write-Host "`nDeployment initiated from GitHub!" -ForegroundColor Green
Write-Host "Monitor at: $kuduUrl/api/deployments/latest" -ForegroundColor Cyan
