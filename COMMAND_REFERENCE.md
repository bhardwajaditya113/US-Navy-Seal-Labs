# 📋 Quick Command Reference Card

## Copy-Paste Commands (In Order)

### 1️⃣ RESTART POWERSHELL FIRST!
Close current window → Open NEW PowerShell as Administrator

---

### 2️⃣ VERIFY INSTALLATION
```powershell
cd c:\Users\dell\Desktop\azure
az --version
git --version
composer --version
```

---

### 3️⃣ LOGIN TO AZURE
```powershell
az login
az account list --output table
# Copy your Subscription ID from the output!
```

---

### 4️⃣ DEPLOY INFRASTRUCTURE (Replace YOUR-SUBSCRIPTION-ID and PASSWORD!)
```powershell
.\deploy-all-apps.ps1 -SubscriptionId "YOUR-SUBSCRIPTION-ID" -MySQLPassword "YourSecurePass123!"
```
⏱️ Takes ~10 minutes | Creates all Azure resources

---

### 5️⃣ DEPLOY ALL LARAVEL APPS
```powershell
.\deploy-laravel-apps.ps1 -ResourceGroup infinityloop-prod
```
⏱️ Takes ~20 minutes | Deploys all 11 Laravel applications

---

### 6️⃣ SETUP GITHUB & DEPLOY FRONTEND

#### A. Push to GitHub
```powershell
cd "c:\Users\dell\Desktop\azure\company_website\company_website\Project\website"

git init
git add .
git commit -m "Initial commit"

# Go to https://github.com/new and create 'company_website' repository
# Then run:
git remote add origin https://github.com/infinty-loop/company_website.git
git branch -M main
git push -u origin main
```

#### B. Deploy to Azure
```powershell
cd c:\Users\dell\Desktop\azure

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
⏱️ Takes ~5 minutes | Creates Next.js frontend

---

## 🆘 TROUBLESHOOTING COMMANDS

### Azure CLI not found
```powershell
$env:Path += ";C:\Program Files (x86)\Microsoft SDKs\Azure\CLI2\wbin"
az --version
```

### Git not found
```powershell
# Install via Chocolatey
choco install git -y
# OR download from: https://git-scm.com/download/win
```

### Check deployment status
```powershell
# View all resources
az resource list --resource-group infinityloop-prod --output table

# Check specific web app
az webapp show --name infinityloop-api --resource-group infinityloop-prod
```

### View application logs
```powershell
az webapp log tail --name infinityloop-api --resource-group infinityloop-prod
```

### Restart application
```powershell
az webapp restart --name infinityloop-api --resource-group infinityloop-prod
```

### Check costs today
```powershell
az consumption usage list --start-date (Get-Date).ToString("yyyy-MM-dd")
```

---

## 📊 PROGRESS TRACKER

**Mark as you complete:**
- [ ] PowerShell restarted
- [ ] Azure CLI verified
- [ ] Git installed
- [ ] Logged into Azure
- [ ] Infrastructure deployed (Step 4)
- [ ] Laravel apps deployed (Step 5)
- [ ] Frontend deployed (Step 6)
- [ ] All URLs tested
- [ ] DNS configured (see DNS_CONFIGURATION_GUIDE.md)

---

## 🌐 YOUR URLS (After Deployment)

**Azure Default URLs (available immediately):**
- infinityloop-api.azurewebsites.net
- infinityloop-directory.azurewebsites.net
- infinityloop-hotel.azurewebsites.net
- infinityloop-jobs.azurewebsites.net
- infinityloop-lms.azurewebsites.net
- infinityloop-marketplace.azurewebsites.net
- infinityloop-food.azurewebsites.net
- infinityloop-news.azurewebsites.net
- infinityloop-charity.azurewebsites.net
- infinityloop-pos.azurewebsites.net
- infinityloop-school.azurewebsites.net
- infinityloop-search.azurewebsites.net
- [random].azurestaticapps.net (frontend)

**Custom URLs (after DNS setup):**
- infinityloop.online
- api.infinityloop.online
- [subdomain].infinityloop.online

---

## 💰 COST CHECK

```powershell
# Today's costs
az consumption usage list --start-date (Get-Date).ToString("yyyy-MM-dd") --query "[].{Service:instanceName,Cost:pretaxCost}" --output table

# View in portal
start https://portal.azure.com/#blade/Microsoft_Azure_CostManagement
```

**Expected:** ~$1/day (~$30/month)

---

## 📱 IMPORTANT URLS

- **Azure Portal:** https://portal.azure.com
- **Cost Management:** https://portal.azure.com/#blade/Microsoft_Azure_CostManagement
- **GitHub:** https://github.com/infinty-loop
- **Domain Registrar:** (where you bought infinityloop.online)

---

## 🎯 WHAT YOU'RE BUILDING

13 applications on Azure:
1. Company Website (Next.js) → infinityloop.online
2. Backend API (Laravel) → api.infinityloop.online
3-13. 11 Laravel apps → [subdomain].infinityloop.online

**Total Cost:** $27-33/month
**Credit Runway:** 30-37 months (optimizable to 50+)

---

## 🚀 QUICK START

```powershell
# Just run these commands in order:
cd c:\Users\dell\Desktop\azure
az login
.\deploy-all-apps.ps1 -SubscriptionId "YOUR-ID" -MySQLPassword "YourPass123!"
.\deploy-laravel-apps.ps1
# Then follow GitHub setup in IMMEDIATE_NEXT_STEPS.md
```

---

**Save this file for quick reference during deployment!**
