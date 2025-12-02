# Deploy Frontend to Azure Static Web Apps
# Run this after npm run build completes

param(
    [string]$ResourceGroup = "infinityloop-prod",
    [string]$AppName = "infinityloop-frontend"
)

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Frontend Deployment to Azure Static Web Apps" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$frontendPath = "C:\Users\dell\Desktop\azure\company_website\company_website\Project\website"

# Check if build exists
if (-not (Test-Path "$frontendPath\.next")) {
    Write-Host "ERROR: Build not found. Run 'npm run build' first." -ForegroundColor Red
    exit 1
}

Write-Host "`nBuild found! Deploying to Azure..." -ForegroundColor Green

# Get deployment token
Write-Host "`nGetting deployment token..." -NoNewline
$token = az staticwebapp secrets list --name $AppName --resource-group $ResourceGroup --query "properties.apiKey" --output tsv
Write-Host " Done" -ForegroundColor Green

# Navigate to frontend
Push-Location $frontendPath

try {
    # Deploy using Azure Static Web Apps CLI
    Write-Host "`nDeploying to Azure Static Web Apps..."
    Write-Host "(This may take 5-10 minutes)" -ForegroundColor Yellow
    
    # Create staticwebapp.config.json if not exists
    $config = @{
        navigationFallback = @{
            rewrite = "/index.html"
        }
        routes = @(
            @{
                route = "/*"
                allowedRoles = @("anonymous")
            }
        )
    } | ConvertTo-Json -Depth 10
    
    $config | Out-File -FilePath "staticwebapp.config.json" -Encoding UTF8 -Force
    
    # Deploy
    npx @azure/static-web-apps-cli deploy `
        --deployment-token $token `
        --app-location "." `
        --output-location ".next"
    
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "Deployment Complete!" -ForegroundColor Green
    Write-Host "========================================" -ForegroundColor Cyan
    Write-Host "`nFrontend URL: https://ashy-ocean-0c236150f.3.azurestaticapps.net" -ForegroundColor White
    Write-Host "`nNext Steps:" -ForegroundColor Yellow
    Write-Host "1. Configure DNS: CNAME www -> ashy-ocean-0c236150f.3.azurestaticapps.net" -ForegroundColor White
    Write-Host "2. Bind custom domain: infinityloop.online" -ForegroundColor White
    Write-Host "3. Test the frontend application" -ForegroundColor White
    Write-Host "========================================" -ForegroundColor Cyan
}
catch {
    Write-Host "`nERROR: Deployment failed" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}
finally {
    Pop-Location
}
