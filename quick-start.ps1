# Quick Start - GitHub Actions Deployment

Write-Host "`n===============================================================" -ForegroundColor Cyan
Write-Host "   GITHUB ACTIONS CI/CD - QUICK START" -ForegroundColor Green
Write-Host "   Deploy 11 Laravel Apps Automatically" -ForegroundColor Green
Write-Host "===============================================================`n" -ForegroundColor Cyan

Write-Host "[COMPLETED AUTOMATICALLY]" -ForegroundColor Green
Write-Host "  + MySQL Server created in Southeast Asia" -ForegroundColor Gray
Write-Host "  + 11 databases created" -ForegroundColor Gray
Write-Host "  + 11 GitHub Actions workflow files generated" -ForegroundColor Gray
Write-Host "  + 11 Azure publish profiles downloaded" -ForegroundColor Gray

Write-Host "`nYOUR NEXT STEPS (5 minutes):" -ForegroundColor Yellow

Write-Host "`n[STEP 1] CREATE GITHUB REPOSITORY" -ForegroundColor Cyan
Write-Host "   Go to: https://github.com/new" -ForegroundColor White
Write-Host "   Repository name: company_website" -ForegroundColor Gray
Write-Host "   Owner: infinty-loop" -ForegroundColor Gray

Write-Host "`n[STEP 2] ADD GITHUB SECRETS" -ForegroundColor Cyan
Write-Host "   Go to: https://github.com/infinty-loop/company_website/settings/secrets/actions" -ForegroundColor White
Write-Host "   Add 14 secrets (3 database + 11 publish profiles)" -ForegroundColor Gray
Write-Host "   Publish profiles are in: publish-profiles folder" -ForegroundColor Yellow

Write-Host "`n[STEP 3] INITIALIZE GIT & PUSH" -ForegroundColor Cyan
Write-Host "   git init" -ForegroundColor Gray
Write-Host "   git add ." -ForegroundColor Gray
Write-Host "   git commit -m 'Initial commit with CI/CD'" -ForegroundColor Gray
Write-Host "   git remote add origin https://github.com/infinty-loop/company_website.git" -ForegroundColor Gray
Write-Host "   git push -u origin main" -ForegroundColor Gray

Write-Host "`n[STEP 4] WATCH DEPLOYMENTS" -ForegroundColor Cyan
Write-Host "   https://github.com/infinty-loop/company_website/actions" -ForegroundColor White

Write-Host "`n[STEP 5] RUN MIGRATIONS" -ForegroundColor Cyan
Write-Host "   Run: .\open-kudu-consoles.ps1" -ForegroundColor White

Write-Host "`n===============================================================" -ForegroundColor Cyan
Write-Host "Read GITHUB-ACTIONS-SETUP.md for detailed instructions" -ForegroundColor Yellow
Write-Host "===============================================================`n" -ForegroundColor Cyan
