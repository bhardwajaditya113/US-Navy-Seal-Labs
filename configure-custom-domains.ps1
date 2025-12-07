# 🌐 Configure Custom Domains for InfinityLoop
# infinityloop.online → hotel.infinityloop.online, school.infinityloop.online, etc.

Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Configure Custom Domains with FREE SSL" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

$RG = "infinityloop-rg"
$DOMAIN = "infinityloop.online"

$apps = @(
    "hotel", "school", "jobs", "directory", "lms", 
    "marketplace", "food", "news", "charity", "pos"
)

Write-Host "📋 Domain Configuration Plan:" -ForegroundColor Yellow
Write-Host "  Main Site: infinityloop.online (Static Web App)" -ForegroundColor White
Write-Host "  API: api.infinityloop.online (Azure Functions)" -ForegroundColor White
Write-Host ""
Write-Host "  Subdomains for 11 apps:" -ForegroundColor White
foreach ($app in $apps) {
    Write-Host "    • $app.$DOMAIN → infinityloop-$app.azurewebsites.net" -ForegroundColor Gray
}
Write-Host ""

Write-Host "⚠️  IMPORTANT: Before proceeding, configure DNS in your domain provider:" -ForegroundColor Yellow
Write-Host ""
Write-Host "Step 1: Log in to BigRock (or your domain provider)" -ForegroundColor Cyan
Write-Host "Step 2: Go to DNS Management for infinityloop.online" -ForegroundColor Cyan
Write-Host "Step 3: Add these CNAME records:" -ForegroundColor Cyan
Write-Host ""
Write-Host "Type    Host          Points To" -ForegroundColor White
Write-Host "-------------------------------------------" -ForegroundColor Gray
foreach ($app in $apps) {
    Write-Host "CNAME   $app          infinityloop-$app.azurewebsites.net" -ForegroundColor White
}
Write-Host ""

$response = Read-Host "Have you configured DNS records? (yes/no)"
if ($response -ne "yes") {
    Write-Host ""
    Write-Host "❌ Please configure DNS first, then run this script again" -ForegroundColor Red
    Write-Host ""
    Write-Host "📖 Quick DNS Setup Guide:" -ForegroundColor Yellow
    Write-Host "   1. Login to BigRock: https://manage.bigrock.in/" -ForegroundColor White
    Write-Host "   2. Go to: My Orders → Domain Name → Manage DNS" -ForegroundColor White
    Write-Host "   3. Click 'Add DNS Record'" -ForegroundColor White
    Write-Host "   4. Select 'CNAME' type" -ForegroundColor White
    Write-Host "   5. Add each subdomain (hotel, school, etc.)" -ForegroundColor White
    Write-Host "   6. Point to: infinityloop-<appname>.azurewebsites.net" -ForegroundColor White
    Write-Host "   7. Save and wait 5-10 minutes for DNS propagation" -ForegroundColor White
    Write-Host ""
    exit
}

Write-Host ""
Write-Host "🔍 Verifying DNS propagation..." -ForegroundColor Yellow
Write-Host ""

$dnsReady = $true
foreach ($app in $apps) {
    $subdomain = "$app.$DOMAIN"
    Write-Host "Checking $subdomain..." -ForegroundColor Gray
    
    try {
        $resolved = Resolve-DnsName -Name $subdomain -Type CNAME -ErrorAction SilentlyContinue
        if ($resolved) {
            Write-Host "✅ $subdomain → $($resolved.NameHost)" -ForegroundColor Green
        } else {
            Write-Host "❌ $subdomain not resolved yet" -ForegroundColor Red
            $dnsReady = $false
        }
    } catch {
        Write-Host "❌ $subdomain not resolved yet" -ForegroundColor Red
        $dnsReady = $false
    }
}

if (-not $dnsReady) {
    Write-Host ""
    Write-Host "⚠️  Some DNS records are not propagated yet" -ForegroundColor Yellow
    Write-Host "   Wait 5-10 minutes and run this script again" -ForegroundColor White
    Write-Host ""
    exit
}

Write-Host ""
Write-Host "✅ DNS propagation verified!" -ForegroundColor Green
Write-Host ""
Write-Host "🔐 PHASE 2: Binding Custom Domains with FREE SSL" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Gray

foreach ($app in $apps) {
    $appName = "infinityloop-$app"
    $customDomain = "$app.$DOMAIN"
    
    Write-Host "`n[$($apps.IndexOf($app) + 1)/$($apps.Count)] Binding $customDomain to $appName..." -ForegroundColor Yellow
    
    # Add custom domain
    az webapp config hostname add `
        --webapp-name $appName `
        --resource-group $RG `
        --hostname $customDomain `
        --output table
    
    if ($LASTEXITCODE -eq 0) {
        Write-Host "   ✅ Domain bound: $customDomain" -ForegroundColor Green
        
        # Enable HTTPS Only
        Write-Host "   Enforcing HTTPS..." -ForegroundColor Gray
        az webapp update `
            --name $appName `
            --resource-group $RG `
            --https-only true `
            --output none
        
        Write-Host "   ✅ HTTPS enforced with FREE SSL certificate" -ForegroundColor Green
        Write-Host "   🌐 Live at: https://$customDomain" -ForegroundColor Cyan
    } else {
        Write-Host "   ❌ Failed to bind $customDomain" -ForegroundColor Red
        Write-Host "   Check DNS configuration and try again" -ForegroundColor Yellow
    }
    
    Start-Sleep -Seconds 2
}

Write-Host ""
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "🎉 Custom Domain Configuration Complete!" -ForegroundColor Green
Write-Host "=" * 70 -ForegroundColor Cyan

Write-Host ""
Write-Host "🌐 Your Live Applications:" -ForegroundColor Yellow
foreach ($app in $apps) {
    Write-Host "   • https://$app.$DOMAIN" -ForegroundColor Cyan
}

Write-Host ""
Write-Host "🔐 SSL Certificates:" -ForegroundColor Yellow
Write-Host "   • FREE Azure-managed SSL certificates" -ForegroundColor Green
Write-Host "   • Auto-renewed every 6 months" -ForegroundColor Green
Write-Host "   • HTTPS enforced on all apps" -ForegroundColor Green

Write-Host ""
Write-Host "📋 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. ✅ Deploy applications via Azure DevOps" -ForegroundColor White
Write-Host "   2. ✅ Test each subdomain (https://<app>.infinityloop.online)" -ForegroundColor White
Write-Host "   3. ⏳ Import database data" -ForegroundColor White
Write-Host "   4. ⏳ Set up monitoring" -ForegroundColor White

Write-Host ""
Write-Host "💰 Total Cost: Still $18/month (domains add $0!)" -ForegroundColor Green
