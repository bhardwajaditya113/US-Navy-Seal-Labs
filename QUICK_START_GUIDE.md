# Quick Start Guide - InfinityLoop Azure Deployment

## 🚀 Get All 13 Apps Live in 1 Hour

---

## Prerequisites (5 minutes)

### 1. Install Azure CLI

```powershell
# Download and install
Invoke-WebRequest -Uri https://aka.ms/installazurecliwindows -OutFile .\AzureCLI.msi
Start-Process msiexec.exe -Wait -ArgumentList '/I AzureCLI.msi /quiet'

# Restart PowerShell, then verify
az --version
```

### 2. Install Composer (if not installed)

```powershell
# Download from https://getcomposer.org/Composer-Setup.exe
# Or use chocolatey
choco install composer
```

### 3. Have Ready:

- ✅ Azure subscription ID (from Azure Portal)
- ✅ GitHub account (for frontend deployment)
- ✅ Domain registrar access (for infinityloop.online DNS)

---

## Step 1: Deploy Infrastructure (10 minutes)

### Login to Azure

```powershell
az login
az account set --subscription "YOUR-SUBSCRIPTION-ID"
```

### Run Deployment Script

```powershell
cd c:\Users\dell\Desktop\azure

# Replace with your password (use strong password!)
.\deploy-all-apps.ps1 -SubscriptionId "YOUR-SUBSCRIPTION-ID" -MySQLPassword "YourSecure123!Pass"
```

**This creates:**

- ✅ Resource group
- ✅ MySQL server with 12 databases
- ✅ Storage account
- ✅ App Service plan (B1)
- ✅ 12 Web Apps (one per Laravel app)
- ✅ Cost monitoring alerts

**Time:** ~10 minutes

---

## Step 2: Deploy Frontend (Next.js) (5 minutes)

### Push to GitHub

```powershell
cd "c:\Users\dell\Desktop\azure\company_website\company_website\Project\website"

git init
git add .
git commit -m "Initial commit"

# Create repository on GitHub: https://github.com/new
# Name it: company_website

git remote add origin https://github.com/infinty-loop/company_website.git
git branch -M main
git push -u origin main
```

### Deploy Static Web App

```powershell
az staticwebapp create `
    --name infinityloop-frontend `
    --resource-group infinityloop-prod `
    --source https://github.com/infinty-loop/company_website `
    --location eastus2 `
    --branch main `
    --app-location "/company_website/Project/website" `
    --output-location ".next" `
    --login-with-github
```

**Time:** ~5 minutes

---

## Step 3: Deploy Backend Applications (20 minutes)

### Deploy All Laravel Apps

```powershell
cd c:\Users\dell\Desktop\azure

# This deploys all 12 Laravel apps
.\deploy-laravel-apps.ps1 -ResourceGroup infinityloop-prod
```

**This will:**

- ✅ Install dependencies for each app
- ✅ Create deployment packages
- ✅ Deploy to Azure Web Apps
- ✅ Run migrations
- ✅ Clear caches

**Time:** ~20 minutes (automatic)

---

## Step 4: Configure DNS (10 minutes)

### Get Azure URLs

```powershell
# List all web apps
az webapp list --resource-group infinityloop-prod --query "[].{name:name, url:defaultHostName}" --output table
```

### Add DNS Records at Your Domain Registrar

Log in to where you bought infinityloop.online and add:

**Root Domain:**
| Type | Name | Value | TTL |
|------|------|-------|-----|
| CNAME | @ | [Static Web App URL] | 3600 |

**Subdomains:**
| Type | Name | Value | TTL |
|------|------|-------|-----|
| CNAME | api | infinityloop-api.azurewebsites.net | 3600 |
| CNAME | directory | infinityloop-directory.azurewebsites.net | 3600 |
| CNAME | hotel | infinityloop-hotel.azurewebsites.net | 3600 |
| CNAME | jobs | infinityloop-jobs.azurewebsites.net | 3600 |
| CNAME | lms | infinityloop-lms.azurewebsites.net | 3600 |
| CNAME | marketplace | infinityloop-marketplace.azurewebsites.net | 3600 |
| CNAME | food | infinityloop-food.azurewebsites.net | 3600 |
| CNAME | news | infinityloop-news.azurewebsites.net | 3600 |
| CNAME | charity | infinityloop-charity.azurewebsites.net | 3600 |
| CNAME | pos | infinityloop-pos.azurewebsites.net | 3600 |
| CNAME | school | infinityloop-school.azurewebsites.net | 3600 |
| CNAME | search | infinityloop-search.azurewebsites.net | 3600 |

**Time:** ~10 minutes

---

## Step 5: Enable SSL Certificates (5 minutes)

### Configure Custom Domains in Azure

```powershell
# Wait for DNS to propagate (check: nslookup api.infinityloop.online)

# Add custom domains
az webapp config hostname add --webapp-name infinityloop-api --resource-group infinityloop-prod --hostname api.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-directory --resource-group infinityloop-prod --hostname directory.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-hotel --resource-group infinityloop-prod --hostname hotel.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-jobs --resource-group infinityloop-prod --hostname jobs.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-lms --resource-group infinityloop-prod --hostname lms.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-marketplace --resource-group infinityloop-prod --hostname marketplace.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-food --resource-group infinityloop-prod --hostname food.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-news --resource-group infinityloop-prod --hostname news.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-charity --resource-group infinityloop-prod --hostname charity.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-pos --resource-group infinityloop-prod --hostname pos.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-school --resource-group infinityloop-prod --hostname school.infinityloop.online
az webapp config hostname add --webapp-name infinityloop-search --resource-group infinityloop-prod --hostname search.infinityloop.online

# Bind FREE SSL certificates
$apps = @("api", "directory", "hotel", "jobs", "lms", "marketplace", "food", "news", "charity", "pos", "school", "search")
foreach ($app in $apps) {
    az webapp config ssl bind --certificate-type Managed --name "infinityloop-$app" --resource-group infinityloop-prod --hostname "$app.infinityloop.online"
}
```

**Time:** ~5 minutes (+ DNS propagation time)

---

## Step 6: Import Databases (10 minutes)

### Install MySQL Client

```powershell
# Download MySQL Workbench from https://dev.mysql.com/downloads/workbench/
# Or use command line client
choco install mysql
```

### Import Database Files

```powershell
$mysqlHost = "infinityloop-mysql.mysql.database.azure.com"
$mysqlUser = "adminuser"
$mysqlPass = "YourSecure123!Pass"  # Use password from Step 1

# Import each database
mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass company_backend < "c:\Users\dell\Desktop\azure\company_website\company_website\Project\backend\website.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass directory_listing < "c:\Users\dell\Desktop\azure\directory_listing_website\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass hotel_booking < "c:\Users\dell\Desktop\azure\hotel_booking_reservation_system\hotel\hotel.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass job_portal < "c:\Users\dell\Desktop\azure\job_portal\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass lms_marketplace < "c:\Users\dell\Desktop\azure\lms_marketplace\source_code\database\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass digital_marketplace < "c:\Users\dell\Desktop\azure\multi_vendor_digital_marketplace\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass news_portal < "c:\Users\dell\Desktop\azure\news_portal\database.sql"

mysql -h $mysqlHost -u $mysqlUser -p$mysqlPass charity_website < "c:\Users\dell\Desktop\azure\non_profit_charity_website\charity_project.sql"
```

**Time:** ~10 minutes

---

## Step 7: Test Everything (5 minutes)

### Test All URLs

```powershell
# Quick test script
function Test-Url {
    param($url)
    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -TimeoutSec 10
        if ($response.StatusCode -eq 200) {
            Write-Host "✓ $url" -ForegroundColor Green
        }
    } catch {
        Write-Host "✗ $url - $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nTesting all applications..." -ForegroundColor Cyan

Test-Url "https://infinityloop.online"
Test-Url "https://api.infinityloop.online"
Test-Url "https://directory.infinityloop.online"
Test-Url "https://hotel.infinityloop.online"
Test-Url "https://jobs.infinityloop.online"
Test-Url "https://lms.infinityloop.online"
Test-Url "https://marketplace.infinityloop.online"
Test-Url "https://food.infinityloop.online"
Test-Url "https://news.infinityloop.online"
Test-Url "https://charity.infinityloop.online"
Test-Url "https://pos.infinityloop.online"
Test-Url "https://school.infinityloop.online"
Test-Url "https://search.infinityloop.online"

Write-Host "`nTesting complete!" -ForegroundColor Green
```

---

## 🎉 You're Live!

**Congratulations!** All 13 applications are now deployed on Azure!

### Your URLs:

1. 🌐 https://infinityloop.online (Company Website)
2. 🔌 https://api.infinityloop.online (Backend API)
3. 📁 https://directory.infinityloop.online
4. 🏨 https://hotel.infinityloop.online
5. 💼 https://jobs.infinityloop.online
6. 📚 https://lms.infinityloop.online
7. 🛒 https://marketplace.infinityloop.online
8. 🍔 https://food.infinityloop.online
9. 📰 https://news.infinityloop.online
10. ❤️ https://charity.infinityloop.online
11. 🧾 https://pos.infinityloop.online
12. 🎓 https://school.infinityloop.online
13. 🔍 https://search.infinityloop.online

---

## 💰 Cost Monitoring

### Check Current Costs

```powershell
# View current month costs
az consumption usage list `
    --start-date (Get-Date -Day 1).ToString("yyyy-MM-dd") `
    --end-date (Get-Date).ToString("yyyy-MM-dd") `
    --query "[].{Resource:instanceName, Cost:pretaxCost}" `
    --output table
```

### View Azure Portal Dashboard

1. Go to: https://portal.azure.com
2. Navigate to: Cost Management + Billing
3. View: Cost analysis for infinityloop-prod resource group

**Expected Monthly Cost:** $27-33
**Credit Runway:** 30-37 months

---

## 🔧 Optimization (Optional - Do This After 1 Month)

### Move Low-Traffic Apps to Free Tier

```powershell
# See COST_OPTIMIZATION_GUIDE.md for details

# Create free tier plan
az appservice plan create `
    --name infinityloop-free-plan `
    --resource-group infinityloop-prod `
    --sku F1 `
    --is-linux

# Move low-traffic app
az webapp update `
    --name infinityloop-charity `
    --resource-group infinityloop-prod `
    --set serverFarmId="/subscriptions/YOUR-SUB-ID/resourceGroups/infinityloop-prod/providers/Microsoft.Web/serverfarms/infinityloop-free-plan"
```

**Potential Savings:** $13/month = extend to 50+ months

---

## 📚 Additional Resources

| Document                          | Purpose                          |
| --------------------------------- | -------------------------------- |
| `AZURE_DEPLOYMENT_STRATEGY.md`    | Detailed architecture & strategy |
| `DNS_CONFIGURATION_GUIDE.md`      | Complete DNS setup instructions  |
| `APPLICATION_DEPLOYMENT_GUIDE.md` | Advanced deployment techniques   |
| `COST_OPTIMIZATION_GUIDE.md`      | Reduce costs to $15-20/month     |

---

## 🆘 Troubleshooting

### Issue: DNS not resolving

```powershell
# Clear DNS cache
ipconfig /flushdns

# Check DNS propagation
nslookup api.infinityloop.online

# Wait 24-48 hours for full propagation
```

### Issue: 500 error on Laravel app

```powershell
# View logs
az webapp log tail --name infinityloop-api --resource-group infinityloop-prod

# Check environment variables
az webapp config appsettings list --name infinityloop-api --resource-group infinityloop-prod

# Restart app
az webapp restart --name infinityloop-api --resource-group infinityloop-prod
```

### Issue: Database connection failed

```powershell
# Test MySQL connection
mysql -h infinityloop-mysql.mysql.database.azure.com -u adminuser -p

# Check firewall rules
az mysql flexible-server firewall-rule list --resource-group infinityloop-prod --name infinityloop-mysql

# Allow Azure services
az mysql flexible-server firewall-rule create `
    --resource-group infinityloop-prod `
    --name infinityloop-mysql `
    --rule-name AllowAzure `
    --start-ip-address 0.0.0.0 `
    --end-ip-address 0.0.0.0
```

---

## 📞 Support

- **Azure Documentation:** https://docs.microsoft.com/azure
- **Azure Support:** https://portal.azure.com (Support + troubleshooting)
- **Community:** https://stackoverflow.com/questions/tagged/azure

---

## ✅ Deployment Checklist

- [ ] Azure CLI installed
- [ ] Logged in to Azure
- [ ] Infrastructure deployed (Step 1)
- [ ] Frontend deployed (Step 2)
- [ ] Backend apps deployed (Step 3)
- [ ] DNS records configured (Step 4)
- [ ] SSL certificates enabled (Step 5)
- [ ] Databases imported (Step 6)
- [ ] All URLs tested (Step 7)
- [ ] Cost monitoring set up
- [ ] Backups configured

---

## 🎯 Next Steps After Deployment

### Week 1:

- ✅ Monitor application performance
- ✅ Fix any bugs or issues
- ✅ Test all features thoroughly

### Week 2:

- ✅ Set up automated backups
- ✅ Configure monitoring alerts
- ✅ Optimize slow queries

### Month 1:

- ✅ Analyze traffic patterns
- ✅ Identify low-traffic apps
- ✅ Start cost optimization

### Month 2:

- ✅ Move low-traffic apps to F1 free tier
- ✅ Implement advanced caching
- ✅ Achieve $15-20/month cost target

---

## 🚀 Launch Checklist

Before announcing to users:

- [ ] All apps tested and working
- [ ] SSL certificates active (https://)
- [ ] Error pages customized
- [ ] Contact forms working
- [ ] Email notifications configured
- [ ] Analytics installed (Google Analytics)
- [ ] SEO optimization done
- [ ] Social media links added
- [ ] Terms of service & privacy policy
- [ ] Backup strategy in place

---

## 🎉 Success Metrics

**You've successfully deployed:**

- ✅ 13 applications
- ✅ 1 custom domain with 12 subdomains
- ✅ FREE SSL certificates for all
- ✅ Global CDN for fast access
- ✅ Professional cloud infrastructure
- ✅ Cost: ~$30/month (33+ months runway)
- ✅ Scalable architecture
- ✅ Automated deployments

**Total Time:** ~1-2 hours (plus DNS propagation)
**Total Cost:** $27-33/month
**Credit Runway:** 30-37 months initially, 50+ months after optimization

**You're ready to fuel your startup! 🚀**

---

**Quick Start Guide Complete!**
**For detailed information, see the other guides in this folder.**
