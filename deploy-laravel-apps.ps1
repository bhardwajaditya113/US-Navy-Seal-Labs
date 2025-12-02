# Deploy all Laravel applications to Azure
# This script packages and deploys all 11 Laravel apps

param(
    [Parameter(Mandatory = $false)]
    [string]$ResourceGroup = "infinityloop-prod",
    
    [Parameter(Mandatory = $false)]
    [switch]$SkipComposer = $false,
    
    [Parameter(Mandatory = $false)]
    [switch]$RunMigrations = $true
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Laravel Applications Deployment" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Define all applications
$apps = @(
    @{
        Path      = "directory_listing_website\directory_listing_website\source code"
        Name      = "infinityloop-directory"
        Database  = "directory_listing"
        Subdomain = "directory"
    },
    @{
        Path      = "hotel_booking_reservation_system\hotel\hotel"
        Name      = "infinityloop-hotel"
        Database  = "hotel_booking"
        Subdomain = "hotel"
    },
    @{
        Path      = "job_portal\job_portal\source code"
        Name      = "infinityloop-jobs"
        Database  = "job_portal"
        Subdomain = "jobs"
    },
    @{
        Path      = "lms_marketplace\source_code\source code"
        Name      = "infinityloop-lms"
        Database  = "lms_marketplace"
        Subdomain = "lms"
    },
    @{
        Path      = "multi_vendor_digital_marketplace\multi_vendor_digital_marketplace"
        Name      = "infinityloop-marketplace"
        Database  = "digital_marketplace"
        Subdomain = "marketplace"
    },
    @{
        Path      = "multi_vendor_food_marketplace\Food_Marketplace"
        Name      = "infinityloop-food"
        Database  = "food_marketplace"
        Subdomain = "food"
    },
    @{
        Path      = "news_portal\news_portal"
        Name      = "infinityloop-news"
        Database  = "news_portal"
        Subdomain = "news"
    },
    @{
        Path      = "non_profit_charity_website\charity_project"
        Name      = "infinityloop-charity"
        Database  = "charity_website"
        Subdomain = "charity"
    },
    @{
        Path      = "pos_system\POS System"
        Name      = "infinityloop-pos"
        Database  = "pos_system"
        Subdomain = "pos"
    },
    @{
        Path      = "school_erp\ERPschool"
        Name      = "infinityloop-school"
        Database  = "school_erp"
        Subdomain = "school"
    },
    @{
        Path      = "search\ai-search-engine"
        Name      = "infinityloop-search"
        Database  = "ai_search"
        Subdomain = "search"
    }
)

$successCount = 0
$failCount = 0
$baseDir = "c:\Users\dell\Desktop\azure"

foreach ($app in $apps) {
    Write-Host "`n========================================" -ForegroundColor Yellow
    Write-Host "Deploying: $($app.Name)" -ForegroundColor Yellow
    Write-Host "Subdomain: $($app.Subdomain).infinityloop.online" -ForegroundColor Yellow
    Write-Host "========================================" -ForegroundColor Yellow
    
    $appPath = Join-Path $baseDir $app.Path
    
    if (-not (Test-Path $appPath)) {
        Write-Host "  ✗ Path not found: $appPath" -ForegroundColor Red
        $failCount++
        continue
    }
    
    try {
        Push-Location $appPath
        
        # Step 1: Install Composer dependencies
        if (-not $SkipComposer) {
            Write-Host "  [1/6] Installing Composer dependencies..." -ForegroundColor Cyan
            if (Test-Path "composer.json") {
                composer install --no-dev --optimize-autoloader --no-interaction 2>&1 | Out-Null
                Write-Host "    ✓ Composer dependencies installed" -ForegroundColor Green
            }
            else {
                Write-Host "    ! No composer.json found, skipping" -ForegroundColor Yellow
            }
        }
        
        # Step 2: Create .deployment file for Azure
        Write-Host "  [2/6] Creating deployment configuration..." -ForegroundColor Cyan
        @"
[config]
SCM_DO_BUILD_DURING_DEPLOYMENT=false
WEBSITE_RUN_FROM_PACKAGE=1
"@ | Out-File -FilePath ".deployment" -Encoding UTF8
        
        # Step 3: Create web.config for PHP on Azure
        Write-Host "  [3/6] Creating web.config..." -ForegroundColor Cyan
        @"
<?xml version="1.0" encoding="utf-8"?>
<configuration>
  <system.webServer>
    <rewrite>
      <rules>
        <rule name="Imported Rule 1" stopProcessing="true">
          <match url="^(.*)/$" ignoreCase="false" />
          <conditions>
            <add input="{REQUEST_FILENAME}" matchType="IsDirectory" ignoreCase="false" negate="true" />
          </conditions>
          <action type="Redirect" redirectType="Permanent" url="/{R:1}" />
        </rule>
        <rule name="Imported Rule 2" stopProcessing="true">
          <match url="^" ignoreCase="false" />
          <conditions>
            <add input="{REQUEST_FILENAME}" matchType="IsDirectory" ignoreCase="false" negate="true" />
            <add input="{REQUEST_FILENAME}" matchType="IsFile" ignoreCase="false" negate="true" />
          </conditions>
          <action type="Rewrite" url="index.php" />
        </rule>
      </rules>
    </rewrite>
  </system.webServer>
</configuration>
"@ | Out-File -FilePath "web.config" -Encoding UTF8
        
        # Step 4: Create ZIP package
        Write-Host "  [4/6] Creating deployment package..." -ForegroundColor Cyan
        $zipFile = "$env:TEMP\$($app.Name)-$(Get-Date -Format 'yyyyMMddHHmmss').zip"
        
        # Create exclusion list
        $exclude = @(
            ".git",
            ".github",
            "tests",
            "node_modules",
            "*.md",
            ".env.example",
            ".gitignore",
            ".editorconfig"
        )
        
        # Use 7-Zip if available, otherwise use PowerShell compression
        if (Get-Command "7z" -ErrorAction SilentlyContinue) {
            $excludeArgs = $exclude | ForEach-Object { "-x!$_" }
            & 7z a -tzip $zipFile * $excludeArgs | Out-Null
        }
        else {
            # PowerShell method (slower but works)
            Get-ChildItem -Path . -Recurse | 
            Where-Object { $exclude -notcontains $_.Name } | 
            Compress-Archive -DestinationPath $zipFile -Force
        }
        
        $zipSize = [math]::Round((Get-Item $zipFile).Length / 1MB, 2)
        Write-Host "    ✓ Package created: $zipSize MB" -ForegroundColor Green
        
        # Step 5: Deploy to Azure
        Write-Host "  [5/6] Deploying to Azure Web App..." -ForegroundColor Cyan
        Write-Host "    This may take 2-5 minutes..." -ForegroundColor Gray
        
        $deployResult = az webapp deployment source config-zip `
            --resource-group $ResourceGroup `
            --name $app.Name `
            --src $zipFile `
            --timeout 600 `
            2>&1
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✓ Deployed successfully" -ForegroundColor Green
        }
        else {
            Write-Host "    ✗ Deployment failed: $deployResult" -ForegroundColor Red
            throw "Deployment failed"
        }
        
        # Step 6: Run post-deployment tasks
        Write-Host "  [6/6] Running post-deployment tasks..." -ForegroundColor Cyan
        
        # Clear Laravel cache
        az webapp ssh --resource-group $ResourceGroup --name $app.Name `
            --command "cd /home/site/wwwroot && php artisan config:clear && php artisan cache:clear && php artisan view:clear" `
            2>&1 | Out-Null
        
        if ($RunMigrations) {
            Write-Host "    Running database migrations..." -ForegroundColor Gray
            az webapp ssh --resource-group $ResourceGroup --name $app.Name `
                --command "cd /home/site/wwwroot && php artisan migrate --force" `
                2>&1 | Out-Null
        }
        
        # Restart web app
        az webapp restart --resource-group $ResourceGroup --name $app.Name --output none
        
        Write-Host "    ✓ Post-deployment tasks completed" -ForegroundColor Green
        
        # Cleanup
        Remove-Item $zipFile -Force -ErrorAction SilentlyContinue
        
        Write-Host "`n  ✓✓✓ $($app.Name) deployed successfully! ✓✓✓" -ForegroundColor Green
        Write-Host "  URL: https://$($app.Subdomain).infinityloop.online" -ForegroundColor Cyan
        
        $successCount++
        
    }
    catch {
        Write-Host "`n  ✗✗✗ Deployment failed for $($app.Name) ✗✗✗" -ForegroundColor Red
        Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
        $failCount++
    }
    finally {
        Pop-Location
    }
    
    # Small delay between deployments
    Start-Sleep -Seconds 2
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Deployment Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  Total applications: $($apps.Count)" -ForegroundColor White
Write-Host "  Successful: $successCount" -ForegroundColor Green
Write-Host "  Failed: $failCount" -ForegroundColor $(if ($failCount -gt 0) { "Red" } else { "Green" })

if ($successCount -gt 0) {
    Write-Host "`n  Live Applications:" -ForegroundColor Green
    foreach ($app in $apps) {
        Write-Host "    • https://$($app.Subdomain).infinityloop.online" -ForegroundColor Cyan
    }
}

if ($failCount -eq 0) {
    Write-Host "`n  🎉 All applications deployed successfully! 🎉" -ForegroundColor Green
}
else {
    Write-Host "`n  ⚠ Some deployments failed. Check logs above." -ForegroundColor Yellow
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host "1. Test each application URL" -ForegroundColor White
Write-Host "2. Configure custom domains (see DNS_CONFIGURATION_GUIDE.md)" -ForegroundColor White
Write-Host "3. Set up SSL certificates" -ForegroundColor White
Write-Host "4. Import databases if not done" -ForegroundColor White
Write-Host "========================================`n" -ForegroundColor Cyan
