# Run Laravel migrations and clear caches for all apps
param(
    [string]$ResourceGroup = "infinityloop-prod"
)

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Laravel App Configuration" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

$apps = @(
    "infinityloop-api",
    "infinityloop-directory",
    "infinityloop-hotel",
    "infinityloop-jobs",
    "infinityloop-lms",
    "infinityloop-marketplace",
    "infinityloop-food",
    "infinityloop-news",
    "infinityloop-charity",
    "infinityloop-pos",
    "infinityloop-school"
)

$count = 0
foreach ($app in $apps) {
    $count++
    Write-Host "`n[$count/11] Configuring $app..." -ForegroundColor Yellow
    
    # Clear caches
    Write-Host "  Clearing caches..." -NoNewline
    az webapp ssh --resource-group $ResourceGroup --name $app --command "cd /home/site/wwwroot; php artisan config:clear; php artisan cache:clear; php artisan view:clear; php artisan route:clear" --timeout 30 2>$null | Out-Null
    Write-Host " Done" -ForegroundColor Green
    
    # Run migrations (if needed)
    Write-Host "  Running migrations..." -NoNewline
    az webapp ssh --resource-group $ResourceGroup --name $app --command "cd /home/site/wwwroot; php artisan migrate --force" --timeout 30 2>$null | Out-Null
    Write-Host " Done" -ForegroundColor Green
    
    # Restart app
    Write-Host "  Restarting app..." -NoNewline
    az webapp restart --resource-group $ResourceGroup --name $app --output none
    Write-Host " Done" -ForegroundColor Green
    
    Write-Host "  URL: https://$app.azurewebsites.net" -ForegroundColor Gray
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Configuration Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "`nAll $count apps configured and restarted" -ForegroundColor White
Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "1. Test each application URL" -ForegroundColor White
Write-Host "2. Configure DNS records at domain registrar" -ForegroundColor White
Write-Host "3. Bind custom domains in Azure" -ForegroundColor White
Write-Host "4. Enable HTTPS-only for all apps" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan
