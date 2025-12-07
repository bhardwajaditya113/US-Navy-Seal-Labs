# ============================================
# Deployment Verification Script
# Verifies all resources are deployed correctly
# ============================================

param(
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroup = "infinityloop-prod"
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  DEPLOYMENT VERIFICATION" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

$allGood = $true

# Load configuration
if (Test-Path "azure-config.json") {
    $config = Get-Content "azure-config.json" | ConvertFrom-Json
    $apps = $config.Apps
} else {
    Write-Host "⚠ Warning: azure-config.json not found" -ForegroundColor Yellow
    Write-Host "Run 2-deploy-infrastructure.ps1 first" -ForegroundColor Yellow
    exit 1
}

# Check Resource Group
Write-Host "[1/6] Checking Resource Group..." -ForegroundColor Yellow
$rgExists = az group show --name $ResourceGroup --query "name" -o tsv 2>$null
if ($rgExists) {
    Write-Host "  ✓ Resource group exists" -ForegroundColor Green
} else {
    Write-Host "  ✗ Resource group not found" -ForegroundColor Red
    $allGood = $false
}

# Check App Service Plan
Write-Host "`n[2/6] Checking App Service Plan..." -ForegroundColor Yellow
$planName = $config.AppPlan
$planExists = az appservice plan show --name $planName --resource-group $ResourceGroup --query "name" -o tsv 2>$null
if ($planExists) {
    Write-Host "  ✓ App Service Plan exists: $planName" -ForegroundColor Green
    $planSku = az appservice plan show --name $planName --resource-group $ResourceGroup --query "sku.name" -o tsv
    Write-Host "  SKU: $planSku" -ForegroundColor Gray
} else {
    Write-Host "  ✗ App Service Plan not found" -ForegroundColor Red
    $allGood = $false
}

# Check MySQL Server
Write-Host "`n[3/6] Checking MySQL Server..." -ForegroundColor Yellow
$mysqlServer = $config.MySQLServer
$mysqlExists = az mysql flexible-server show --name $mysqlServer --resource-group $ResourceGroup --query "name" -o tsv 2>$null
if ($mysqlExists) {
    Write-Host "  ✓ MySQL Server exists: $mysqlServer" -ForegroundColor Green
    $mysqlState = az mysql flexible-server show --name $mysqlServer --resource-group $ResourceGroup --query "state" -o tsv
    Write-Host "  State: $mysqlState" -ForegroundColor Gray
} else {
    Write-Host "  ✗ MySQL Server not found" -ForegroundColor Red
    $allGood = $false
}

# Check Web Apps
Write-Host "`n[4/6] Checking Web Apps..." -ForegroundColor Yellow
$appCount = 0
$appSuccess = 0
foreach ($app in $apps) {
    $appCount++
    $appName = $app.name
    $appExists = az webapp show --name $appName --resource-group $ResourceGroup --query "name" -o tsv 2>$null
    
    if ($appExists) {
        $appState = az webapp show --name $appName --resource-group $ResourceGroup --query "state" -o tsv
        $appUrl = az webapp show --name $appName --resource-group $ResourceGroup --query "defaultHostName" -o tsv
        
        if ($appState -eq "Running") {
            Write-Host "  [$appCount/$($apps.Count)] ✓ $appName (Running)" -ForegroundColor Green
            Write-Host "    URL: https://$appUrl" -ForegroundColor Gray
            
            # Check staging slot
            $slotExists = az webapp deployment slot list --name $appName --resource-group $ResourceGroup --query "[?name=='staging'].name" -o tsv 2>$null
            if ($slotExists) {
                Write-Host "    Staging slot: ✓" -ForegroundColor Green
            } else {
                Write-Host "    Staging slot: ⚠ (may need B2+ plan)" -ForegroundColor Yellow
            }
            
            $appSuccess++
        } else {
            Write-Host "  [$appCount/$($apps.Count)] ⚠ $appName ($appState)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  [$appCount/$($apps.Count)] ✗ $appName (Not found)" -ForegroundColor Red
        $allGood = $false
    }
}

Write-Host "`n  Apps Running: $appSuccess/$($apps.Count)" -ForegroundColor $(if ($appSuccess -eq $apps.Count) { "Green" } else { "Yellow" })

# Check Databases
Write-Host "`n[5/6] Checking Databases..." -ForegroundColor Yellow
$dbCount = 0
$dbSuccess = 0
foreach ($app in $apps) {
    $dbCount++
    $dbName = ($app.name -replace "infinityloop-", "") + "_db"
    $dbExists = az mysql flexible-server db show --name $dbName --server-name $mysqlServer --resource-group $ResourceGroup --query "name" -o tsv 2>$null
    
    if ($dbExists) {
        Write-Host "  [$dbCount/$($apps.Count)] ✓ $dbName" -ForegroundColor Green
        $dbSuccess++
    } else {
        Write-Host "  [$dbCount/$($apps.Count)] ✗ $dbName (Not found)" -ForegroundColor Red
        $allGood = $false
    }
}

Write-Host "`n  Databases: $dbSuccess/$($apps.Count)" -ForegroundColor $(if ($dbSuccess -eq $apps.Count) { "Green" } else { "Red" })

# Check Custom Domains
Write-Host "`n[6/6] Checking Custom Domains..." -ForegroundColor Yellow
$domainCount = 0
$domainSuccess = 0
foreach ($app in $apps) {
    $domainCount++
    $customDomain = "$($app.subdomain).infinityloop.online"
    $domainBound = az webapp config hostname list --webapp-name $app.name --resource-group $ResourceGroup --query "[?name=='$customDomain'].name" -o tsv 2>$null
    
    if ($domainBound) {
        Write-Host "  [$domainCount/$($apps.Count)] ✓ $customDomain" -ForegroundColor Green
        $domainSuccess++
    } else {
        Write-Host "  [$domainCount/$($apps.Count)] ⚠ $customDomain (Not bound)" -ForegroundColor Yellow
    }
}

Write-Host "`n  Domains Bound: $domainSuccess/$($apps.Count)" -ForegroundColor $(if ($domainSuccess -eq $apps.Count) { "Green" } else { "Yellow" })

# Check Costs
Write-Host "`n[Bonus] Checking Costs..." -ForegroundColor Yellow
try {
    $costs = az consumption usage list --start-date (Get-Date).AddDays(-7).ToString("yyyy-MM-dd") --end-date (Get-Date).ToString("yyyy-MM-dd") --query "[].properties.pretaxCost" -o tsv 2>$null
    if ($costs) {
        $totalCost = ($costs | Measure-Object -Sum).Sum
        $dailyCost = [math]::Round($totalCost / 7, 2)
        $monthlyEstimate = [math]::Round($dailyCost * 30, 2)
        Write-Host "  Last 7 days: `$$([math]::Round($totalCost, 2))" -ForegroundColor Green
        Write-Host "  Estimated monthly: `$$monthlyEstimate" -ForegroundColor Green
        
        if ($monthlyEstimate -gt 30) {
            Write-Host "  ⚠ Monthly cost is above target ($18-23)" -ForegroundColor Yellow
        }
    } else {
        Write-Host "  ⚠ Cost data not available yet" -ForegroundColor Yellow
    }
} catch {
    Write-Host "  ⚠ Unable to retrieve cost data" -ForegroundColor Yellow
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  VERIFICATION SUMMARY" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

if ($allGood -and $appSuccess -eq $apps.Count -and $dbSuccess -eq $apps.Count) {
    Write-Host "✓ All checks passed!" -ForegroundColor Green
    Write-Host "`nYour deployment is ready!" -ForegroundColor Green
} else {
    Write-Host "⚠ Some checks failed. Review above." -ForegroundColor Yellow
    Write-Host "`nNext steps:" -ForegroundColor Cyan
    if (-not $allGood) {
        Write-Host "- Run 2-deploy-infrastructure.ps1 to create missing resources" -ForegroundColor White
    }
    if ($appSuccess -lt $apps.Count) {
        Write-Host "- Run 4-deploy-apps.ps1 to deploy applications" -ForegroundColor White
    }
    if ($domainSuccess -lt $apps.Count) {
        Write-Host "- Run 3-configure-domains.ps1 and configure DNS" -ForegroundColor White
    }
}

Write-Host "`nTest your applications:" -ForegroundColor Cyan
foreach ($app in $apps) {
    Write-Host "  https://$($app.subdomain).infinityloop.online" -ForegroundColor White
}

Write-Host "`n"

