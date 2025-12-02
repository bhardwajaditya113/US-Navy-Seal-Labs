# Open Kudu Console for All Apps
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

Write-Host "`n=== KUDU CONSOLE LINKS ===" -ForegroundColor Cyan
Write-Host "Opening SSH consoles for database migrations`n"

Write-Host "After each console opens, run these commands:" -ForegroundColor Yellow
Write-Host "  cd /home/site/wwwroot" -ForegroundColor Green
Write-Host "  php artisan migrate --force`n" -ForegroundColor Green

$choice = Read-Host "Open all consoles now? (y/n)"

if ($choice -eq 'y') {
    foreach ($app in $apps) {
        $url = "https://$app.scm.azurewebsites.net/newui/webssh"
        Write-Host "[$($apps.IndexOf($app) + 1)/11] Opening: $app" -ForegroundColor Cyan
        Start-Process $url
        Start-Sleep -Seconds 1
    }
    Write-Host "`n✅ All Kudu consoles opened!" -ForegroundColor Green
} else {
    Write-Host "`nKudu Console URLs:" -ForegroundColor Cyan
    foreach ($app in $apps) {
        Write-Host "  https://$app.scm.azurewebsites.net/newui/webssh" -ForegroundColor Yellow
    }
}

Write-Host "`n📝 Migration Commands:" -ForegroundColor Cyan
Write-Host @"
After deployment completes, run in each console:

cd /home/site/wwwroot
php artisan migrate --force
php artisan db:seed --force    # (if you have seeders)

Verify:
php artisan migrate:status

"@ -ForegroundColor Gray
