# Deploy all Laravel apps using az webapp up
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$apps = @(
    @{name="infinityloop-api"; path="C:\Users\dell\Desktop\azure\company_website\company_website\Project\backend"},
    @{name="infinityloop-directory"; path="C:\Users\dell\Desktop\azure\directory_listing_website\directory_listing_website\source code"},
    @{name="infinityloop-hotel"; path="C:\Users\dell\Desktop\azure\hotel_booking_reservation_system\hotel\hotel"},
    @{name="infinityloop-jobs"; path="C:\Users\dell\Desktop\azure\job_portal\job_portal\source code"},
    @{name="infinityloop-lms"; path="C:\Users\dell\Desktop\azure\lms_marketplace\source_code\source code"},
    @{name="infinityloop-marketplace"; path="C:\Users\dell\Desktop\azure\multi_vendor_digital_marketplace\multi_vendor_digital_marketplace"},
    @{name="infinityloop-food"; path="C:\Users\dell\Desktop\azure\multi_vendor_food_marketplace\Food_Marketplace"},
    @{name="infinityloop-news"; path="C:\Users\dell\Desktop\azure\news_portal\news_portal"},
    @{name="infinityloop-charity"; path="C:\Users\dell\Desktop\azure\non_profit_charity_website\charity_project"},
    @{name="infinityloop-pos"; path="C:\Users\dell\Desktop\azure\pos_system\POS System"},
    @{name="infinityloop-school"; path="C:\Users\dell\Desktop\azure\school_erp\ERPschool"}
)

Write-Host "`n=== Deploying All Apps with az webapp up ===" -ForegroundColor Cyan
Write-Host "This will take 10-15 minutes per app...`n" -ForegroundColor Yellow

$successful = 0
$failed = 0

foreach ($app in $apps) {
    Write-Host "[$($successful + $failed + 1)/11] Deploying $($app.name)..." -ForegroundColor Cyan
    
    if (-not (Test-Path $app.path)) {
        Write-Host "  Path not found: $($app.path)" -ForegroundColor Red
        $failed++
        continue
    }
    
    Push-Location $app.path
    
    try {
        Write-Host "  Deploying from: $($app.path)" -ForegroundColor Gray
        $output = & $AZ_PATH webapp up `
            --name $app.name `
            --resource-group infinityloop-prod `
            --runtime "PHP:8.2" `
            --os-type Linux 2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  SUCCESS" -ForegroundColor Green
            $successful++
        } else {
            Write-Host "  FAILED" -ForegroundColor Red
            Write-Host "  Error: $output" -ForegroundColor Red
            $failed++
        }
    } catch {
        Write-Host "  FAILED: $_" -ForegroundColor Red
        $failed++
    } finally {
        Pop-Location
    }
    
    Write-Host ""
}

Write-Host "`n=== Deployment Summary ===" -ForegroundColor Cyan
Write-Host "Successful: $successful" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor Red

Write-Host "`nNext: Run .\run-migrations.ps1 to setup databases" -ForegroundColor Yellow
