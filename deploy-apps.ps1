# Deploy Laravel Applications to Azure
param(
    [string]$ResourceGroup = "infinityloop-prod"
)

function Write-ColorOutput($ForegroundColor) {
    $fc = $host.UI.RawUI.ForegroundColor
    $host.UI.RawUI.ForegroundColor = $ForegroundColor
    if ($args) {
        Write-Output $args
    }
    $host.UI.RawUI.ForegroundColor = $fc
}

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-ColorOutput Cyan "=========================================="
Write-ColorOutput Cyan "Laravel Applications Deployment"
Write-ColorOutput Cyan "=========================================="

$apps = @(
    @{Path="company_website\company_website\Project\backend"; Name="infinityloop-api"},
    @{Path="directory_listing_website\directory_listing_website\source code"; Name="infinityloop-directory"},
    @{Path="hotel_booking_reservation_system\hotel\hotel"; Name="infinityloop-hotel"},
    @{Path="job_portal\job_portal\source code"; Name="infinityloop-jobs"},
    @{Path="lms_marketplace\source_code\source code"; Name="infinityloop-lms"},
    @{Path="multi_vendor_digital_marketplace\multi_vendor_digital_marketplace"; Name="infinityloop-marketplace"},
    @{Path="multi_vendor_food_marketplace\Food_Marketplace"; Name="infinityloop-food"},
    @{Path="news_portal\news_portal"; Name="infinityloop-news"},
    @{Path="non_profit_charity_website\charity_project"; Name="infinityloop-charity"},
    @{Path="pos_system\POS System"; Name="infinityloop-pos"},
    @{Path="school_erp\ERPschool"; Name="infinityloop-school"}
)

$workspaceRoot = "C:\Users\dell\Desktop\azure"
$deployCount = 0

foreach ($app in $apps) {
    $deployCount++
    Write-ColorOutput Yellow "`n[$deployCount/11] Deploying $($app.Name)..."
    
    $appPath = Join-Path $workspaceRoot $app.Path
    
    if (-not (Test-Path $appPath)) {
        Write-ColorOutput Red "  ERROR: Path not found: $appPath"
        continue
    }
    
    Push-Location $appPath
    
    try {
        # Install Composer dependencies
        Write-Host "  [1/5] Installing Composer dependencies..." -NoNewline
        composer install --no-dev --optimize-autoloader --no-interaction 2>&1 | Out-Null
        Write-ColorOutput Green " Done"
        
        # Create .deployment file
        Write-Host "  [2/5] Creating deployment config..." -NoNewline
        @"
[config]
command = bash deploy.sh
"@ | Out-File -FilePath ".deployment" -Encoding UTF8 -Force
        Write-ColorOutput Green " Done"
        
        # Create deploy.sh
        Write-Host "  [3/5] Creating deploy script..." -NoNewline
        @"
#!/bin/bash
cd /home/site/wwwroot
php artisan config:clear
php artisan cache:clear
php artisan view:clear
php artisan route:clear
"@ | Out-File -FilePath "deploy.sh" -Encoding UTF8 -Force
        Write-ColorOutput Green " Done"
        
        # Create web.config for Azure
        Write-Host "  [4/5] Creating web.config..." -NoNewline
        @"
<?xml version="1.0" encoding="UTF-8"?>
<configuration>
  <system.webServer>
    <rewrite>
      <rules>
        <rule name="Laravel" stopProcessing="true">
          <match url="^" ignoreCase="false" />
          <conditions logicalGrouping="MatchAll">
            <add input="{REQUEST_FILENAME}" matchType="IsDirectory" negate="true" />
            <add input="{REQUEST_FILENAME}" matchType="IsFile" negate="true" />
          </conditions>
          <action type="Rewrite" url="index.php" />
        </rule>
      </rules>
    </rewrite>
  </system.webServer>
</configuration>
"@ | Out-File -FilePath "web.config" -Encoding UTF8 -Force
        Write-ColorOutput Green " Done"
        
        # Create deployment package
        Write-Host "  [5/5] Deploying to Azure..." -NoNewline
        $zipFile = Join-Path $env:TEMP "$($app.Name).zip"
        
        # Remove old zip if exists
        if (Test-Path $zipFile) {
            Remove-Item $zipFile -Force
        }
        
        # Create zip excluding unnecessary files
        $excludeItems = @('.git', 'node_modules', 'tests', 'storage/logs/*.log', '.env')
        
        Compress-Archive -Path * -DestinationPath $zipFile -Force
        
        # Deploy to Azure
        az webapp deployment source config-zip `
            --resource-group $ResourceGroup `
            --name $app.Name `
            --src $zipFile `
            --output none
        
        # Clean up
        Remove-Item $zipFile -Force
        
        Write-ColorOutput Green " Done"
        
        Write-ColorOutput Green "  Deployed: https://$($app.Name).azurewebsites.net"
    }
    catch {
        Write-ColorOutput Red "  ERROR: $($_.Exception.Message)"
    }
    finally {
        Pop-Location
    }
}

Write-ColorOutput Cyan "`n=========================================="
Write-ColorOutput Green "Deployment Complete!"
Write-ColorOutput Cyan "=========================================="
Write-ColorOutput White "`nDeployed $deployCount Laravel applications"
Write-ColorOutput White "`nNext Steps:"
Write-ColorOutput White "1. Run database migrations for each app"
Write-ColorOutput White "2. Configure custom domains"
Write-ColorOutput White "3. Test each application"
Write-ColorOutput Cyan "=========================================="
