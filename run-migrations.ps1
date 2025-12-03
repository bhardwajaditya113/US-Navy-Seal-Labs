# Run Database Migrations for All Laravel Apps
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$apps = @(
    @{Name="infinityloop-api"; DB="company_backend"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-directory"; DB="directory_listing"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-hotel"; DB="hotel_booking"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-jobs"; DB="job_portal"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-lms"; DB="lms_marketplace"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-marketplace"; DB="digital_marketplace"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-food"; DB="food_marketplace"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-news"; DB="news_portal"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-charity"; DB="charity_website"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-pos"; DB="pos_system"; Path="/home/site/wwwroot"},
    @{Name="infinityloop-school"; DB="school_erp"; Path="/home/site/wwwroot"}
)

Write-Host "`n=== RUNNING DATABASE MIGRATIONS ===" -ForegroundColor Cyan
Write-Host "MySQL Server: infinityloop-mysql.mysql.database.azure.com`n"

$successful = 0
$failed = 0
$skipped = 0

foreach ($app in $apps) {
    Write-Host "[$($apps.IndexOf($app) + 1)/11] $($app.Name)" -ForegroundColor Yellow
    Write-Host "  Database: $($app.DB)" -ForegroundColor Gray
    
    # Get Kudu credentials
    Write-Host "  [1/3] Getting credentials..." -NoNewline
    $creds = & $AZ_PATH webapp deployment list-publishing-profiles `
        --name $app.Name `
        --resource-group infinityloop-prod `
        --query "[?publishMethod=='MSDeploy'].[userName,userPWD]" -o tsv 2>&1
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host " Failed" -ForegroundColor Red
        $failed++
        continue
    }
    
    $username, $password = $creds -split "`t"
    Write-Host " Done" -ForegroundColor Green
    
    # Check if artisan exists
    Write-Host "  [2/3] Checking deployment..." -NoNewline
    $kuduUrl = "https://$($app.Name).scm.azurewebsites.net"
    $base64Auth = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("${username}:${password}"))
    $headers = @{Authorization = "Basic $base64Auth"}
    
    try {
        $checkUrl = "$kuduUrl/api/vfs/site/wwwroot/artisan"
        $response = Invoke-WebRequest -Uri $checkUrl -Headers $headers -Method HEAD -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop
        Write-Host " Ready" -ForegroundColor Green
    } catch {
        if ($_.Exception.Response.StatusCode -eq 404) {
            Write-Host " No code deployed yet" -ForegroundColor Yellow
            $skipped++
            continue
        } else {
            Write-Host " Error" -ForegroundColor Red
            $failed++
            continue
        }
    }
    
    # Run migration via Kudu command API
    Write-Host "  [3/3] Running migrations..." -NoNewline
    
    $commandUrl = "$kuduUrl/api/command"
    $command = @{
        command = "cd /home/site/wwwroot && php artisan migrate --force"
        dir = "/home/site/wwwroot"
    } | ConvertTo-Json
    
    try {
        $result = Invoke-RestMethod -Uri $commandUrl -Headers $headers -Method POST -Body $command -ContentType "application/json" -TimeoutSec 60 -ErrorAction Stop
        
        if ($result.ExitCode -eq 0) {
            Write-Host " Success" -ForegroundColor Green
            $successful++
            if ($result.Output) {
                Write-Host "    Output: $($result.Output.Substring(0, [Math]::Min(100, $result.Output.Length)))" -ForegroundColor Gray
            }
        } else {
            Write-Host " Failed (Exit: $($result.ExitCode))" -ForegroundColor Red
            $failed++
            if ($result.Error) {
                Write-Host "    Error: $($result.Error)" -ForegroundColor Red
            }
        }
    } catch {
        Write-Host " Error: $($_.Exception.Message)" -ForegroundColor Red
        $failed++
    }
    
    Write-Host ""
}

Write-Host "=== SUMMARY ===" -ForegroundColor Cyan
Write-Host "Total Apps: $($apps.Count)"
Write-Host "Successful: $successful" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor $(if($failed -gt 0){"Red"}else{"Green"})
Write-Host "Skipped (no code): $skipped" -ForegroundColor Yellow

if ($skipped -gt 0) {
    Write-Host "`nNote: Some apps haven't been deployed yet." -ForegroundColor Yellow
    Write-Host "Wait for GitHub Actions to complete, then run this script again." -ForegroundColor Yellow
    Write-Host "Check: https://github.com/bhardwajaditya113/company_website/actions" -ForegroundColor Cyan
}

if ($successful -gt 0) {
    Write-Host "`nMigrations completed! Test your apps:" -ForegroundColor Green
    Write-Host ".\test-all-apps.ps1" -ForegroundColor Cyan
}
