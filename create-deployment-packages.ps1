# Create deployment packages for all Laravel applications
# This script creates ZIP files ready for Azure upload

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  Creating Deployment Packages" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$baseDir = "c:\Users\dell\Desktop\azure"
$outputDir = "$baseDir\deployment-packages"

# Create output directory
Write-Host "`nCreating output directory..." -ForegroundColor Yellow
New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
Write-Host "Output directory: $outputDir" -ForegroundColor Green

# Application definitions
$apps = @(
    @{Path="company_website\company_website\Project\backend"; Name="infinityloop-api"; DB="company_backend"},
    @{Path="directory_listing_website\directory_listing_website\source code"; Name="infinityloop-directory"; DB="directory_listing"},
    @{Path="hotel_booking_reservation_system\hotel\hotel"; Name="infinityloop-hotel"; DB="hotel_booking"},
    @{Path="job_portal\job_portal\source code"; Name="infinityloop-jobs"; DB="job_portal"},
    @{Path="lms_marketplace\source_code\source code"; Name="infinityloop-lms"; DB="lms_marketplace"},
    @{Path="multi_vendor_digital_marketplace\multi_vendor_digital_marketplace"; Name="infinityloop-marketplace"; DB="digital_marketplace"},
    @{Path="multi_vendor_food_marketplace\Food_Marketplace"; Name="infinityloop-food"; DB="food_marketplace"},
    @{Path="news_portal\news_portal"; Name="infinityloop-news"; DB="news_portal"},
    @{Path="non_profit_charity_website\charity_project"; Name="infinityloop-charity"; DB="charity_website"},
    @{Path="pos_system\POS System"; Name="infinityloop-pos"; DB="pos_system"},
    @{Path="school_erp\ERPschool"; Name="infinityloop-school"; DB="school_erp"},
    @{Path="search\ai-search-engine"; Name="infinityloop-search"; DB="ai_search"}
)

$successCount = 0
$failCount = 0

foreach ($app in $apps) {
    Write-Host "`n------------------------------------------" -ForegroundColor Yellow
    Write-Host "Processing: $($app.Name)" -ForegroundColor Cyan
    Write-Host "------------------------------------------" -ForegroundColor Yellow
    
    $appPath = Join-Path $baseDir $app.Path
    $zipFile = Join-Path $outputDir "$($app.Name).zip"
    
    if (Test-Path $appPath) {
        Write-Host "  [1/3] Found application at: $appPath" -ForegroundColor Gray
        
        # Create web.config for Azure
        Write-Host "  [2/3] Creating Azure configuration files..." -ForegroundColor Gray
        $webConfig = @"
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
"@
        $webConfig | Out-File -FilePath (Join-Path $appPath "web.config") -Encoding UTF8 -Force
        
        # Create .deployment file
        $deployment = @"
[config]
SCM_DO_BUILD_DURING_DEPLOYMENT=false
WEBSITE_RUN_FROM_PACKAGE=1
"@
        $deployment | Out-File -FilePath (Join-Path $appPath ".deployment") -Encoding UTF8 -Force
        
        # Create ZIP package
        Write-Host "  [3/3] Creating ZIP package..." -ForegroundColor Gray
        
        try {
            # Remove existing ZIP if present
            if (Test-Path $zipFile) {
                Remove-Item $zipFile -Force
            }
            
            # Create ZIP
            Compress-Archive -Path "$appPath\*" -DestinationPath $zipFile -Force
            
            $fileSize = [math]::Round((Get-Item $zipFile).Length / 1MB, 2)
            Write-Host "  SUCCESS: Created $($app.Name).zip ($fileSize MB)" -ForegroundColor Green
            $successCount++
            
        } catch {
            Write-Host "  ERROR: Failed to create ZIP - $($_.Exception.Message)" -ForegroundColor Red
            $failCount++
        }
        
    } else {
        Write-Host "  ERROR: Path not found - $appPath" -ForegroundColor Red
        $failCount++
    }
}

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "  Package Creation Summary" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Total apps: $($apps.Count)" -ForegroundColor White
Write-Host "Successful: $successCount" -ForegroundColor Green
Write-Host "Failed: $failCount" -ForegroundColor $(if ($failCount -gt 0) { "Red" } else { "Green" })
Write-Host "`nPackages location: $outputDir" -ForegroundColor Yellow

if ($successCount -gt 0) {
    Write-Host "`n==========================================" -ForegroundColor Green
    Write-Host "  NEXT STEPS" -ForegroundColor Green
    Write-Host "==========================================" -ForegroundColor Green
    Write-Host "1. Go to Azure Portal: https://portal.azure.com" -ForegroundColor White
    Write-Host "2. Navigate to each Web App" -ForegroundColor White
    Write-Host "3. Go to: Advanced Tools > Go > Tools > Zip Push Deploy" -ForegroundColor White
    Write-Host "4. Upload the corresponding ZIP file" -ForegroundColor White
    Write-Host "5. See PORTAL_DEPLOYMENT_GUIDE.md for detailed instructions" -ForegroundColor White
}

Write-Host "`n"
