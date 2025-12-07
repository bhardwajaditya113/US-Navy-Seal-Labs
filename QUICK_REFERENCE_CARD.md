# ⚡ Quick Reference - InfinityLoop Deployment

## 🎯 ONE-LINE DEPLOY
```powershell
.\START-HERE.ps1
```

---

## 💰 Cost Summary
```
Monthly Cost: $18
Daily Cost: $0.60
Runtime: 55 months (4.6 years)
Credits: $1000 → $992 used
```

---

## 🌐 Your Domains
```
Main:    https://infinityloop.online
API:     https://api.infinityloop.online

Apps:
  https://hotel.infinityloop.online
  https://school.infinityloop.online
  https://jobs.infinityloop.online
  https://directory.infinityloop.online
  https://lms.infinityloop.online
  https://marketplace.infinityloop.online
  https://food.infinityloop.online
  https://news.infinityloop.online
  https://charity.infinityloop.online
  https://pos.infinityloop.online
```

---

## 🔧 Common Commands

### Deploy Infrastructure
```powershell
.\deploy-cost-optimized.ps1
```

### Configure Domains
```powershell
.\configure-custom-domains.ps1
```

### Check Costs
```powershell
.\monitor-costs.ps1
```

### Restart All Apps
```powershell
$apps = @("hotel","school","jobs","directory","lms","marketplace","food","news","charity","pos")
foreach ($app in $apps) {
    az webapp restart --name "infinityloop-$app" --resource-group infinityloop-rg
}
```

### Check All Apps Status
```powershell
$apps = @("hotel","school","jobs","directory","lms","marketplace","food","news","charity","pos")
foreach ($app in $apps) {
    $url = "https://infinityloop-$app.azurewebsites.net"
    try {
        $response = Invoke-WebRequest -Uri $url -Method Get -TimeoutSec 5
        Write-Host "✅ $app - HTTP $($response.StatusCode)" -ForegroundColor Green
    } catch {
        Write-Host "❌ $app - Error" -ForegroundColor Red
    }
}
```

### View App Logs
```powershell
# View logs for specific app
az webapp log tail --name infinityloop-hotel --resource-group infinityloop-rg
```

### Update App Settings
```powershell
# Example: Update environment variable
az webapp config appsettings set \
  --name infinityloop-hotel \
  --resource-group infinityloop-rg \
  --settings APP_DEBUG=false
```

---

## 🗄️ Database Connection

```
Host: infinityloop-mysql.mysql.database.azure.com
Port: 3306
Username: adminuser
Password: InfinityLoop@2025!

Databases:
  hotel_db, school_db, jobs_db, directory_db, lms_db,
  marketplace_db, food_db, news_db, charity_db, pos_db
```

### Connect via MySQL CLI
```powershell
mysql -h infinityloop-mysql.mysql.database.azure.com -u adminuser -p hotel_db
```

### Import Database
```powershell
mysql -h infinityloop-mysql.mysql.database.azure.com -u adminuser -p hotel_db < hotel.sql
```

---

## 🚀 Azure DevOps

### Organization
```
https://dev.azure.com/infinityloop-devops
```

### Project
```
InfinityLoop
```

### Pipelines
```
Build Status: https://dev.azure.com/infinityloop-devops/InfinityLoop/_build
```

### Queue All Builds
```powershell
# Requires PAT token
$pat = "YOUR_PAT_TOKEN"
$pipelines = @(26,27,28,29,30,31,32,33,34,35,36)
foreach ($id in $pipelines) {
    # Queue build logic here
}
```

---

## 📊 Resource Details

### App Service Plan
```
Name: infinityloop-plan
SKU: B1 (Basic)
Specs: 1 Core, 1.75GB RAM, 10GB Storage
Cost: $13/month
```

### MySQL Server
```
Name: infinityloop-mysql
SKU: B1ms (Burstable)
Specs: 1 vCore, 2GB RAM, 20GB Storage
Cost: $5/month
```

### Resource Group
```
Name: infinityloop-rg
Location: East US
```

---

## 🔍 Troubleshooting

### App not responding
```powershell
# Restart app
az webapp restart --name infinityloop-hotel --resource-group infinityloop-rg

# Check logs
az webapp log tail --name infinityloop-hotel --resource-group infinityloop-rg

# Check app settings
az webapp config appsettings list --name infinityloop-hotel --resource-group infinityloop-rg
```

### Database connection issues
```powershell
# Check firewall rules
az mysql flexible-server firewall-rule list \
  --resource-group infinityloop-rg \
  --name infinityloop-mysql

# Test connection
mysql -h infinityloop-mysql.mysql.database.azure.com -u adminuser -p -e "SHOW DATABASES;"
```

### Domain not working
```powershell
# Check DNS resolution
nslookup hotel.infinityloop.online

# Check domain binding
az webapp config hostname list \
  --webapp-name infinityloop-hotel \
  --resource-group infinityloop-rg

# Check SSL
az webapp config ssl list \
  --resource-group infinityloop-rg
```

---

## 📈 Scaling

### Upgrade App Service Plan
```powershell
# Upgrade to B2 (3.5GB RAM)
az appservice plan update \
  --name infinityloop-plan \
  --resource-group infinityloop-rg \
  --sku B2

# Cost: $26/month (still 38 months runtime!)
```

### Add Database Storage
```powershell
# Add 10GB storage
az mysql flexible-server update \
  --resource-group infinityloop-rg \
  --name infinityloop-mysql \
  --storage-size 30

# Cost: +$1/month
```

---

## 🛡️ Security

### Enable HTTPS Only
```powershell
# Already enabled for all apps
az webapp update \
  --name infinityloop-hotel \
  --resource-group infinityloop-rg \
  --https-only true
```

### Rotate Database Password
```powershell
az mysql flexible-server update \
  --resource-group infinityloop-rg \
  --name infinityloop-mysql \
  --admin-password "NewSecurePassword123!"

# Update app settings for all apps
```

---

## 💾 Backup & Restore

### Backup Database
```powershell
# Export database
mysqldump -h infinityloop-mysql.mysql.database.azure.com \
  -u adminuser -p hotel_db > backup_hotel_$(Get-Date -Format 'yyyyMMdd').sql
```

### Backup App Files
```powershell
# Download app files
az webapp deployment source config-zip \
  --name infinityloop-hotel \
  --resource-group infinityloop-rg
```

---

## 📞 Support Resources

### Azure Portal
```
https://portal.azure.com
```

### Cost Management
```
Portal → Cost Management + Billing → Cost Analysis
```

### Service Health
```
Portal → Service Health → Resource Health
```

### Documentation
```
Local:
  - COST_OPTIMIZED_ARCHITECTURE.md (Full guide)
  - COST_COMPARISON.md (Cost analysis)
  - EXECUTIVE_SUMMARY_NEW.md (Overview)

Online:
  - https://docs.microsoft.com/azure
```

---

## 🎯 Daily Checklist (2 minutes)

```
[ ] Check app status (all apps responding?)
[ ] Review cost alert emails
[ ] Check Azure DevOps build status
[ ] Verify no errors in Application Insights
```

---

## 📅 Weekly Checklist (15 minutes)

```
[ ] Run: .\monitor-costs.ps1
[ ] Review performance metrics
[ ] Check database storage usage
[ ] Test all app endpoints
[ ] Review and close alerts
```

---

## 🎉 Quick Wins

### Already Implemented ✅
- Single shared App Service Plan (saves $130/month)
- Single shared MySQL Server (saves $40/month)
- FREE SSL certificates (saves $50/year)
- FREE frontend hosting (saves $13/month)
- FREE API hosting (saves $13/month)
- FREE monitoring (saves $10/month)

**Total Savings: $216/month = $2,592/year!**

---

## 🚀 Emergency Commands

### Stop All Apps (Save costs during downtime)
```powershell
$apps = @("hotel","school","jobs","directory","lms","marketplace","food","news","charity","pos")
foreach ($app in $apps) {
    az webapp stop --name "infinityloop-$app" --resource-group infinityloop-rg
}
```

### Start All Apps
```powershell
$apps = @("hotel","school","jobs","directory","lms","marketplace","food","news","charity","pos")
foreach ($app in $apps) {
    az webapp start --name "infinityloop-$app" --resource-group infinityloop-rg
}
```

### Delete Everything (Nuclear option)
```powershell
az group delete --name infinityloop-rg --yes --no-wait
```

---

## 💡 Remember

- **Check costs weekly**: `.\monitor-costs.ps1`
- **Current spend**: $18/month = $0.60/day
- **Credits remaining**: $992
- **Runtime**: 55 months (4.6 years!)
- **You're winning!** 🎉

---

**For complete documentation, see: `COST_OPTIMIZED_ARCHITECTURE.md`**
