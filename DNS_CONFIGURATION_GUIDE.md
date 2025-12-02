# DNS Configuration Guide for infinityloop.online

## Overview

This guide will help you configure DNS records for your domain `infinityloop.online` to point to your Azure resources.

---

## Prerequisites

- Access to your domain registrar (where you purchased infinityloop.online)
- Azure resources deployed (run `deploy-all-apps.ps1` first)

---

## Step 1: Get Azure Resource URLs

After running the deployment script, note down these URLs from Azure Portal:

### Static Web App (Frontend)

1. Go to Azure Portal → Static Web Apps → infinityloop-frontend
2. Copy the URL (e.g., `happy-sea-123abc.2.azurestaticapps.net`)

### Web App URLs (Backend & Apps)

All your web apps will have URLs like:

- `infinityloop-api.azurewebsites.net`
- `infinityloop-directory.azurewebsites.net`
- `infinityloop-hotel.azurewebsites.net`
- etc.

---

## Step 2: Configure DNS Records

Log in to your domain registrar (e.g., GoDaddy, Namecheap, Cloudflare, etc.) and add these DNS records:

### A. Root Domain (infinityloop.online)

**For Static Web Apps:**

1. In Azure Portal → Static Web Apps → infinityloop-frontend → Custom domains
2. Click "Add" → Enter "infinityloop.online"
3. Azure will provide you with:
   - TXT record for verification
   - CNAME or A record for routing

**Add these records at your domain registrar:**

| Type  | Name | Value                                  | TTL  |
| ----- | ---- | -------------------------------------- | ---- |
| TXT   | @    | (verification code from Azure)         | 3600 |
| CNAME | @    | happy-sea-123abc.2.azurestaticapps.net | 3600 |

**Note:** Some registrars don't allow CNAME for root domain. In that case:

1. Use ALIAS record (if supported)
2. Or use A record pointing to Static Web App IP

---

### B. API Subdomain (api.infinityloop.online)

| Type  | Name | Value                              | TTL  |
| ----- | ---- | ---------------------------------- | ---- |
| CNAME | api  | infinityloop-api.azurewebsites.net | 3600 |

---

### C. Application Subdomains

Add CNAME records for each application:

| Type  | Name        | Value                                      | TTL  |
| ----- | ----------- | ------------------------------------------ | ---- |
| CNAME | directory   | infinityloop-directory.azurewebsites.net   | 3600 |
| CNAME | hotel       | infinityloop-hotel.azurewebsites.net       | 3600 |
| CNAME | jobs        | infinityloop-jobs.azurewebsites.net        | 3600 |
| CNAME | lms         | infinityloop-lms.azurewebsites.net         | 3600 |
| CNAME | marketplace | infinityloop-marketplace.azurewebsites.net | 3600 |
| CNAME | food        | infinityloop-food.azurewebsites.net        | 3600 |
| CNAME | news        | infinityloop-news.azurewebsites.net        | 3600 |
| CNAME | charity     | infinityloop-charity.azurewebsites.net     | 3600 |
| CNAME | pos         | infinityloop-pos.azurewebsites.net         | 3600 |
| CNAME | school      | infinityloop-school.azurewebsites.net      | 3600 |
| CNAME | search      | infinityloop-search.azurewebsites.net      | 3600 |

---

## Step 3: Verify DNS Records in Azure

After adding DNS records, configure custom domains in Azure:

### For Static Web App (Frontend):

```powershell
# Already done in Azure Portal UI
# SSL certificate will be automatically provisioned
```

### For each Web App:

```powershell
# Add custom domain to each web app
az webapp config hostname add `
    --webapp-name infinityloop-api `
    --resource-group infinityloop-prod `
    --hostname api.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-directory `
    --resource-group infinityloop-prod `
    --hostname directory.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-hotel `
    --resource-group infinityloop-prod `
    --hostname hotel.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-jobs `
    --resource-group infinityloop-prod `
    --hostname jobs.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-lms `
    --resource-group infinityloop-prod `
    --hostname lms.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-marketplace `
    --resource-group infinityloop-prod `
    --hostname marketplace.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-food `
    --resource-group infinityloop-prod `
    --hostname food.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-news `
    --resource-group infinityloop-prod `
    --hostname news.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-charity `
    --resource-group infinityloop-prod `
    --hostname charity.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-pos `
    --resource-group infinityloop-prod `
    --hostname pos.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-school `
    --resource-group infinityloop-prod `
    --hostname school.infinityloop.online

az webapp config hostname add `
    --webapp-name infinityloop-search `
    --resource-group infinityloop-prod `
    --hostname search.infinityloop.online
```

---

## Step 4: Enable SSL Certificates (FREE)

Azure provides FREE SSL certificates for custom domains!

### For Static Web Apps:

- SSL is automatically enabled ✓

### For Web Apps:

```powershell
# Create free managed certificate for each domain
az webapp config ssl bind `
    --certificate-type Managed `
    --name infinityloop-api `
    --resource-group infinityloop-prod `
    --hostname api.infinityloop.online

# Repeat for each subdomain
$apps = @("directory", "hotel", "jobs", "lms", "marketplace", "food", "news", "charity", "pos", "school", "search")
foreach ($app in $apps) {
    az webapp config ssl bind `
        --certificate-type Managed `
        --name "infinityloop-$app" `
        --resource-group infinityloop-prod `
        --hostname "$app.infinityloop.online"
}
```

---

## Step 5: Verify DNS Propagation

DNS changes can take 1-48 hours to propagate. Check status:

### Windows PowerShell:

```powershell
# Check root domain
nslookup infinityloop.online

# Check subdomains
nslookup api.infinityloop.online
nslookup directory.infinityloop.online
nslookup hotel.infinityloop.online
```

### Online Tools:

- https://dnschecker.org/
- https://www.whatsmydns.net/

---

## Step 6: Test Your Domains

After DNS propagation, test each domain:

1. **https://infinityloop.online** → Company Website (Next.js)
2. **https://api.infinityloop.online** → API Backend (Laravel)
3. **https://directory.infinityloop.online** → Directory Listing
4. **https://hotel.infinityloop.online** → Hotel Booking
5. **https://jobs.infinityloop.online** → Job Portal
6. **https://lms.infinityloop.online** → LMS Marketplace
7. **https://marketplace.infinityloop.online** → Digital Marketplace
8. **https://food.infinityloop.online** → Food Marketplace
9. **https://news.infinityloop.online** → News Portal
10. **https://charity.infinityloop.online** → Charity Website
11. **https://pos.infinityloop.online** → POS System
12. **https://school.infinityloop.online** → School ERP
13. **https://search.infinityloop.online** → AI Search Engine

---

## Common DNS Configurations by Registrar

### GoDaddy:

1. Go to Domain Settings → DNS Management
2. Add records in "DNS Records" section
3. Type: CNAME, Host: subdomain, Points to: Azure URL

### Namecheap:

1. Go to Domain List → Manage → Advanced DNS
2. Add records in "Host Records" section
3. Type: CNAME, Host: subdomain, Value: Azure URL

### Cloudflare:

1. Go to DNS → Records
2. Add CNAME record
3. Name: subdomain, Content: Azure URL
4. Proxy status: DNS only (orange cloud OFF for initial setup)

### Google Domains:

1. Go to DNS → Custom records
2. Host name: subdomain
3. Type: CNAME
4. Data: Azure URL

---

## Troubleshooting

### Issue: DNS not resolving

**Solution:** Wait 24-48 hours for full propagation, clear DNS cache:

```powershell
ipconfig /flushdns
```

### Issue: SSL certificate error

**Solution:** Ensure DNS is fully propagated before binding SSL certificate

### Issue: Custom domain not verified in Azure

**Solution:** Check TXT record is added correctly at domain registrar

### Issue: 404 error on subdomain

**Solution:** Ensure CNAME points to correct azurewebsites.net URL

---

## DNS Configuration Complete! ✅

Once all DNS records are configured and propagated:

- ✅ All 13 applications accessible via custom domains
- ✅ FREE SSL certificates on all domains
- ✅ Professional appearance for your startup
- ✅ Ready to deploy application code!

**Next Step:** Deploy application code using the deployment guides.
