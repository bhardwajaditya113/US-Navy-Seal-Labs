# Automated Azure DevOps Setup via CLI
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
$env:Path += ";C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin"

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Azure DevOps Automated Setup" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Configuration
$orgName = "infinty-loop"
$projectName = "InfinityLoop-Apps"
$serviceConnectionName = "Azure-Connection"
$resourceGroup = "infinityloop-prod"

Write-Host "`n[Step 1/6] Installing Azure DevOps CLI extension..." -ForegroundColor Yellow
Write-Host "  Installing extension..." -NoNewline
az extension add --name azure-devops --only-show-errors 2>$null
if ($LASTEXITCODE -eq 0) {
    Write-Host " Done" -ForegroundColor Green
} else {
    Write-Host " Already installed" -ForegroundColor Gray
}

Write-Host "`n[Step 2/6] Configuring Azure DevOps..." -ForegroundColor Yellow
Write-Host "  Please visit: https://dev.azure.com" -ForegroundColor Yellow
Write-Host "  And create organization: $orgName" -ForegroundColor Yellow
Write-Host "  Then press Enter to continue..." -ForegroundColor Yellow
Read-Host

# Set default organization
az devops configure --defaults organization=https://dev.azure.com/$orgName

Write-Host "`n[Step 3/6] Creating project..." -ForegroundColor Yellow
Write-Host "  Creating $projectName..." -NoNewline

$projectExists = az devops project show --project $projectName --output json 2>$null
if ($projectExists) {
    Write-Host " Already exists" -ForegroundColor Gray
} else {
    az devops project create --name $projectName --visibility private --output none 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host " Done" -ForegroundColor Green
    } else {
        Write-Host " Failed (create manually)" -ForegroundColor Yellow
    }
}

# Set default project
az devops configure --defaults project=$projectName

Write-Host "`n[Step 4/6] Creating service endpoint for Azure..." -ForegroundColor Yellow
Write-Host "  Getting Azure subscription info..." -NoNewline

$subscriptionId = az account show --query id -o tsv
$subscriptionName = az account show --query name -o tsv
$tenantId = az account show --query tenantId -o tsv

Write-Host " Done" -ForegroundColor Green
Write-Host "    Subscription: $subscriptionName" -ForegroundColor Gray
Write-Host "    Subscription ID: $subscriptionId" -ForegroundColor Gray

Write-Host "`n  Creating service principal..." -NoNewline

# Create service principal
$sp = az ad sp create-for-rbac `
    --name "azure-devops-$projectName" `
    --role Contributor `
    --scopes "/subscriptions/$subscriptionId/resourceGroups/$resourceGroup" `
    --output json | ConvertFrom-Json

if ($LASTEXITCODE -eq 0) {
    Write-Host " Done" -ForegroundColor Green
    Write-Host "    Client ID: $($sp.appId)" -ForegroundColor Gray
} else {
    Write-Host " Failed" -ForegroundColor Red
    exit 1
}

Write-Host "`n  Creating service endpoint..." -NoNewline

# Create service endpoint JSON
$serviceEndpoint = @{
    authorization = @{
        parameters = @{
            serviceprincipalid = $sp.appId
            serviceprincipalkey = $sp.password
            tenantid = $tenantId
        }
        scheme = "ServicePrincipal"
    }
    data = @{
        subscriptionId = $subscriptionId
        subscriptionName = $subscriptionName
        environment = "AzureCloud"
        scopeLevel = "Subscription"
    }
    name = $serviceConnectionName
    type = "azurerm"
    url = "https://management.azure.com/"
    isShared = $false
    isReady = $true
} | ConvertTo-Json -Depth 10

$serviceEndpoint | Out-File -FilePath "service-endpoint.json" -Encoding UTF8

az devops service-endpoint create --service-endpoint-configuration service-endpoint.json --output none 2>$null

if ($LASTEXITCODE -eq 0) {
    Write-Host " Done" -ForegroundColor Green
} else {
    Write-Host " Manual creation needed" -ForegroundColor Yellow
}

Remove-Item "service-endpoint.json" -Force -ErrorAction SilentlyContinue

Write-Host "`n[Step 5/6] Importing repository from GitHub..." -ForegroundColor Yellow
Write-Host "  Checking if repo exists..." -NoNewline

$repoExists = az repos show --repository company_website --output json 2>$null
if ($repoExists) {
    Write-Host " Already exists" -ForegroundColor Gray
} else {
    Write-Host " Importing..." -ForegroundColor Yellow
    Write-Host "  This requires manual setup:" -ForegroundColor Yellow
    Write-Host "    1. Go to Repos in Azure DevOps" -ForegroundColor White
    Write-Host "    2. Import repository" -ForegroundColor White
    Write-Host "    3. URL: https://github.com/infinty-loop/company_website" -ForegroundColor White
}

Write-Host "`n[Step 6/6] Creating pipelines..." -ForegroundColor Yellow

# App configurations
$apps = @(
    "api", "directory", "hotel", "jobs", "lms", 
    "marketplace", "food", "news", "charity", "pos", "school"
)

foreach ($app in $apps) {
    Write-Host "  Creating pipeline for $app..." -NoNewline
    
    # Check if pipeline exists
    $pipelineExists = az pipelines show --name "Deploy-$app" --output json 2>$null
    
    if ($pipelineExists) {
        Write-Host " Already exists" -ForegroundColor Gray
    } else {
        # Create pipeline
        az pipelines create `
            --name "Deploy-$app" `
            --repository company_website `
            --repository-type tfsgit `
            --branch main `
            --yml-path "azure-pipelines-$app.yml" `
            --skip-first-run `
            --output none 2>$null
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " Done" -ForegroundColor Green
        } else {
            Write-Host " Create manually" -ForegroundColor Yellow
        }
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Setup Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nAzure DevOps:" -ForegroundColor Yellow
Write-Host "  Organization: https://dev.azure.com/$orgName" -ForegroundColor White
Write-Host "  Project: $projectName" -ForegroundColor White

Write-Host "`nService Principal Created:" -ForegroundColor Yellow
Write-Host "  Client ID: $($sp.appId)" -ForegroundColor White
Write-Host "  Client Secret: $($sp.password)" -ForegroundColor White

Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "1. Add pipeline variables in Azure DevOps:" -ForegroundColor White
Write-Host "   - Go to Pipelines > Library" -ForegroundColor Gray
Write-Host "   - Create variable group: Database-Config" -ForegroundColor Gray
Write-Host "   - Add: DB_HOST, DB_USERNAME, DB_PASSWORD" -ForegroundColor Gray
Write-Host "2. Push pipeline YAML files to your repo" -ForegroundColor White
Write-Host "3. Run first pipeline to deploy" -ForegroundColor White

Write-Host "`nPipeline URLs:" -ForegroundColor Yellow
Write-Host "  https://dev.azure.com/$orgName/$projectName/_build" -ForegroundColor White

Write-Host ""
