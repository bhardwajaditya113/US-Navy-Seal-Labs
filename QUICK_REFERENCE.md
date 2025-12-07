# 📋 Quick Reference Card

## Essential Commands

### Azure CLI Login & Setup
```bash
az login
az account set --subscription "YOUR-SUBSCRIPTION-ID"
az account show  # Verify current subscription
```

### Master Setup (All-in-One)
```powershell
.\0-master-setup.ps1 `
    -SubscriptionId "YOUR-SUB-ID" `
    -MySQLPassword "YourSecurePassword123!"
```

### Individual Steps
```powershell
# Step 1: Reset Azure
.\1-reset-azure.ps1 -SubscriptionId "YOUR-SUB-ID"

# Step 2: Deploy Infrastructure
.\2-deploy-infrastructure.ps1 -SubscriptionId "YOUR-SUB-ID" -MySQLPassword "Pass123!"

# Step 3: Configure Domains
.\3-configure-domains.ps1

# Step 4: Deploy Apps
.\4-deploy-apps.ps1

# Step 5: Generate Pipelines
.\generate-all-pipelines.ps1

# Step 6: Verify
.\6-verify-deployment.ps1
```

---

## Application URLs

| App | Production URL | Custom Domain |
|-----|---------------|---------------|
| Frontend | Static Web App | infinityloop.online |
| API | infinityloop-api.azurewebsites.net | api.infinityloop.online |
| Directory | infinityloop-directory.azurewebsites.net | directory.infinityloop.online |
| Hotel | infinityloop-hotel.azurewebsites.net | hotel.infinityloop.online |
| Jobs | infinityloop-jobs.azurewebsites.net | jobs.infinityloop.online |
| LMS | infinityloop-lms.azurewebsites.net | lms.infinityloop.online |
| Marketplace | infinityloop-marketplace.azurewebsites.net | marketplace.infinityloop.online |
| Food | infinityloop-food.azurewebsites.net | food.infinityloop.online |
| News | infinityloop-news.azurewebsites.net | news.infinityloop.online |
| Charity | infinityloop-charity.azurewebsites.net | charity.infinityloop.online |
| POS | infinityloop-pos.azurewebsites.net | pos.infinityloop.online |
| School | infinityloop-school.azurewebsites.net | school.infinityloop.online |

---

## Monitoring Commands

### Check Costs
```bash
# Last 7 days
az consumption usage list \
  --start-date $(date -d '7 days ago' +%Y-%m-%d) \
  --end-date $(date +%Y-%m-%d)

# Last 30 days
az consumption usage list \
  --start-date $(date -d '30 days ago' +%Y-%m-%d) \
  --end-date $(date +%Y-%m-%d)
```

### View Logs
```bash
# Real-time logs
az webapp log tail \
  --name infinityloop-api \
  --resource-group infinityloop-prod

# Download logs
az webapp log download \
  --name infinityloop-api \
  --resource-group infinityloop-prod
```

### Check App Status
```bash
# App status
az webapp show \
  --name infinityloop-api \
  --resource-group infinityloop-prod \
  --query "state" -o tsv

# List all apps
az webapp list \
  --resource-group infinityloop-prod \
  --query "[].{Name:name, State:state, URL:defaultHostName}" -o table
```

### Restart App
```bash
az webapp restart \
  --name infinityloop-api \
  --resource-group infinityloop-prod
```

---

## Database Commands

### Connect to MySQL
```bash
az mysql flexible-server connect \
  --name infinityloop-mysql \
  --resource-group infinityloop-prod \
  --admin-user adminuser
```

### List Databases
```bash
az mysql flexible-server db list \
  --server-name infinityloop-mysql \
  --resource-group infinityloop-prod
```

### Backup Database
```bash
az mysql flexible-server backup list \
  --resource-group infinityloop-prod \
  --server-name infinityloop-mysql
```

---

## Deployment Commands

### Manual Deployment
```bash
# Create ZIP
cd company_website/Project/backend
zip -r deploy.zip .

# Deploy to staging
az webapp deployment source config-zip \
  --resource-group infinityloop-prod \
  --name infinityloop-api \
  --slot staging \
  --src deploy.zip

# Swap to production
az webapp deployment slot swap \
  --resource-group infinityloop-prod \
  --name infinityloop-api \
  --slot staging \
  --target-slot production
```

### Run Migrations
```bash
az webapp ssh \
  --name infinityloop-api \
  --resource-group infinityloop-prod \
  --command "cd /home/site/wwwroot && php artisan migrate --force"
```

### Clear Cache
```bash
az webapp ssh \
  --name infinityloop-api \
  --resource-group infinityloop-prod \
  --command "cd /home/site/wwwroot && php artisan cache:clear && php artisan config:clear"
```

---

## Git Workflow

### Daily Development
```bash
# Work locally
cd company_website/Project/backend
# Make changes
php artisan serve  # Test locally

# Commit and push
git add .
git commit -m "Your changes"
git push origin main

# Pipeline automatically deploys in 5-10 minutes!
```

### Check Deployment Status
```bash
# View deployment history
az webapp deployment list \
  --name infinityloop-api \
  --resource-group infinityloop-prod

# View active deployment
az webapp deployment show \
  --name infinityloop-api \
  --resource-group infinityloop-prod
```

---

## Troubleshooting

### App Not Responding
```bash
# Check status
az webapp show --name infinityloop-api --resource-group infinityloop-prod

# Restart
az webapp restart --name infinityloop-api --resource-group infinityloop-prod

# Check logs
az webapp log tail --name infinityloop-api --resource-group infinityloop-prod
```

### Database Connection Issues
```bash
# Check firewall rules
az mysql flexible-server firewall-rule list \
  --resource-group infinityloop-prod \
  --name infinityloop-mysql

# Check app settings
az webapp config appsettings list \
  --name infinityloop-api \
  --resource-group infinityloop-prod
```

### High Costs
```bash
# Check costs
az consumption usage list \
  --start-date $(date -d '30 days ago' +%Y-%m-%d)

# Check resource usage
az monitor metrics list \
  --resource /subscriptions/YOUR-SUB/resourceGroups/infinityloop-prod/providers/Microsoft.Web/sites/infinityloop-api
```

---

## Important URLs

- **Azure Portal:** https://portal.azure.com
- **Azure DevOps:** https://dev.azure.com/infinityloop-devops
- **Cost Management:** https://portal.azure.com/#blade/Microsoft_Azure_CostManagement
- **App Services:** https://portal.azure.com/#blade/HubsExtension/BrowseResource/resourceType/Microsoft.Web%2Fsites

---

## Configuration Files

- `azure-config.json` - Infrastructure configuration
- `dns-config.json` - DNS records configuration
- `azure-pipelines/*.yml` - CI/CD pipeline files

---

## Quick Troubleshooting

| Issue | Solution |
|-------|----------|
| App not deploying | Check Azure DevOps pipeline logs |
| DNS not working | Wait 24-48 hours, verify DNS records |
| SSL not working | Wait 24-48 hours for auto-provisioning |
| High costs | Check Cost Management dashboard |
| Database error | Verify firewall rules and credentials |
| Pipeline failing | Check service connection in Azure DevOps |

---

## Cost Targets

- **Target:** $18-23/month
- **Alert at:** $25/month (50% of $50 budget)
- **Warning at:** $40/month (80% of $50 budget)
- **Critical at:** $50/month (100% of $50 budget)

---

## Support Resources

- **Azure Docs:** https://docs.microsoft.com/azure
- **Azure CLI Docs:** https://docs.microsoft.com/cli/azure
- **Laravel Docs:** https://laravel.com/docs
- **Stack Overflow:** https://stackoverflow.com/questions/tagged/azure

---

*Keep this reference handy for daily operations!*
