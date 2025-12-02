# Add all DNS CNAME records for custom domains
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$records = @(
    @{Subdomain="api"; Target="infinityloop-api.azurewebsites.net"},
    @{Subdomain="directory"; Target="infinityloop-directory.azurewebsites.net"},
    @{Subdomain="hotel"; Target="infinityloop-hotel.azurewebsites.net"},
    @{Subdomain="jobs"; Target="infinityloop-jobs.azurewebsites.net"},
    @{Subdomain="lms"; Target="infinityloop-lms.azurewebsites.net"},
    @{Subdomain="marketplace"; Target="infinityloop-marketplace.azurewebsites.net"},
    @{Subdomain="food"; Target="infinityloop-food.azurewebsites.net"},
    @{Subdomain="news"; Target="infinityloop-news.azurewebsites.net"},
    @{Subdomain="charity"; Target="infinityloop-charity.azurewebsites.net"},
    @{Subdomain="pos"; Target="infinityloop-pos.azurewebsites.net"},
    @{Subdomain="school"; Target="infinityloop-school.azurewebsites.net"},
    @{Subdomain="www"; Target="infinityloop-frontend.azurestaticapps.net"}
)

Write-Host "`n=== CONFIGURING DNS RECORDS ===" -ForegroundColor Cyan
Write-Host "Domain: infinityloop.online"
Write-Host "DNS Zone: Azure DNS`n"

$successful = 0
$failed = 0

foreach ($record in $records) {
    Write-Host "[$($records.IndexOf($record) + 1)/12] Creating: $($record.Subdomain).infinityloop.online -> $($record.Target)" -NoNewline
    
    $result = & $AZ_PATH network dns record-set cname set-record `
        --resource-group infinityloop-prod `
        --zone-name infinityloop.online `
        --record-set-name $record.Subdomain `
        --cname $record.Target 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host " ✅" -ForegroundColor Green
        $successful++
    } else {
        Write-Host " ❌" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`n=== SUMMARY ===" -ForegroundColor Cyan
Write-Host "Total Records: $($records.Count)"
Write-Host "Successful: $successful" -ForegroundColor Green
Write-Host "Failed: $failed" -ForegroundColor $(if($failed -gt 0){"Red"}else{"Green"})

if ($successful -gt 0) {
    Write-Host "`nAzure DNS Nameservers (update at BigRock):" -ForegroundColor Cyan
    $nsRecords = & $AZ_PATH network dns zone show `
        --resource-group infinityloop-prod `
        --name infinityloop.online `
        --query "nameServers" -o tsv 2>&1
    
    if ($LASTEXITCODE -eq 0) {
        $nsRecords | ForEach-Object { Write-Host "  - $_" -ForegroundColor Yellow }
        Write-Host "`nNext Steps:" -ForegroundColor Cyan
        Write-Host "1. Go to: https://www.bigrock.in"
        Write-Host "2. Login and go to domain management"
        Write-Host "3. Update nameservers to the Azure DNS servers above"
        Write-Host "4. Wait 2-4 hours for DNS propagation"
        Write-Host "5. Then bind custom domains to web apps"
    }
}
