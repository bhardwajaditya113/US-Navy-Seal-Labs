# GitHub Actions CI/CD Setup Guide

## ✅ What's Already Done

1. **MySQL Database** - Created and ready
   - Host: `infinityloop-mysql.mysql.database.azure.com`
   - All 11 databases created

2. **GitHub Workflows** - 11 workflow files created in `.github/workflows/`
   - Each app has its own deployment pipeline
   - Triggers on push to main branch
   - Builds, tests, and deploys automatically

3. **Publish Profiles** - Downloaded to `publish-profiles/` folder
   - Contains deployment credentials for all 11 apps

## 📋 Setup Steps (5 Minutes)

### Step 1: Create/Connect GitHub Repository

```powershell
# If repository doesn't exist on GitHub, create it at:
# https://github.com/new
# Repository name: company_website
# Owner: infinty-loop

# Then initialize and push:
git init
git add .
git commit -m "Initial commit with GitHub Actions workflows"
git branch -M main
git remote add origin https://github.com/infinty-loop/company_website.git
git push -u origin main
```

### Step 2: Add GitHub Secrets

Go to: https://github.com/infinty-loop/company_website/settings/secrets/actions

Click **"New repository secret"** and add these 14 secrets:

#### Database Secrets (3):
```
Name: DB_HOST
Value: infinityloop-mysql.mysql.database.azure.com

Name: DB_USERNAME
Value: adminuser

Name: DB_PASSWORD
Value: InfinityLoop2025!
```

#### Azure Publish Profile Secrets (11):

For each app, copy the **entire XML content** from the corresponding file in `publish-profiles/` folder:

```
1. AZURE_WEBAPP_PUBLISH_PROFILE_API
   → Copy contents of: publish-profiles/API.xml

2. AZURE_WEBAPP_PUBLISH_PROFILE_DIRECTORY
   → Copy contents of: publish-profiles/DIRECTORY.xml

3. AZURE_WEBAPP_PUBLISH_PROFILE_HOTEL
   → Copy contents of: publish-profiles/HOTEL.xml

4. AZURE_WEBAPP_PUBLISH_PROFILE_JOBS
   → Copy contents of: publish-profiles/JOBS.xml

5. AZURE_WEBAPP_PUBLISH_PROFILE_LMS
   → Copy contents of: publish-profiles/LMS.xml

6. AZURE_WEBAPP_PUBLISH_PROFILE_MARKETPLACE
   → Copy contents of: publish-profiles/MARKETPLACE.xml

7. AZURE_WEBAPP_PUBLISH_PROFILE_FOOD
   → Copy contents of: publish-profiles/FOOD.xml

8. AZURE_WEBAPP_PUBLISH_PROFILE_NEWS
   → Copy contents of: publish-profiles/NEWS.xml

9. AZURE_WEBAPP_PUBLISH_PROFILE_CHARITY
   → Copy contents of: publish-profiles/CHARITY.xml

10. AZURE_WEBAPP_PUBLISH_PROFILE_POS
    → Copy contents of: publish-profiles/POS.xml

11. AZURE_WEBAPP_PUBLISH_PROFILE_SCHOOL
    → Copy contents of: publish-profiles/SCHOOL.xml
```

### Step 3: Trigger First Deployment

**Option A: Automatic (Recommended)**
```powershell
# Make any small change and push
echo "# InfinityLoop Multi-App Platform" > README.md
git add README.md
git commit -m "Trigger first deployment"
git push origin main
```

**Option B: Manual**
1. Go to: https://github.com/infinty-loop/company_website/actions
2. Select any workflow (e.g., "Deploy API App")
3. Click "Run workflow" → "Run workflow"

### Step 4: Monitor Deployments

1. Go to: https://github.com/infinty-loop/company_website/actions
2. Watch all 11 workflows execute
3. Each takes ~3-5 minutes
4. Green checkmark = Success ✅

### Step 5: Run Database Migrations

After deployments complete, run migrations for each app via Kudu console:

```powershell
# Use this script to open all Kudu consoles
.\open-kudu-consoles.ps1

# Or manually visit each:
# https://infinityloop-api.scm.azurewebsites.net/newui/webssh
# https://infinityloop-directory.scm.azurewebsites.net/newui/webssh
# etc...

# Then run in each console:
cd /home/site/wwwroot
php artisan migrate --force
```

## 🚀 How It Works

### Automatic Deployment Triggers

Each workflow monitors specific paths:

- **API App** → Watches `company_website/company_website/Project/**`
- **Directory App** → Watches `directory_listing_website/directory_listing_website/source code/**`
- **Hotel App** → Watches `hotel_booking_reservation_system/hotel/hotel/**`
- And so on...

### Deployment Process

1. Code pushed to GitHub
2. GitHub Actions detects changed files
3. Runs appropriate workflows
4. Builds Laravel app (Composer, .env, keys)
5. Creates ZIP package
6. Deploys to Azure Web App
7. App automatically restarts

### Manual Deployment

Trigger any app deployment manually:
```powershell
# Commit empty change to trigger specific app
git commit --allow-empty -m "Deploy API app"
git push origin main
```

Or use GitHub UI:
- Go to Actions tab
- Select workflow
- Click "Run workflow"

## 📊 Benefits of GitHub Actions

✅ **Automatic** - Deploy on every push
✅ **Fast** - 3-5 minutes per app
✅ **Reliable** - Consistent build environment
✅ **Free** - 2,000 minutes/month on GitHub Free
✅ **Traceable** - Full deployment logs
✅ **Rollback** - Easy to revert commits
✅ **Parallel** - All apps can deploy simultaneously

## 🔧 Testing

After first deployment:
```powershell
.\test-all-apps.ps1
```

Expected result:
```
✅ infinityloop-api - Working
✅ infinityloop-directory - Working
✅ infinityloop-hotel - Working
... (all 11 apps)
```

## 🌐 Next Steps

1. **DNS Configuration** - Run `.\configure-dns.ps1`
2. **Custom Domains** - Bind domains after DNS propagation
3. **HTTPS** - Enable SSL certificates
4. **Monitoring** - Setup Application Insights

## 💡 Pro Tips

**Speed up deployments:**
- Use build caching (already configured)
- Exclude tests/ and node_modules/ (already done)
- Deploy only changed apps (automatic)

**Troubleshooting:**
- Check workflow logs in GitHub Actions tab
- Verify secrets are added correctly
- Ensure publish profiles haven't expired

**Best practices:**
- Use feature branches for development
- Deploy to main branch only
- Review deployment logs regularly
- Keep secrets secure

## 📞 Support

If deployment fails:
1. Check GitHub Actions logs
2. Verify all 14 secrets are added
3. Confirm Azure apps are running
4. Check Kudu logs at: https://{app-name}.scm.azurewebsites.net

---

**Total Setup Time:** 5-10 minutes
**Deployment Time:** 3-5 minutes per app
**Total Time to Production:** ~15 minutes

🎉 **Ready to deploy!**
