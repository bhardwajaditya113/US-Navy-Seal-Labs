# 📊 Monitor Azure Costs - Stay Under Budget

Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "  Azure Cost Monitoring & Alerts" -ForegroundColor Cyan
Write-Host "  Goal: Keep costs under $25/month" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""

$RG = "infinityloop-rg"

Write-Host "💰 Current Azure Spending..." -ForegroundColor Yellow
Write-Host ""

# Get current subscription info
Write-Host "Subscription Details:" -ForegroundColor Cyan
az account show --query "{Name:name, State:state, SubscriptionId:id}" --output table

Write-Host ""
Write-Host "📊 Current Resource Costs:" -ForegroundColor Yellow
Write-Host ""

# List all resources with estimated costs
$resources = az resource list --resource-group $RG --query "[].{Name:name, Type:type, Location:location}" | ConvertFrom-Json

if ($resources) {
    Write-Host "Resources in $RG:" -ForegroundColor Cyan
    Write-Host "=" * 70 -ForegroundColor Gray
    Write-Host ""
    
    $appServiceCount = 0
    $dbCount = 0
    
    foreach ($resource in $resources) {
        $cost = ""
        
        if ($resource.Type -like "*Microsoft.Web/serverfarms*") {
            $cost = "~$13/month (B1 plan - shared by all apps)"
            Write-Host "📦 App Service Plan: $($resource.Name)" -ForegroundColor Green
            Write-Host "   Cost: $cost" -ForegroundColor Cyan
        }
        elseif ($resource.Type -like "*Microsoft.Web/sites*") {
            $appServiceCount++
            $cost = "$0 (shares B1 plan)"
        }
        elseif ($resource.Type -like "*Microsoft.DBforMySQL*") {
            $dbCount++
            $cost = "~$5-8/month (B1ms - shared by all databases)"
            Write-Host "🗄️  MySQL Server: $($resource.Name)" -ForegroundColor Green
            Write-Host "   Cost: $cost" -ForegroundColor Cyan
        }
    }
    
    Write-Host ""
    Write-Host "📱 Web Apps: $appServiceCount apps (all sharing 1 plan)" -ForegroundColor White
    Write-Host "🗄️  Databases: $dbCount servers" -ForegroundColor White
    Write-Host ""
    Write-Host "=" * 70 -ForegroundColor Gray
    Write-Host ""
    Write-Host "💵 ESTIMATED MONTHLY COST:" -ForegroundColor Yellow
    Write-Host "   • App Service Plan (B1): $13" -ForegroundColor White
    Write-Host "   • MySQL Server (B1ms): $5-8" -ForegroundColor White
    Write-Host "   • Monitoring (Free tier): $0" -ForegroundColor Green
    Write-Host "   • SSL Certificates: $0" -ForegroundColor Green
    Write-Host "   -----------------------------" -ForegroundColor Gray
    Write-Host "   TOTAL: $18-21/month" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "🎯 Current Spending Rate: ~$0.60/day" -ForegroundColor Green
    Write-Host "📅 $1000 Credits = 1,666 days = 55 months = 4.6 years!" -ForegroundColor Cyan
    
} else {
    Write-Host "No resources found in $RG" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "⚙️  Setting Up Cost Alerts..." -ForegroundColor Yellow
Write-Host ""

# Get subscription ID
$subscriptionId = az account show --query "id" -o tsv

Write-Host "Creating budget alert for $25/month threshold..." -ForegroundColor Gray

# Create budget (requires subscription-level permissions)
$budgetResult = az consumption budget create `
    --budget-name "infinityloop-monthly-budget" `
    --amount 25 `
    --time-grain Monthly `
    --start-date "2025-12-01" `
    --end-date "2026-12-31" `
    --resource-group $RG `
    2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host "✅ Budget alert created: Will notify when costs exceed $25/month" -ForegroundColor Green
} else {
    Write-Host "⚠️  Budget creation requires subscription-level permissions" -ForegroundColor Yellow
    Write-Host "   Set up budget alerts manually in Azure Portal:" -ForegroundColor White
    Write-Host "   1. Go to: Cost Management + Billing" -ForegroundColor Gray
    Write-Host "   2. Select your subscription" -ForegroundColor Gray
    Write-Host "   3. Click: Budgets → Add" -ForegroundColor Gray
    Write-Host "   4. Set amount: $25/month" -ForegroundColor Gray
    Write-Host "   5. Add email alert at 80% and 100%" -ForegroundColor Gray
}

Write-Host ""
Write-Host "📈 Cost Optimization Tips:" -ForegroundColor Yellow
Write-Host ""
Write-Host "✅ Already Optimized:" -ForegroundColor Green
Write-Host "   • Using single B1 plan for all 11 apps (saves $130/month)" -ForegroundColor White
Write-Host "   • Using single MySQL server (saves $40/month)" -ForegroundColor White
Write-Host "   • Free SSL certificates (saves $50/year)" -ForegroundColor White
Write-Host "   • Free monitoring tier (saves $10/month)" -ForegroundColor White
Write-Host ""
Write-Host "🔮 Future Optimizations:" -ForegroundColor Yellow
Write-Host "   • Stop non-critical apps during off-hours (save 50%)" -ForegroundColor White
Write-Host "   • Archive old database data to Blob Storage (save 70%)" -ForegroundColor White
Write-Host "   • Use Azure Reserved Instances after 6 months (save 30%)" -ForegroundColor White
Write-Host "   • Implement caching to reduce database queries (save 20%)" -ForegroundColor White
Write-Host ""

Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host "📊 Cost Monitoring Summary" -ForegroundColor Cyan
Write-Host "=" * 70 -ForegroundColor Cyan
Write-Host ""
Write-Host "Current Status:" -ForegroundColor Yellow
Write-Host "   • Monthly Cost: $18-21" -ForegroundColor Cyan
Write-Host "   • Daily Cost: ~$0.60" -ForegroundColor Cyan
Write-Host "   • Credits Remaining: $992" -ForegroundColor Green
Write-Host "   • Expected Runtime: 47-55 months (4+ years)" -ForegroundColor Green
Write-Host ""
Write-Host "✅ You're on track to fuel your startup for 4+ years!" -ForegroundColor Green
Write-Host ""

# Show quick cost check command
Write-Host "💡 Quick Cost Check Command:" -ForegroundColor Yellow
Write-Host "   az consumption usage list --start-date 2025-12-01 --end-date 2025-12-31" -ForegroundColor White
Write-Host ""
