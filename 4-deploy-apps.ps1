# ============================================
# Initial Application Deployment Script
# Deploys all apps for the first time
# After this, use CI/CD pipelines for updates
# ============================================

param(
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroup = "infinityloop-prod"
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  INITIAL APPLICATION DEPLOYMENT" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Load configuration
if (Test-Path "azure-config.json") {
    $config = Get-Content "azure-config.json" | ConvertFrom-Json
    $apps = $config.Apps
} else {
    Write-Host "Error: azure-config.json not found. Run 2-deploy-infrastructure.ps1 first." -ForegroundColor Red
    exit 1
}

# Define app paths (relative to script location)
$appPaths = @{
    "infinityloop-api" = "company_website/Project/backend"
    "infinityloop-directory" = "directory_listing_website/source code"
    "infinityloop-hotel" = "hotel_booking_reservation_system/hotel"
    "infinityloop-jobs" = "job_portal/source code"
    "infinityloop-lms" = "lms_marketplace/source code"
    "infinityloop-marketplace" = "multi_vendor_digital_marketplace/multi_vendor_digital_marketplace"
    "infinityloop-food" = "multi_vendor_food_marketplace/food"
    "infinityloop-news" = "news_portal/main_files"
    "infinityloop-charity" = "non_profit_charity_website/charity_project"
    "infinityloop-pos" = "pos_system/pos"
    "infinityloop-school" = "school_erp/school"
}

$scriptRoot = $PSScriptRoot
$appCount = 0
$successCount = 0
$failCount = 0

foreach ($app in $apps) {
    $appCount++
    $appName = $app.name
    $appPath = $appPaths[$appName]
    
    if (-not $appPath) {
        Write-Host "`n[$appCount/$($apps.Count)] ⚠ Skipping $appName (path not found)" -ForegroundColor Yellow
        $failCount++
        continue
    }
    
    $fullPath = Join-Path $scriptRoot $appPath
    
    if (-not (Test-Path $fullPath)) {
        Write-Host "`n[$appCount/$($apps.Count)] ⚠ Skipping $appName (directory not found: $fullPath)" -ForegroundColor Yellow
        $failCount++
        continue
    }
    
    Write-Host "`n[$appCount/$($apps.Count)] Deploying $appName" -ForegroundColor Cyan
    Write-Host "  Path: $appPath" -ForegroundColor Gray
    
    try {
        # Create temporary zip file
        $zipPath = "$env:TEMP\$appName-deploy-$(Get-Date -Format 'yyyyMMddHHmmss').zip"
        
        if (Test-Path $zipPath) {
            Remove-Item $zipPath -Force
        }
        
        Write-Host "  Creating deployment package..." -NoNewline
        Compress-Archive -Path "$fullPath\*" -DestinationPath $zipPath -Force
        $sizeMB = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
        Write-Host " $sizeMB MB" -ForegroundColor Green
        
        # Deploy to staging slot first (if exists)
        Write-Host "  Deploying to staging slot..." -NoNewline
        $deployResult = az webapp deployment source config-zip `
            --resource-group $ResourceGroup `
            --name $appName `
            --slot staging `
            --src $zipPath `
            --timeout 600 `
            2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " ✓" -ForegroundColor Green
            
            # Wait a bit for staging to be ready
            Write-Host "  Waiting for staging to be ready..." -NoNewline
            Start-Sleep -Seconds 10
            Write-Host " ✓" -ForegroundColor Green
            
            # Swap staging to production (zero-downtime)
            Write-Host "  Swapping staging to production..." -NoNewline
            $swapResult = az webapp deployment slot swap `
                --resource-group $ResourceGroup `
                --name $appName `
                --slot staging `
                --target-slot production `
                2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host " ✓" -ForegroundColor Green
                Write-Host "  ✓ $appName deployed successfully!" -ForegroundColor Green
                $successCount++
            } else {
                Write-Host " ✗" -ForegroundColor Red
                Write-Host "  ⚠ Swap failed, but staging deployment succeeded" -ForegroundColor Yellow
                Write-Host "  Deploy directly to production..." -NoNewline
                
                # Fallback: deploy directly to production
                az webapp deployment source config-zip `
                    --resource-group $ResourceGroup `
                    --name $appName `
                    --src $zipPath `
                    --timeout 600 `
                    --output none 2>&1 | Out-Null
                
                if ($LASTEXITCODE -eq 0) {
                    Write-Host " ✓" -ForegroundColor Green
                    $successCount++
                } else {
                    Write-Host " ✗" -ForegroundColor Red
                    $failCount++
                }
            }
        } else {
            # No staging slot, deploy directly to production
            Write-Host " (no staging slot, deploying to production)..." -NoNewline
            $deployResult = az webapp deployment source config-zip `
                --resource-group $ResourceGroup `
                --name $appName `
                --src $zipPath `
                --timeout 600 `
                2>&1
            
            if ($LASTEXITCODE -eq 0) {
                Write-Host " ✓" -ForegroundColor Green
                Write-Host "  ✓ $appName deployed successfully!" -ForegroundColor Green
                $successCount++
            } else {
                Write-Host " ✗" -ForegroundColor Red
                Write-Host "  ✗ Deployment failed: $($deployResult -join ' ')" -ForegroundColor Red
                $failCount++
            }
        }
        
        # Clean up
        if (Test-Path $zipPath) {
            Remove-Item $zipPath -Force -ErrorAction SilentlyContinue
        }
        
    } catch {
        Write-Host " ✗" -ForegroundColor Red
        Write-Host "  ✗ Error: $_" -ForegroundColor Red
        $failCount++
    }
    
    # Small delay between deployments
    if ($appCount -lt $apps.Count) {
        Start-Sleep -Seconds 3
    }
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  DEPLOYMENT SUMMARY" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "Total Apps: $($apps.Count)" -ForegroundColor White
Write-Host "Successful: $successCount" -ForegroundColor Green
Write-Host "Failed: $failCount" -ForegroundColor $(if ($failCount -eq 0) { "Green" } else { "Red" })

if ($failCount -eq 0) {
    Write-Host "`n✓ All applications deployed successfully!" -ForegroundColor Green
} else {
    Write-Host "`n⚠ Some deployments failed. Check logs above." -ForegroundColor Yellow
}

Write-Host "`nNext Steps:" -ForegroundColor Cyan
Write-Host "1. Set up Azure DevOps pipelines for CI/CD (see AZURE_DEVOPS_SETUP.md)" -ForegroundColor White
Write-Host "2. Configure DNS records (see dns-config.json)" -ForegroundColor White
Write-Host "3. Test all applications" -ForegroundColor White
Write-Host "`n"

