# ============================================
# Domain and SSL Configuration Script
# Configures custom domains and SSL certificates
# ============================================

param(
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroup = "infinityloop-prod",
    
    [Parameter(Mandatory=$false)]
    [string]$Domain = "infinityloop.online"
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  CONFIGURING DOMAINS & SSL" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

# Load configuration
if (Test-Path "azure-config.json") {
    $config = Get-Content "azure-config.json" | ConvertFrom-Json
    $apps = $config.Apps
} else {
    Write-Host "Error: azure-config.json not found. Run 2-deploy-infrastructure.ps1 first." -ForegroundColor Red
    exit 1
}

# Configure custom domains for each app
Write-Host "Configuring custom domains..." -ForegroundColor Yellow
$appCount = 0
foreach ($app in $apps) {
    $appCount++
    $subdomain = $app.subdomain
    $customDomain = "$subdomain.$Domain"
    
    Write-Host "`n[$appCount/$($apps.Count)] $($app.name) → $customDomain" -ForegroundColor Cyan
    
    # Add custom domain
    Write-Host "  Adding custom domain..." -NoNewline
    try {
        az webapp config hostname add `
            --webapp-name $app.name `
            --resource-group $ResourceGroup `
            --hostname $customDomain `
            --output none 2>$null
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " ✓" -ForegroundColor Green
        } else {
            Write-Host " (may already exist)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host " (error - check manually)" -ForegroundColor Red
    }
    
    # Enable managed certificate (FREE SSL)
    Write-Host "  Enabling managed certificate..." -NoNewline
    try {
        az webapp config ssl bind `
            --name $app.name `
            --resource-group $ResourceGroup `
            --certificate-type AppServiceManaged `
            --hostname $customDomain `
            --ssl-type SNI `
            --output none 2>$null
        
        if ($LASTEXITCODE -eq 0) {
            Write-Host " ✓" -ForegroundColor Green
        } else {
            Write-Host " (may need to wait for DNS verification)" -ForegroundColor Yellow
        }
    } catch {
        Write-Host " (will auto-provision after DNS verification)" -ForegroundColor Yellow
    }
}

# Configure main domain for Static Web App (if exists)
Write-Host "`nConfiguring main domain: $Domain" -ForegroundColor Cyan
Write-Host "  ⚠ Static Web App domain must be configured via Azure Portal" -ForegroundColor Yellow
Write-Host "  Steps:" -ForegroundColor White
Write-Host "    1. Go to Azure Portal → Static Web App → infinityloop-frontend" -ForegroundColor White
Write-Host "    2. Click 'Custom domains'" -ForegroundColor White
Write-Host "    3. Add domain: $Domain" -ForegroundColor White
Write-Host "    4. Follow DNS verification steps" -ForegroundColor White

# Generate DNS records
Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  DNS CONFIGURATION REQUIRED" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

Write-Host "Add these DNS records in your domain provider (BigRock, etc.):`n" -ForegroundColor Cyan

# Get Static Web App default domain (if exists)
Write-Host "For Main Domain ($Domain):" -ForegroundColor Yellow
Write-Host "  Type: A or CNAME" -ForegroundColor White
Write-Host "  Host: @ or $Domain" -ForegroundColor White
Write-Host "  Points to: [Static Web App default domain - check Azure Portal]" -ForegroundColor White
Write-Host "  OR use CNAME to: infinityloop-frontend.azurestaticapps.net" -ForegroundColor White

Write-Host "`nFor Subdomains:" -ForegroundColor Yellow
foreach ($app in $apps) {
    $subdomain = $app.subdomain
    $azureUrl = "$($app.name).azurewebsites.net"
    Write-Host "  Type: CNAME" -ForegroundColor White
    Write-Host "  Host: $subdomain" -ForegroundColor White
    Write-Host "  Points to: $azureUrl" -ForegroundColor White
    Write-Host ""
}

Write-Host "`nAfter adding DNS records:" -ForegroundColor Cyan
Write-Host "1. Wait 5-60 minutes for DNS propagation" -ForegroundColor White
Write-Host "2. SSL certificates will auto-provision (may take 24-48 hours)" -ForegroundColor White
Write-Host "3. Verify domains in Azure Portal → Web App → Custom domains" -ForegroundColor White
Write-Host "`n"

# Save DNS configuration
$dnsConfig = @{
    MainDomain = $Domain
    Records = @(
        @{
            Type = "A/CNAME"
            Host = "@"
            Target = "infinityloop-frontend.azurestaticapps.net"
            Note = "Main website (Static Web App)"
        }
    )
}

foreach ($app in $apps) {
    $dnsConfig.Records += @{
        Type = "CNAME"
        Host = $app.subdomain
        Target = "$($app.name).azurewebsites.net"
        Note = $app.name
    }
}

$dnsConfig | ConvertTo-Json -Depth 10 | Out-File -FilePath "dns-config.json" -Encoding UTF8
Write-Host "DNS configuration saved to: dns-config.json" -ForegroundColor Green

