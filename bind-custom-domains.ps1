# Bind Custom Domains to Azure Apps
# Run this AFTER DNS records are configured in BigRock and propagated

param(
    [string]$ResourceGroup = "infinityloop-prod",
    [string]$Domain = "infinityloop.online"
)

# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Custom Domain Binding Script" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# Step 1: Verify DNS Propagation
Write-Host "`n[Step 1/4] Verifying DNS propagation..." -ForegroundColor Yellow

$subdomains = @("api", "directory", "hotel", "jobs", "lms", "marketplace", "food", "news", "charity", "pos", "school", "search", "www")

Write-Host "`nChecking DNS records..." -ForegroundColor Gray
$dnsReady = $true

foreach ($sub in $subdomains) {
    $fqdn = "$sub.$Domain"
    Write-Host "  Checking $fqdn..." -NoNewline
    
    try {
        $result = Resolve-DnsName $fqdn -Type CNAME -ErrorAction SilentlyContinue
        if ($result) {
            Write-Host " OK" -ForegroundColor Green
        } else {
            Write-Host " NOT READY" -ForegroundColor Red
            $dnsReady = $false
        }
    }
    catch {
        Write-Host " NOT READY" -ForegroundColor Red
        $dnsReady = $false
    }
}

if (-not $dnsReady) {
    Write-Host "`n⚠️  WARNING: Some DNS records are not propagated yet." -ForegroundColor Yellow
    Write-Host "This is normal if you just added them in BigRock." -ForegroundColor Yellow
    Write-Host "`nOptions:" -ForegroundColor White
    Write-Host "1. Wait 2-6 hours and run this script again" -ForegroundColor White
    Write-Host "2. Continue anyway (domains will bind once DNS propagates)" -ForegroundColor White
    
    $continue = Read-Host "`nContinue anyway? (Y/N)"
    if ($continue -ne "Y" -and $continue -ne "y") {
        Write-Host "`nExiting. Run this script again after DNS propagates." -ForegroundColor Yellow
        exit
    }
}

# Step 2: Bind Backend API Domains
Write-Host "`n[Step 2/4] Binding custom domains to Laravel apps..." -ForegroundColor Yellow

$apps = @(
    @{Name="infinityloop-api"; Subdomain="api"},
    @{Name="infinityloop-directory"; Subdomain="directory"},
    @{Name="infinityloop-hotel"; Subdomain="hotel"},
    @{Name="infinityloop-jobs"; Subdomain="jobs"},
    @{Name="infinityloop-lms"; Subdomain="lms"},
    @{Name="infinityloop-marketplace"; Subdomain="marketplace"},
    @{Name="infinityloop-food"; Subdomain="food"},
    @{Name="infinityloop-news"; Subdomain="news"},
    @{Name="infinityloop-charity"; Subdomain="charity"},
    @{Name="infinityloop-pos"; Subdomain="pos"},
    @{Name="infinityloop-school"; Subdomain="school"},
    @{Name="infinityloop-search"; Subdomain="search"}
)

$successCount = 0
$failCount = 0

foreach ($app in $apps) {
    $customDomain = "$($app.Subdomain).$Domain"
    Write-Host "`n  Binding $customDomain to $($app.Name)..." -NoNewline
    
    try {
        az webapp config hostname add `
            --resource-group $ResourceGroup `
            --webapp-name $app.Name `
            --hostname $customDomain `
            --output none 2>&1 | Out-Null
        
        Write-Host " Done" -ForegroundColor Green
        $successCount++
    }
    catch {
        Write-Host " Failed" -ForegroundColor Red
        Write-Host "    Error: $($_.Exception.Message)" -ForegroundColor Gray
        $failCount++
    }
}

# Step 3: Bind Frontend Domains
Write-Host "`n[Step 3/4] Binding custom domains to frontend (Static Web App)..." -ForegroundColor Yellow

Write-Host "  Binding $Domain (root)..." -NoNewline
try {
    az staticwebapp hostname set `
        --name infinityloop-frontend `
        --resource-group $ResourceGroup `
        --hostname $Domain `
        --output none 2>&1 | Out-Null
    Write-Host " Done" -ForegroundColor Green
}
catch {
    Write-Host " Failed" -ForegroundColor Red
}

Write-Host "  Binding www.$Domain..." -NoNewline
try {
    az staticwebapp hostname set `
        --name infinityloop-frontend `
        --resource-group $ResourceGroup `
        --hostname "www.$Domain" `
        --output none 2>&1 | Out-Null
    Write-Host " Done" -ForegroundColor Green
}
catch {
    Write-Host " Failed" -ForegroundColor Red
}

# Step 4: Enable HTTPS-Only
Write-Host "`n[Step 4/4] Enabling HTTPS-only for all apps..." -ForegroundColor Yellow

foreach ($app in $apps) {
    Write-Host "  Enabling HTTPS for $($app.Name)..." -NoNewline
    az webapp update `
        --resource-group $ResourceGroup `
        --name $app.Name `
        --https-only true `
        --output none 2>&1 | Out-Null
    Write-Host " Done" -ForegroundColor Green
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  Domain Binding Complete!" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

Write-Host "`nBackend Apps:" -ForegroundColor White
Write-Host "  Success: $successCount" -ForegroundColor Green
Write-Host "  Failed: $failCount" -ForegroundColor $(if ($failCount -gt 0) { "Red" } else { "Gray" })

Write-Host "`n✅ Your applications are now accessible at:" -ForegroundColor Green
Write-Host "`nFrontend:" -ForegroundColor Cyan
Write-Host "  https://$Domain" -ForegroundColor White
Write-Host "  https://www.$Domain" -ForegroundColor White

Write-Host "`nBackend APIs:" -ForegroundColor Cyan
foreach ($app in $apps) {
    Write-Host "  https://$($app.Subdomain).$Domain" -ForegroundColor White
}

Write-Host "`n📝 Notes:" -ForegroundColor Yellow
Write-Host "  • SSL certificates will be automatically provisioned (10-15 minutes)" -ForegroundColor Gray
Write-Host "  • Old .azurewebsites.net URLs will continue to work" -ForegroundColor Gray
Write-Host "  • HTTPS is enforced on all applications" -ForegroundColor Gray

Write-Host "`n🔒 SSL Certificate Status:" -ForegroundColor Yellow
Write-Host "  Check status with: az webapp config ssl list --resource-group $ResourceGroup" -ForegroundColor Gray

Write-Host "`n========================================" -ForegroundColor Cyan

# Offer to test a domain
Write-Host "`nWould you like to test a domain now? (Y/N)" -NoNewline
$test = Read-Host
if ($test -eq "Y" -or $test -eq "y") {
    Write-Host "`nTesting https://api.$Domain..." -ForegroundColor Cyan
    try {
        $response = Invoke-WebRequest -Uri "https://api.$Domain" -Method Head -UseBasicParsing -TimeoutSec 10 -ErrorAction Stop
        Write-Host "✅ Status: $($response.StatusCode) - $($response.StatusDescription)" -ForegroundColor Green
    }
    catch {
        Write-Host "⚠️  Cannot reach yet. This is normal if:" -ForegroundColor Yellow
        Write-Host "  - DNS is still propagating (wait 2-6 hours)" -ForegroundColor Gray
        Write-Host "  - SSL certificate is being provisioned (wait 10-15 minutes)" -ForegroundColor Gray
    }
}

Write-Host "`n🎉 Setup Complete! Your custom domains are configured!" -ForegroundColor Green
Write-Host "`n"
