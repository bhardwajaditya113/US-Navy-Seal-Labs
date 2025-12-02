# Create all 11 databases for Laravel apps
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$databases = @(
    "company_backend",
    "directory_listing", 
    "hotel_booking",
    "job_portal",
    "lms_marketplace",
    "digital_marketplace",
    "food_marketplace",
    "news_portal",
    "charity_website",
    "pos_system",
    "school_erp"
)

Write-Host "`n=== CREATING DATABASES ===" -ForegroundColor Cyan
Write-Host "MySQL Server: infinityloop-mysql.mysql.database.azure.com`n"

$successful = 0
$failed = 0

foreach ($db in $databases) {
    Write-Host "[$($databases.IndexOf($db) + 1)/11] Creating database: $db" -NoNewline
    
    $result = & $AZ_PATH mysql flexible-server db create `
        --resource-group infinityloop-prod `
        --server-name infinityloop-mysql `
        --database-name $db 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host " ✅ Done" -ForegroundColor Green
        $successful++
    } else {
        Write-Host " ❌ Failed" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`n=== SUMMARY ===" -ForegroundColor Cyan
Write-Host "Total: $($databases.Count)"
Write-Host "Successful: $successful" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor $(if($failed -gt 0){"Red"}else{"Green"})
