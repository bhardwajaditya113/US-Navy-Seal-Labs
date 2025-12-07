# Setup GitHub Secrets for Azure Deployment
# This script adds Azure publish profiles to GitHub Secrets

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  GITHUB ACTIONS CI/CD SETUP" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

# Authenticate GitHub CLI
Write-Host "Step 1: Authenticate GitHub CLI" -ForegroundColor Yellow
gh auth status 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Please authenticate..." -ForegroundColor Cyan
    gh auth login
}
Write-Host "✅ Authenticated" -ForegroundColor Green
Write-Host ""

# Add secrets
Write-Host "Step 2: Adding secrets from publish profiles" -ForegroundColor Yellow
$apps = @("api","hotel","school","jobs","directory","lms","marketplace","food","news","charity","pos")
$successCount = 0

foreach ($app in $apps) {
    $profilePath = "publish-profiles\infinityloop-$app.xml"
    $secretName = "AZURE_WEBAPP_PUBLISH_PROFILE_$($app.ToUpper())"
    
    if (Test-Path $profilePath) {
        Write-Host "  Adding: $secretName..." -ForegroundColor Gray
        gh secret set $secretName --body-file $profilePath --repo bhardwajaditya113/company_website 2>&1 | Out-Null
        if ($LASTEXITCODE -eq 0) {
            Write-Host "    ✅ $secretName" -ForegroundColor Green
            $successCount++
        }
    }
}

Write-Host ""
Write-Host "✅ $successCount secrets added!" -ForegroundColor Green
Write-Host ""
Write-Host "Now you can:" -ForegroundColor Cyan
Write-Host "  1. Edit code locally" -ForegroundColor White
Write-Host "  2. git add . && git commit -m 'update' && git push" -ForegroundColor White
Write-Host "  3. GitHub Actions deploys automatically!" -ForegroundColor Green
Write-Host ""
