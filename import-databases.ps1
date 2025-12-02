# Import all databases to Azure MySQL
param(
    [string]$MySQLServer = "infinityloop-mysql.mysql.database.azure.com",
    [string]$AdminUser = "adminuser",
    [string]$AdminPassword = "InfinityLoop2025!",
    [string]$WorkspacePath = "C:\Users\dell\Desktop\azure"
)

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Database Import to Azure MySQL" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Check if mysql client is installed
Write-Host "`nChecking MySQL client..." -NoNewline
$mysqlPath = "C:\xampp\mysql\bin\mysql.exe"
if (-not (Test-Path $mysqlPath)) {
    Write-Host " NOT FOUND" -ForegroundColor Red
    Write-Host "Please install MySQL client or ensure XAMPP is installed at C:\xampp" -ForegroundColor Yellow
    exit 1
}
Write-Host " Found!" -ForegroundColor Green

# Database mappings
$databases = @(
    @{
        Name = "company_backend"
        SQLFile = "company_website\company_website\Project\backend\website.sql"
        App = "infinityloop-api"
    },
    @{
        Name = "directory_listing"
        SQLFile = "directory_listing_website\database.sql"
        App = "infinityloop-directory"
    },
    @{
        Name = "hotel_booking"
        SQLFile = "hotel_booking_reservation_system\hotel\hotel.sql"
        App = "infinityloop-hotel"
    },
    @{
        Name = "job_portal"
        SQLFile = "job_portal\database.sql"
        App = "infinityloop-jobs"
    },
    @{
        Name = "lms_marketplace"
        SQLFile = "lms_marketplace\source_code\database\database.sql"
        App = "infinityloop-lms"
    },
    @{
        Name = "digital_marketplace"
        SQLFile = "multi_vendor_digital_marketplace\database.sql"
        App = "infinityloop-marketplace"
    },
    @{
        Name = "food_marketplace"
        SQLFile = "multi_vendor_food_marketplace\Food_Marketplace\food.sql"
        App = "infinityloop-food"
    },
    @{
        Name = "news_portal"
        SQLFile = "news_portal\database.sql"
        App = "infinityloop-news"
    },
    @{
        Name = "charity_website"
        SQLFile = "non_profit_charity_website\charity_project.sql"
        App = "infinityloop-charity"
    },
    @{
        Name = "pos_system"
        SQLFile = "pos_system\POS System\pos.sql"
        App = "infinityloop-pos"
    },
    @{
        Name = "school_erp"
        SQLFile = "school_erp\ERPschool\school\sql_file\school.sql"
        App = "infinityloop-school"
    }
)

$successCount = 0
$failCount = 0

foreach ($db in $databases) {
    Write-Host "`n[$($databases.IndexOf($db) + 1)/11] Importing $($db.Name)..." -ForegroundColor Yellow
    
    $sqlFilePath = Join-Path $WorkspacePath $db.SQLFile
    
    if (-not (Test-Path $sqlFilePath)) {
        Write-Host "  SQL file not found: $sqlFilePath" -ForegroundColor Red
        $failCount++
        continue
    }
    
    Write-Host "  SQL File: $($db.SQLFile)" -ForegroundColor Gray
    Write-Host "  Importing to database: $($db.Name)" -ForegroundColor Gray
    
    try {
        # Import database using mysql command
        $result = & $mysqlPath --host=$MySQLServer --user=$AdminUser --password=$AdminPassword --ssl-mode=REQUIRED $db.Name -e "source $sqlFilePath" 2>&1
        
        if ($LASTEXITCODE -eq 0 -or $result -notmatch "ERROR") {
            Write-Host "  Import successful!" -ForegroundColor Green
            $successCount++
        } else {
            Write-Host "  Import failed: $result" -ForegroundColor Red
            $failCount++
        }
    }
    catch {
        Write-Host "  ERROR: $($_.Exception.Message)" -ForegroundColor Red
        $failCount++
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "Database Import Summary" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "Successful: $successCount" -ForegroundColor Green
Write-Host "Failed: $failCount" -ForegroundColor Red
Write-Host "Total: $($databases.Count)" -ForegroundColor White
Write-Host "========================================" -ForegroundColor Cyan

if ($successCount -gt 0) {
    Write-Host "`nNext Steps:" -ForegroundColor Yellow
    Write-Host "1. Run Laravel migrations on each app" -ForegroundColor White
    Write-Host "2. Clear Laravel caches" -ForegroundColor White
    Write-Host "3. Test applications" -ForegroundColor White
}
