# Azure Portal Deployment Guide (No Admin Rights Required)
# Deploy all 13 applications using Azure Portal web interface

## 🎯 DEPLOYMENT VIA AZURE PORTAL - Complete Guide

Since Azure CLI requires admin rights, we'll use the Azure Portal web interface instead.
Everything can be done through your browser - no admin rights needed!

---

## PHASE 1: CREATE INFRASTRUCTURE (20 minutes)

### Step 1: Login to Azure Portal
1. Open browser: https://portal.azure.com
2. Sign in with your Microsoft account
3. Verify you have active Azure credits

### Step 2: Create Resource Group
1. Click "Resource groups" (left menu)
2. Click "+ Create"
3. Fill in:
   - **Subscription**: Select your subscription
   - **Resource group**: `infinityloop-prod`
   - **Region**: `East US`
4. Click "Review + create"
5. Click "Create"

### Step 3: Create MySQL Database
1. Search "Azure Database for MySQL" in top search bar
2. Click "Azure Database for MySQL flexible servers"
3. Click "+ Create"
4. Fill in:
   - **Resource group**: infinityloop-prod
   - **Server name**: `infinityloop-mysql`
   - **Region**: East US
   - **MySQL version**: 8.0
   - **Compute + storage**: Click "Configure server"
     - Select "Burstable" tier
     - Select "B1ms" (1 vCore, 2 GB RAM)
     - Storage: 20 GB
     - Click "Save"
   - **Admin username**: `adminuser`
   - **Password**: Choose strong password (save it!)
   - **Confirm password**: Re-enter password
5. Click "Review + create"
6. Click "Create"
7. Wait 5-10 minutes for deployment

### Step 4: Create Databases
After MySQL server is created:
1. Go to the MySQL server resource
2. Click "Databases" (left menu)
3. Click "+ Add"
4. Create these databases (one by one):
   - company_backend
   - directory_listing
   - hotel_booking
   - job_portal
   - lms_marketplace
   - digital_marketplace
   - food_marketplace
   - news_portal
   - charity_website
   - pos_system
   - school_erp
   - ai_search

### Step 5: Configure MySQL Firewall
1. In MySQL server, click "Networking" (left menu)
2. Under "Firewall rules":
   - Check "Allow public access from any Azure service within Azure to this server"
   - Click "+ Add current client IP address"
3. Click "Save"

### Step 6: Create Storage Account
1. Search "Storage accounts" in top search bar
2. Click "+ Create"
3. Fill in:
   - **Resource group**: infinityloop-prod
   - **Storage account name**: `infinityloopstorage` (must be unique, all lowercase)
   - **Region**: East US
   - **Performance**: Standard
   - **Redundancy**: Locally-redundant storage (LRS)
4. Click "Review + create"
5. Click "Create"

### Step 7: Create App Service Plan
1. Search "App Service plans" in top search bar
2. Click "+ Create"
3. Fill in:
   - **Resource group**: infinityloop-prod
   - **Name**: `infinityloop-plan`
   - **Operating System**: Linux
   - **Region**: East US
   - **Pricing tier**: Click "Explore pricing plans"
     - Select "Production" tab
     - Select "B1" (Basic)
     - Click "Select"
4. Click "Review + create"
5. Click "Create"

---

## PHASE 2: CREATE WEB APPS (30 minutes)

For EACH of the following 12 apps, repeat these steps:

**App Names:**
1. infinityloop-api
2. infinityloop-directory
3. infinityloop-hotel
4. infinityloop-jobs
5. infinityloop-lms
6. infinityloop-marketplace
7. infinityloop-food
8. infinityloop-news
9. infinityloop-charity
10. infinityloop-pos
11. infinityloop-school
12. infinityloop-search

**Steps for each app:**
1. Search "App Services" in top search bar
2. Click "+ Create"
3. Fill in:
   - **Resource group**: infinityloop-prod
   - **Name**: [app name from list above]
   - **Publish**: Code
   - **Runtime stack**: PHP 8.2
   - **Operating System**: Linux
   - **Region**: East US
   - **App Service Plan**: infinityloop-plan (already created)
4. Click "Review + create"
5. Click "Create"
6. Wait 1-2 minutes
7. Repeat for next app

---

## PHASE 3: CONFIGURE WEB APPS (20 minutes)

For EACH web app created above:

1. Go to the Web App resource
2. Click "Configuration" (left menu under Settings)
3. Click "+ New application setting" for each of these:

```
Name: APP_ENV | Value: production
Name: APP_DEBUG | Value: false
Name: DB_CONNECTION | Value: mysql
Name: DB_HOST | Value: infinityloop-mysql.mysql.database.azure.com
Name: DB_PORT | Value: 3306
Name: DB_USERNAME | Value: adminuser
Name: DB_PASSWORD | Value: [your MySQL password]
```

**DB_DATABASE value for each app:**
- infinityloop-api → company_backend
- infinityloop-directory → directory_listing
- infinityloop-hotel → hotel_booking
- infinityloop-jobs → job_portal
- infinityloop-lms → lms_marketplace
- infinityloop-marketplace → digital_marketplace
- infinityloop-food → food_marketplace
- infinityloop-news → news_portal
- infinityloop-charity → charity_website
- infinityloop-pos → pos_system
- infinityloop-school → school_erp
- infinityloop-search → ai_search

4. Click "Save" at the top
5. Click "Continue" on the restart warning

---

## PHASE 4: DEPLOY APPLICATION CODE (Manual Method)

### Method 1: FTP Deployment (Easiest)

For each web app:

1. In Azure Portal, go to the Web App
2. Click "Deployment Center" (left menu)
3. Note the FTP credentials:
   - FTP hostname
   - Username
   - Password (click "Show Value")

4. Use FileZilla or WinSCP to connect:
   - Host: [FTP hostname]
   - Username: [from portal]
   - Password: [from portal]
   - Port: 21

5. Upload application files to `/site/wwwroot/`

### Method 2: GitHub Actions (Recommended for Frontend)

For the Next.js frontend:

1. Push code to GitHub (you have Git working):
```powershell
cd c:\Users\dell\Desktop\azure\company_website\company_website\Project\website
git init
git add .
git commit -m "Initial commit"
# Create repo on GitHub first at https://github.com/new
git remote add origin https://github.com/infinty-loop/company_website.git
git branch -M main
git push -u origin main
```

2. In Azure Portal, search "Static Web Apps"
3. Click "+ Create"
4. Fill in:
   - **Resource group**: infinityloop-prod
   - **Name**: infinityloop-frontend
   - **Plan type**: Free
   - **Region**: East US 2
   - **Source**: GitHub
   - Sign in to GitHub
   - Select: infinty-loop/company_website
   - Branch: main
   - Build Presets: Next.js
   - App location: `/company_website/Project/website`
   - Output location: `.next`
5. Click "Review + create"
6. Click "Create"

This will automatically deploy your Next.js app!

---

## PHASE 5: PREPARE DEPLOYMENT PACKAGES

Since FTP is tedious, let me create ZIP packages for you to upload:

### Automated Package Creation Script:

Save this as `create-deployment-packages.ps1`:

```powershell
$apps = @(
    @{Path="directory_listing_website\directory_listing_website\source code"; Name="infinityloop-directory"},
    @{Path="hotel_booking_reservation_system\hotel\hotel"; Name="infinityloop-hotel"},
    @{Path="job_portal\job_portal\source code"; Name="infinityloop-jobs"},
    @{Path="lms_marketplace\source_code\source code"; Name="infinityloop-lms"},
    @{Path="multi_vendor_digital_marketplace\multi_vendor_digital_marketplace"; Name="infinityloop-marketplace"},
    @{Path="multi_vendor_food_marketplace\Food_Marketplace"; Name="infinityloop-food"},
    @{Path="news_portal\news_portal"; Name="infinityloop-news"},
    @{Path="non_profit_charity_website\charity_project"; Name="infinityloop-charity"},
    @{Path="pos_system\POS System"; Name="infinityloop-pos"},
    @{Path="school_erp\ERPschool"; Name="infinityloop-school"},
    @{Path="search\ai-search-engine"; Name="infinityloop-search"}
)

$outputDir = "c:\Users\dell\Desktop\azure\deployment-packages"
New-Item -ItemType Directory -Path $outputDir -Force | Out-Null

foreach ($app in $apps) {
    Write-Host "Creating package for $($app.Name)..." -ForegroundColor Cyan
    $appPath = "c:\Users\dell\Desktop\azure\$($app.Path)"
    $zipFile = "$outputDir\$($app.Name).zip"
    
    if (Test-Path $appPath) {
        Compress-Archive -Path "$appPath\*" -DestinationPath $zipFile -Force
        Write-Host "  Created: $zipFile" -ForegroundColor Green
    } else {
        Write-Host "  Not found: $appPath" -ForegroundColor Red
    }
}

Write-Host "`nAll packages created in: $outputDir" -ForegroundColor Green
Write-Host "Upload these ZIP files to Azure Portal" -ForegroundColor Yellow
```

Run this to create all ZIP packages!

---

## PHASE 6: UPLOAD VIA AZURE PORTAL

For each Web App:

1. Go to the Web App in Azure Portal
2. Click "Advanced Tools" (left menu under Development Tools)
3. Click "Go →"
4. This opens Kudu (Azure App Service tools)
5. Click "Tools" → "Zip Push Deploy"
6. Drag and drop the corresponding ZIP file
7. Wait for upload to complete
8. Web app will automatically extract and restart

---

## ESTIMATED TIMELINE

- Phase 1 (Infrastructure): 20 minutes
- Phase 2 (Create Apps): 30 minutes  
- Phase 3 (Configuration): 20 minutes
- Phase 4 (Create Packages): 5 minutes
- Phase 5 (Upload): 30 minutes

**Total: ~2 hours** (but mostly clicking and waiting)

---

## COST MONITORING

1. Search "Cost Management + Billing" in Azure Portal
2. Click "Cost analysis"
3. Filter by "infinityloop-prod" resource group
4. View daily/monthly costs

---

## YOUR URLS AFTER DEPLOYMENT

Each app will be accessible at:
- https://infinityloop-api.azurewebsites.net
- https://infinityloop-directory.azurewebsites.net
- https://infinityloop-hotel.azurewebsites.net
- ... (and so on for all 12 apps)

Frontend:
- https://[random-name].azurestaticapps.net

---

## NEXT STEPS AFTER DEPLOYMENT

1. Test all URLs
2. Import database data (use MySQL Workbench or phpMyAdmin)
3. Configure custom domains (DNS_CONFIGURATION_GUIDE.md)
4. Enable SSL certificates (automatic in Azure)
5. Monitor costs daily

---

This is the complete no-CLI-needed deployment method!
Everything through Azure Portal web interface.
