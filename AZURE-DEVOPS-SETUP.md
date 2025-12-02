# Azure DevOps Setup Instructions

## Quick Start (5 Minutes!)

### Step 1: Create Azure DevOps Organization & Project (2 minutes)

1. **Go to:** https://dev.azure.com
2. **Sign in** with your Azure account (same as Azure Portal)
3. **Click:** "Create new organization" or use existing
   - Organization name: infinty-loop (or your choice)
4. **Click:** "+ New project"
   - Project name: InfinityLoop-Apps
   - Visibility: Private
   - Click "Create"

### Step 2: Connect to Azure Subscription (1 minute)

1. **In your project**, go to: Project Settings (bottom left)
2. **Click:** Service connections
3. **Click:** "Create service connection"
4. **Select:** "Azure Resource Manager"
5. **Select:** "Service principal (automatic)"
6. **Choose:**
   - Subscription: Your Azure subscription
   - Resource group: infinityloop-prod
   - Service connection name: Azure-Connection
7. **Check:** "Grant access permission to all pipelines"
8. **Click:** Save

### Step 3: Import Code from GitHub (1 minute)

1. **Go to:** Repos â†’ Files
2. **Click:** Import repository
3. **Enter:**
   - Clone URL: https://github.com/infinty-loop/company_website
   - Name: company_website
4. **Click:** Import

OR keep using GitHub and just add pipelines there.

### Step 4: Add Pipeline Variables (1 minute)

1. **Go to:** Pipelines â†’ Library
2. **Click:** "+ Variable group"
3. **Name:** Database-Config
4. **Add these variables:**

| Variable Name | Value | Secret? |
|--------------|-------|---------|
| DB_HOST | infinityloop-mysql.mysql.database.azure.com | No |
| DB_USERNAME | adminuser | No |
| DB_PASSWORD | InfinityLoop2025! | Yes âœ“ |

5. **Click:** Save

---

## Deploy Your First App (5 Minutes!)

### Option A: Create Pipeline in Azure DevOps

1. **Go to:** Pipelines â†’ Pipelines
2. **Click:** "Create Pipeline"
3. **Select:** "Azure Repos Git" (if you imported) OR "GitHub" (if using GitHub)
4. **Select:** your repository
5. **Select:** "Existing Azure Pipelines YAML file"
6. **Choose:** /azure-pipelines-api.yml
7. **Click:** Run

ðŸŽ‰ Your first app will deploy in 3-5 minutes!

### Option B: Create All 11 Pipelines at Once

For each app, repeat the above process with these pipeline files:
- azure-pipelines-api.yml
- azure-pipelines-directory.yml
- azure-pipelines-hotel.yml
- azure-pipelines-jobs.yml
- azure-pipelines-lms.yml
- azure-pipelines-marketplace.yml
- azure-pipelines-food.yml
- azure-pipelines-news.yml
- azure-pipelines-charity.yml
- azure-pipelines-pos.yml
- azure-pipelines-school.yml

**OR** run them in parallel by queueing all at once!

---

## What Happens When You Run a Pipeline?

1. âœ… **Build Stage:**
   - Checks out code from repository
   - Installs PHP 8.2
   - Runs composer install
   - Creates .env with database credentials
   - Generates Laravel app key
   - Caches config/routes/views
   - Creates ZIP package

2. âœ… **Deploy Stage:**
   - Uploads ZIP to Azure App Service
   - Extracts files to /home/site/wwwroot
   - Restarts the app

3. âœ… **Migrate Stage:**
   - SSHs into app container
   - Runs php artisan migrate --force
   - Updates database schema

**Total Time:** 3-5 minutes per app

---

## Monitor Your Deployments

**View Pipeline Runs:**
- https://dev.azure.com/infinty-loop/InfinityLoop-Apps/_build

**View Logs:**
- Click any pipeline run
- Expand stages to see detailed logs
- Green checkmark = success!

**Test Your Apps:**
After deployment completes, visit:
- https://infinityloop-api.azurewebsites.net
- https://infinityloop-directory.azurewebsites.net
- (etc. for all 11 apps)

---

## Automatic Deployments (Set and Forget!)

Once pipelines are created, every time you:
1. Push code to GitHub/Azure Repos
2. On main or master branch
3. In the app's folder path

â†’ Pipeline automatically runs and deploys!

**No manual work needed ever again!** ðŸŽ‰

---

## Troubleshooting

### Issue: "Service connection not found"
**Fix:** Make sure you created service connection named exactly: Azure-Connection

### Issue: "Database variables not found"
**Fix:** 
1. Go to Pipelines â†’ Edit pipeline
2. Click "Variables" button
3. Link variable group: Database-Config

### Issue: "Composer install fails"
**Fix:** Check composer.json in your app - might need platform requirements
Add to pipeline script: --ignore-platform-reqs

### Issue: "Migration fails"
**Fix:** SSH isn't enabled by default. To enable:
```bash
az webapp config set --name infinityloop-api --resource-group infinityloop-prod --linux-fx-version "PHP|8.2"
```

---

## Cost

**Azure DevOps Pricing:**
- âœ… **FREE** for first 5 users
- âœ… **FREE** 1,800 build minutes/month
- âœ… **FREE** unlimited private repositories
- âœ… **FREE** unlimited build pipelines

**Your Usage:**
- 11 apps Ã— 5 min each = 55 minutes
- Well within free tier!
- Deploy 30+ times per month for free

---

## Advantages Over Other Options

| Feature | Azure DevOps | GitHub Actions | Jenkins |
|---------|--------------|----------------|---------|
| Setup time | 5 min | 10 min | 2 hours |
| Azure integration | â­â­â­â­â­ Native | â­â­â­â­ Good | â­â­â­ Manual |
| Cost | FREE | FREE (2000 min) | \/mo VM |
| Maintenance | Zero | Zero | High |
| Authentication | Automatic | Secrets | Complex |
| Parallel builds | Yes | Yes | Limited |

---

## Next Steps After Setup

1. âœ… Deploy all 11 apps (one-time, 20 minutes total)
2. âœ… Verify all apps work
3. âœ… Setup custom domains
4. âœ… Enable HTTPS
5. âœ… Enjoy automatic deployments forever!

---

## Support

**Azure DevOps Documentation:**
- https://docs.microsoft.com/azure/devops/pipelines/

**Azure App Service Deployment:**
- https://docs.microsoft.com/azure/devops/pipelines/targets/webapp

**PHP on Azure:**
- https://docs.microsoft.com/azure/app-service/quickstart-php

---

## Summary

**Total Setup Time:** ~10 minutes
**Total Deployment Time:** ~5 minutes per app (or all in parallel)
**Monthly Cost:** \ (free tier)
**Future Deployments:** Automatic on git push

**You'll have all 11 apps deployed and working within 30 minutes!**

Good luck! ðŸš€
