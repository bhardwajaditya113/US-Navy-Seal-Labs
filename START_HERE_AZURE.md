# 🚀 START HERE - Azure Deployment Guide

## Welcome!

This is your complete guide to deploying all 13-14 applications to Azure with **$1000 credits** that will last **3.6-4.6 years**.

---

## 📋 What You'll Get

✅ **13-14 Applications** deployed and live  
✅ **Custom Domains** with free SSL certificates  
✅ **Zero-Downtime Deployments** via CI/CD  
✅ **Cost-Optimized** architecture ($18-23/month)  
✅ **Automated Workflow** - push code, see it live in minutes  

---

## 🎯 Quick Start (2-3 Hours)

### Step 1: Clean Slate (5 minutes)
```powershell
.\1-reset-azure.ps1 -SubscriptionId "YOUR-SUBSCRIPTION-ID"
```
**Deletes all existing Azure resources to start fresh.**

### Step 2: Deploy Infrastructure (15 minutes)
```powershell
.\2-deploy-infrastructure.ps1 `
    -SubscriptionId "YOUR-SUBSCRIPTION-ID" `
    -MySQLPassword "YourSecurePassword123!"
```
**Creates all Azure resources in cost-optimized configuration.**

### Step 3: Configure Domains (10 minutes)
```powershell
.\3-configure-domains.ps1
```
**Sets up custom domains and SSL certificates. Then configure DNS in your domain provider.**

### Step 4: Deploy Applications (30 minutes)
```powershell
.\4-deploy-apps.ps1
```
**Deploys all applications for the first time.**

### Step 5: Set Up CI/CD (30 minutes)
```powershell
.\5-setup-cicd.ps1
```
**Generates pipeline files. Then create pipelines in Azure DevOps.**

### Step 6: Deploy Frontend (15 minutes)
**Deploy Next.js frontend to Azure Static Web Apps (see QUICK_START_AZURE.md)**

---

## 📚 Documentation

### Essential Reading (In Order)

1. **[QUICK_START_AZURE.md](./QUICK_START_AZURE.md)** - Complete step-by-step guide
2. **[local-dev-workflow.md](./local-dev-workflow.md)** - How to work locally and deploy
3. **[COST_OPTIMIZED_ARCHITECTURE.md](./COST_OPTIMIZED_ARCHITECTURE.md)** - Architecture details

### Reference Guides

- **[AZURE_DEVOPS_SETUP.md](./AZURE_DEVOPS_SETUP.md)** - Azure DevOps configuration
- **[DNS_CONFIGURATION_GUIDE.md](./DNS_CONFIGURATION_GUIDE.md)** - Domain setup details
- **[COST_OPTIMIZATION_GUIDE.md](./COST_OPTIMIZATION_GUIDE.md)** - Reduce costs further

---

## 🏗️ Architecture Overview

```
Main Website (FREE)
infinityloop.online
└── Azure Static Web Apps (Next.js)

Backend API ($13/month shared)
api.infinityloop.online
└── Azure App Service (Laravel)

11 Applications ($13/month shared)
├── hotel.infinityloop.online
├── school.infinityloop.online
├── jobs.infinityloop.online
├── directory.infinityloop.online
├── lms.infinityloop.online
├── marketplace.infinityloop.online
├── food.infinityloop.online
├── news.infinityloop.online
├── charity.infinityloop.online
├── pos.infinityloop.online
└── search.infinityloop.online
    └── All on shared App Service Plan (B1)

Database ($5-8/month)
└── MySQL Flexible Server (B1ms)
    └── 11 isolated databases

Total: $18-23/month = 43-55 months runway
```

---

## 💰 Cost Breakdown

| Service | Monthly Cost | Notes |
|---------|-------------|-------|
| Static Web Apps | $0 | FREE tier |
| App Service Plan (B1) | $13 | Shared by all apps |
| MySQL Flexible Server | $5-8 | B1ms tier |
| Storage Account | $2-3 | Hot tier |
| **TOTAL** | **$18-23** | **43-55 months** |

**With $1000 credits, you get 3.6-4.6 years of hosting!**

---

## 🔄 Daily Workflow

### Work Locally
```bash
# Make changes to your code
cd company_website/Project/backend
# Edit files, test locally
php artisan serve
```

### Deploy to Production
```bash
# Commit and push
git add .
git commit -m "Your changes"
git push origin main

# That's it! Pipeline automatically:
# 1. Builds your app
# 2. Deploys to staging
# 3. Tests health
# 4. Swaps to production (zero-downtime)
# 5. Your changes are live in 5-10 minutes!
```

---

## 🎯 Application List

| # | Application | Domain | Technology |
|---|------------|--------|------------|
| 1 | Company Website | infinityloop.online | Next.js |
| 2 | Backend API | api.infinityloop.online | Laravel |
| 3 | Directory Listing | directory.infinityloop.online | Laravel |
| 4 | Hotel Booking | hotel.infinityloop.online | Laravel |
| 5 | Job Portal | jobs.infinityloop.online | Laravel |
| 6 | LMS Marketplace | lms.infinityloop.online | Laravel |
| 7 | Digital Marketplace | marketplace.infinityloop.online | Laravel |
| 8 | Food Marketplace | food.infinityloop.online | Laravel |
| 9 | News Portal | news.infinityloop.online | Laravel |
| 10 | Charity Website | charity.infinityloop.online | Laravel |
| 11 | POS System | pos.infinityloop.online | Laravel |
| 12 | School ERP | school.infinityloop.online | Laravel |
| 13 | AI Search | search.infinityloop.online | Laravel/Python |

---

## 🛠️ Scripts Overview

| Script | Purpose | When to Use |
|--------|---------|-------------|
| `1-reset-azure.ps1` | Delete all Azure resources | Start fresh |
| `2-deploy-infrastructure.ps1` | Create all Azure resources | Initial setup |
| `3-configure-domains.ps1` | Configure domains & SSL | After infrastructure |
| `4-deploy-apps.ps1` | Deploy all applications | Initial deployment |
| `5-setup-cicd.ps1` | Generate CI/CD pipelines | Set up automation |

---

## ✅ Prerequisites

Before starting, ensure you have:

- [ ] Azure account with $1000 credits
- [ ] Azure CLI installed ([Install Guide](https://docs.microsoft.com/cli/azure/install-azure-cli))
- [ ] PowerShell (Windows) or Bash (Linux/Mac)
- [ ] Domain: infinityloop.online
- [ ] GitHub account
- [ ] Azure DevOps account (free tier)

---

## 🚨 Important Notes

### Zero-Downtime Deployments

All deployments use **staging slots**:
1. Deploy to staging slot
2. Test health
3. Swap to production
4. **Users never experience downtime!**

### Cost Management

- **Monitor costs daily** in Azure Portal
- **Set budget alerts** at $25, $40, $50
- **Optimize after Month 3** (see COST_OPTIMIZATION_GUIDE.md)

### Security

- **Never commit** `.env` files
- **Use Azure Key Vault** for secrets (optional)
- **Enable firewall rules** for MySQL
- **Use managed identities** where possible

---

## 🆘 Need Help?

### Common Issues

1. **Deployment Fails?**
   - Check Azure DevOps pipeline logs
   - Verify environment variables
   - Check database connectivity

2. **DNS Not Working?**
   - Wait 24-48 hours for propagation
   - Verify DNS records in domain provider
   - Clear local DNS cache

3. **High Costs?**
   - Check Cost Management dashboard
   - Review COST_OPTIMIZATION_GUIDE.md
   - Consider moving apps to free tier

### Resources

- **Azure Documentation:** https://docs.microsoft.com/azure
- **Azure Support:** Available in Portal
- **Community:** Stack Overflow, Azure Forums

---

## 📊 Success Metrics

After completing setup, you should have:

- ✅ All 13-14 apps deployed and accessible
- ✅ Custom domains with SSL certificates
- ✅ CI/CD pipelines working
- ✅ Zero-downtime deployments
- ✅ Cost monitoring configured
- ✅ $18-23/month spending
- ✅ 43-55 months of runway

---

## 🎉 Next Steps

1. **Read** [QUICK_START_AZURE.md](./QUICK_START_AZURE.md)
2. **Run** the setup scripts in order
3. **Configure** DNS records
4. **Test** all applications
5. **Start** developing and deploying!

---

## 📞 Quick Reference

### Important Commands

```powershell
# Check costs
az consumption usage list --start-date (Get-Date).AddDays(-30).ToString("yyyy-MM-dd")

# View logs
az webapp log tail --name infinityloop-api --resource-group infinityloop-prod

# Restart app
az webapp restart --name infinityloop-api --resource-group infinityloop-prod
```

### Important URLs

- **Azure Portal:** https://portal.azure.com
- **Azure DevOps:** https://dev.azure.com/infinityloop-devops
- **Cost Management:** https://portal.azure.com/#blade/Microsoft_Azure_CostManagement

---

**Ready to start? Open [QUICK_START_AZURE.md](./QUICK_START_AZURE.md) and follow the steps! 🚀**

---

*Last Updated: December 2024*  
*Designed for InfinityLoop Technologies*  
*Domain: infinityloop.online*

