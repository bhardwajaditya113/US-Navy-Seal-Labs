# Download Azure Web App Publish Profiles
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$apps = @(
    @{Name="API"; WebApp="infinityloop-api"},
    @{Name="DIRECTORY"; WebApp="infinityloop-directory"},
    @{Name="HOTEL"; WebApp="infinityloop-hotel"},
    @{Name="JOBS"; WebApp="infinityloop-jobs"},
    @{Name="LMS"; WebApp="infinityloop-lms"},
    @{Name="MARKETPLACE"; WebApp="infinityloop-marketplace"},
    @{Name="FOOD"; WebApp="infinityloop-food"},
    @{Name="NEWS"; WebApp="infinityloop-news"},
    @{Name="CHARITY"; WebApp="infinityloop-charity"},
    @{Name="POS"; WebApp="infinityloop-pos"},
    @{Name="SCHOOL"; WebApp="infinityloop-school"}
)

$outputDir = "publish-profiles"
if (-not (Test-Path $outputDir)) {
    New-Item -ItemType Directory -Path $outputDir -Force | Out-Null
}

Write-Host "`n=== DOWNLOADING PUBLISH PROFILES ===" -ForegroundColor Cyan
Write-Host "These files contain credentials for GitHub Actions deployment`n"

foreach ($app in $apps) {
    $outputFile = "$outputDir\$($app.Name).xml"
    Write-Host "[$($apps.IndexOf($app) + 1)/$($apps.Count)] Downloading: $($app.WebApp)" -NoNewline
    
    $result = & $AZ_PATH webapp deployment list-publishing-profiles `
        --name $app.WebApp `
        --resource-group infinityloop-prod `
        --xml 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Set-Content -Path $outputFile -Value $result -Force
        Write-Host " ✅" -ForegroundColor Green
    } else {
        Write-Host " ❌" -ForegroundColor Red
    }
}

Write-Host "`n=== NEXT STEPS ===" -ForegroundColor Cyan
Write-Host @"

1. Go to GitHub Repository Settings:
   https://github.com/infinty-loop/company_website/settings/secrets/actions

2. Click "New repository secret" and add each profile:

"@ -ForegroundColor Yellow

foreach ($app in $apps) {
    $file = "$outputDir\$($app.Name).xml"
    if (Test-Path $file) {
        Write-Host "   Secret Name: AZURE_WEBAPP_PUBLISH_PROFILE_$($app.Name)" -ForegroundColor Cyan
        Write-Host "   Value: Copy entire contents of $file" -ForegroundColor Gray
        Write-Host ""
    }
}

Write-Host @"
3. Also add database secrets:
   - DB_HOST: infinityloop-mysql.mysql.database.azure.com
   - DB_USERNAME: adminuser
   - DB_PASSWORD: InfinityLoop2025!

4. Commit and push the .github/workflows files to trigger deployment

"@ -ForegroundColor Yellow

Write-Host "✅ All publish profiles saved to $outputDir folder" -ForegroundColor Green
