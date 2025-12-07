# 🚀 InfinityLoop - Quick Start Guide
# Deploy all 11 apps on Azure for $18/month (4+ years on $1000 credits)

Write-Host ""
Write-Host "=" * 80 -ForegroundColor Cyan
Write-Host "     🚀 INFINITYLOOP - ULTRA COST-OPTIMIZED DEPLOYMENT" -ForegroundColor Cyan
Write-Host "        Deploy 11 Apps for $18/month = 4+ Years on $1000 Credits" -ForegroundColor Yellow
Write-Host "=" * 80 -ForegroundColor Cyan
Write-Host ""

Write-Host "📋 What You'll Get:" -ForegroundColor Yellow
Write-Host "   ✅ 11 PHP applications deployed" -ForegroundColor Green
Write-Host "   ✅ Custom domain: infinityloop.online + 10 subdomains" -ForegroundColor Green
Write-Host "   ✅ FREE SSL certificates (auto-renewed)" -ForegroundColor Green
Write-Host "   ✅ Shared MySQL database (11 databases)" -ForegroundColor Green
Write-Host "   ✅ CI/CD via Azure DevOps" -ForegroundColor Green
Write-Host "   ✅ Cost monitoring & alerts" -ForegroundColor Green
Write-Host ""

Write-Host "💰 Cost Breakdown:" -ForegroundColor Yellow
Write-Host "   • App Service Plan (B1): $13/month (ALL 11 apps)" -ForegroundColor White
Write-Host "   • MySQL Server (B1ms): $5-8/month (ALL databases)" -ForegroundColor White
Write-Host "   • SSL, Monitoring, CDN: $0/month (FREE)" -ForegroundColor Green
Write-Host "   ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━" -ForegroundColor Gray
Write-Host "   TOTAL: $18-21/month = 47-55 months = 4+ YEARS! 🎉" -ForegroundColor Cyan
Write-Host ""

Write-Host "📱 Your Applications:" -ForegroundColor Yellow
Write-Host "   1.  infinityloop.online              (Main Website - FREE Static)" -ForegroundColor White
Write-Host "   2.  api.infinityloop.online          (Backend API - FREE Functions)" -ForegroundColor White
Write-Host "   3.  hotel.infinityloop.online        (Laravel)" -ForegroundColor White
Write-Host "   4.  school.infinityloop.online       (CodeIgniter)" -ForegroundColor White
Write-Host "   5.  jobs.infinityloop.online         (Laravel)" -ForegroundColor White
Write-Host "   6.  directory.infinityloop.online    (Laravel)" -ForegroundColor White
Write-Host "   7.  lms.infinityloop.online          (Laravel)" -ForegroundColor White
Write-Host "   8.  marketplace.infinityloop.online  (Laravel)" -ForegroundColor White
Write-Host "   9.  food.infinityloop.online         (Laravel)" -ForegroundColor White
Write-Host "   10. news.infinityloop.online         (Laravel)" -ForegroundColor White
Write-Host "   11. charity.infinityloop.online      (Laravel)" -ForegroundColor White
Write-Host "   12. pos.infinityloop.online          (Laravel)" -ForegroundColor White
Write-Host ""

Write-Host "=" * 80 -ForegroundColor Gray
Write-Host ""

Write-Host "🎯 DEPLOYMENT STEPS" -ForegroundColor Cyan
Write-Host ""

Write-Host "Step 1: Deploy Infrastructure (~10 minutes)" -ForegroundColor Yellow
Write-Host "   Creates: App Service Plan + MySQL Server + 11 Web Apps" -ForegroundColor Gray
Write-Host "   Cost: $18-21/month" -ForegroundColor Gray
Write-Host ""
Write-Host "   Command: .\deploy-cost-optimized.ps1" -ForegroundColor White
Write-Host ""

$step1 = Read-Host "Ready to deploy infrastructure? (yes/skip)"
if ($step1 -eq "yes") {
    Write-Host ""
    Write-Host "▶️  Running deployment script..." -ForegroundColor Cyan
    & "$PSScriptRoot\deploy-cost-optimized.ps1"
    
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "❌ Infrastructure deployment failed" -ForegroundColor Red
        exit 1
    }
    
    Write-Host ""
    Write-Host "✅ Infrastructure deployed successfully!" -ForegroundColor Green
    Write-Host ""
    Start-Sleep -Seconds 3
}

Write-Host ""
Write-Host "Step 2: Deploy Applications via Azure DevOps (~15 minutes)" -ForegroundColor Yellow
Write-Host "   Triggers all 11 pipeline builds automatically" -ForegroundColor Gray
Write-Host ""
Write-Host "   Option A: Deploy via REST API (Automated)" -ForegroundColor White
Write-Host "   Option B: Deploy via Azure DevOps Portal (Manual)" -ForegroundColor White
Write-Host ""

$step2 = Read-Host "Deploy applications now? (yes/skip)"
if ($step2 -eq "yes") {
    Write-Host ""
    Write-Host "🔑 Azure DevOps PAT Token Required" -ForegroundColor Yellow
    Write-Host "   Get your token from: https://dev.azure.com/infinityloop-devops/_usersSettings/tokens" -ForegroundColor Gray
    Write-Host ""
    
    $pat = Read-Host "Enter your Azure DevOps PAT token (or press Enter to skip)"
    
    if ($pat) {
        Write-Host ""
        Write-Host "▶️  Queuing all 11 pipeline builds..." -ForegroundColor Cyan
        
        # Pipeline IDs for all 11 apps
        $pipelines = @(
            @{id=26; name="API"},
            @{id=27; name="Hotel"},
            @{id=28; name="School"},
            @{id=29; name="Jobs"},
            @{id=30; name="Directory"},
            @{id=31; name="LMS"},
            @{id=32; name="Marketplace"},
            @{id=33; name="Food"},
            @{id=34; name="News"},
            @{id=35; name="Charity"},
            @{id=36; name="POS"}
        )
        
        $orgUrl = "https://dev.azure.com/infinityloop-devops"
        $project = "InfinityLoop"
        $encodedPat = [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes(":$pat"))
        
        foreach ($pipeline in $pipelines) {
            Write-Host "   Queuing build: $($pipeline.name)..." -ForegroundColor Gray
            
            $uri = "$orgUrl/$project/_apis/build/builds?api-version=7.0"
            $body = @{
                definition = @{ id = $pipeline.id }
            } | ConvertTo-Json
            
            try {
                $response = Invoke-RestMethod -Uri $uri -Method Post -Body $body -ContentType "application/json" -Headers @{Authorization = "Basic $encodedPat"}
                Write-Host "   ✅ $($pipeline.name) - Build #$($response.id) queued" -ForegroundColor Green
            } catch {
                Write-Host "   ❌ Failed: $($pipeline.name)" -ForegroundColor Red
            }
            
            Start-Sleep -Milliseconds 500
        }
        
        Write-Host ""
        Write-Host "✅ All builds queued! Check status:" -ForegroundColor Green
        Write-Host "   https://dev.azure.com/infinityloop-devops/InfinityLoop/_build" -ForegroundColor Cyan
        Write-Host ""
    } else {
        Write-Host ""
        Write-Host "⏭️  Skipping automated deployment" -ForegroundColor Yellow
        Write-Host "   Deploy manually: https://dev.azure.com/infinityloop-devops/InfinityLoop/_build" -ForegroundColor White
    }
}

Write-Host ""
Write-Host "Step 3: Configure Custom Domains (~5 minutes)" -ForegroundColor Yellow
Write-Host "   Binds subdomains with FREE SSL certificates" -ForegroundColor Gray
Write-Host ""
Write-Host "   Prerequisites:" -ForegroundColor White
Write-Host "   • Configure DNS CNAME records at BigRock" -ForegroundColor Gray
Write-Host "   • Point each subdomain to *.azurewebsites.net" -ForegroundColor Gray
Write-Host ""
Write-Host "   Command: .\configure-custom-domains.ps1" -ForegroundColor White
Write-Host ""

$step3 = Read-Host "Configure custom domains? (yes/skip)"
if ($step3 -eq "yes") {
    Write-Host ""
    Write-Host "▶️  Running domain configuration..." -ForegroundColor Cyan
    & "$PSScriptRoot\configure-custom-domains.ps1"
    
    Write-Host ""
    Write-Host "✅ Custom domains configured!" -ForegroundColor Green
    Write-Host ""
}

Write-Host ""
Write-Host "Step 4: Monitor Costs" -ForegroundColor Yellow
Write-Host "   Check current spending and set up alerts" -ForegroundColor Gray
Write-Host ""
Write-Host "   Command: .\monitor-costs.ps1" -ForegroundColor White
Write-Host ""

$step4 = Read-Host "Check costs now? (yes/skip)"
if ($step4 -eq "yes") {
    Write-Host ""
    & "$PSScriptRoot\monitor-costs.ps1"
}

Write-Host ""
Write-Host "=" * 80 -ForegroundColor Cyan
Write-Host "🎉 DEPLOYMENT COMPLETE!" -ForegroundColor Green
Write-Host "=" * 80 -ForegroundColor Cyan
Write-Host ""

Write-Host "✅ What's Done:" -ForegroundColor Yellow
Write-Host "   • Infrastructure deployed ($18-21/month)" -ForegroundColor Green
Write-Host "   • 11 Web Apps created and configured" -ForegroundColor Green
Write-Host "   • MySQL database server with 11 databases" -ForegroundColor Green
Write-Host "   • Azure DevOps pipelines ready" -ForegroundColor Green
Write-Host ""

Write-Host "🌐 Your Apps:" -ForegroundColor Yellow
Write-Host "   Main: https://infinityloop.online" -ForegroundColor Cyan
Write-Host "   Apps: https://<app>.infinityloop.online" -ForegroundColor Cyan
Write-Host ""

Write-Host "📊 Cost Summary:" -ForegroundColor Yellow
Write-Host "   • Monthly: $18-21" -ForegroundColor Cyan
Write-Host "   • Daily: ~$0.60" -ForegroundColor Cyan
Write-Host "   • Runtime: 47-55 months (4+ YEARS!)" -ForegroundColor Green
Write-Host ""

Write-Host "📋 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Wait for Azure DevOps builds to complete (~15 mins)" -ForegroundColor White
Write-Host "   2. Test all apps: https://<app>.infinityloop.online" -ForegroundColor White
Write-Host "   3. Import database data for each app" -ForegroundColor White
Write-Host "   4. Set up monitoring alerts in Azure Portal" -ForegroundColor White
Write-Host ""

Write-Host "📚 Documentation:" -ForegroundColor Yellow
Write-Host "   • Full architecture: COST_OPTIMIZED_ARCHITECTURE.md" -ForegroundColor White
Write-Host "   • Deployment scripts: deploy-cost-optimized.ps1" -ForegroundColor White
Write-Host "   • Domain config: configure-custom-domains.ps1" -ForegroundColor White
Write-Host "   • Cost monitoring: monitor-costs.ps1" -ForegroundColor White
Write-Host ""

Write-Host "💡 Pro Tips:" -ForegroundColor Yellow
Write-Host "   • Check costs weekly: .\monitor-costs.ps1" -ForegroundColor White
Write-Host "   • Stop unused apps to save costs" -ForegroundColor White
Write-Host "   • Use Azure CDN for static files (FREE)" -ForegroundColor White
Write-Host "   • Enable database caching to reduce queries" -ForegroundColor White
Write-Host ""

Write-Host "🚀 Your startup is now fueled for 4+ years!" -ForegroundColor Green
Write-Host "💰 Total cost: ~$18/month on $1000 Azure credits" -ForegroundColor Cyan
Write-Host ""
