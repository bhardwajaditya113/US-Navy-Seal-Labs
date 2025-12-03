# Setup GitHub Secrets for Azure Deployment
# This script adds Azure publish profiles to GitHub Secrets

$apps = @(
    @{Name="infinityloop-api"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_API"},
    @{Name="infinityloop-directory"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_DIRECTORY"},
    @{Name="infinityloop-hotel"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_HOTEL"},
    @{Name="infinityloop-jobs"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_JOBS"},
    @{Name="infinityloop-lms"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_LMS"},
    @{Name="infinityloop-marketplace"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_MARKETPLACE"},
    @{Name="infinityloop-food"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_FOOD"},
    @{Name="infinityloop-news"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_NEWS"},
    @{Name="infinityloop-charity"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_CHARITY"},
    @{Name="infinityloop-pos"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_POS"},
    @{Name="infinityloop-school"; Secret="AZURE_WEBAPP_PUBLISH_PROFILE_SCHOOL"}
)

$repo = "bhardwajaditya113/company_website"

Write-Host "`n=== Setting up GitHub Secrets for Azure Deployment ===" -ForegroundColor Cyan
Write-Host "Repository: $repo`n" -ForegroundColor Yellow

foreach ($app in $apps) {
    Write-Host "Processing: $($app.Name)..." -ForegroundColor Green
    
    # Get publish profile from Azure
    Write-Host "  - Downloading publish profile from Azure..." -ForegroundColor Gray
    $profile = az webapp deployment list-publishing-profiles `
        --name $app.Name `
        --resource-group infinityloop-prod `
        --xml 2>$null
    
    if ($LASTEXITCODE -eq 0 -and $profile) {
        # Save to temporary file
        $tempFile = [System.IO.Path]::GetTempFileName()
        $profile | Out-File -FilePath $tempFile -Encoding utf8
        
        # Upload to GitHub Secrets
        Write-Host "  - Uploading to GitHub Secrets as $($app.Secret)..." -ForegroundColor Gray
        gh secret set $app.Secret --repo $repo --body-file $tempFile
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host "  ✓ Success!" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Failed to set secret" -ForegroundColor Red
        }
        
        # Clean up temp file
        Remove-Item $tempFile -Force
    } else {
        Write-Host "  ✗ Failed to get publish profile" -ForegroundColor Red
    }
    
    Write-Host ""
}

Write-Host "=== Setup Complete! ===" -ForegroundColor Cyan
Write-Host ""
Write-Host "You can now trigger deployments by pushing to main branch." -ForegroundColor Yellow
Write-Host ""
