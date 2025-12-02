# DNS Configuration for infinityloop.online

## Step 1: Add DNS Records at Your Domain Registrar

Login to your domain registrar (where you bought infinityloop.online) and add these records:

### CNAME Records for Backend Apps (Subdomains)
```
Type    Name          Value/Target                              TTL
----    ----          ------------                              ---
CNAME   api           infinityloop-api.azurewebsites.net       3600
CNAME   directory     infinityloop-directory.azurewebsites.net 3600
CNAME   hotel         infinityloop-hotel.azurewebsites.net     3600
CNAME   jobs          infinityloop-jobs.azurewebsites.net      3600
CNAME   lms           infinityloop-lms.azurewebsites.net       3600
CNAME   marketplace   infinityloop-marketplace.azurewebsites.net 3600
CNAME   food          infinityloop-food.azurewebsites.net      3600
CNAME   news          infinityloop-news.azurewebsites.net      3600
CNAME   charity       infinityloop-charity.azurewebsites.net   3600
CNAME   pos           infinityloop-pos.azurewebsites.net       3600
CNAME   school        infinityloop-school.azurewebsites.net    3600
CNAME   search        infinityloop-search.azurewebsites.net    3600
```

### CNAME Record for Frontend (www)
```
Type    Name    Value/Target                                    TTL
----    ----    ------------                                    ---
CNAME   www     ashy-ocean-0c236150f.3.azurestaticapps.net    3600
```

### Root Domain (@) - Choose ONE option:

**Option A - CNAME (if your registrar supports CNAME flattening):**
```
CNAME   @       ashy-ocean-0c236150f.3.azurestaticapps.net
```

**Option B - ALIAS/ANAME (if available):**
```
ALIAS   @       ashy-ocean-0c236150f.3.azurestaticapps.net
```

**Option C - A Record (fallback):**
First get the IP address, then add A record:
```
A       @       [IP_ADDRESS_FROM_AZURE]
```

---

## Step 2: Wait for DNS Propagation
- Typical time: 2-4 hours
- Maximum: 48 hours
- Check status: https://dnschecker.org

---

## Step 3: Bind Custom Domains in Azure

After DNS propagates, run these commands:

### For Laravel Backend Apps:
```powershell
# Set PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Bind custom domains
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-api --hostname api.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-directory --hostname directory.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-hotel --hostname hotel.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-jobs --hostname jobs.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-lms --hostname lms.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-marketplace --hostname marketplace.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-food --hostname food.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-news --hostname news.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-charity --hostname charity.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-pos --hostname pos.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-school --hostname school.infinityloop.online
az webapp config hostname add --resource-group infinityloop-prod --webapp-name infinityloop-search --hostname search.infinityloop.online

# Enable HTTPS-only
$apps = @("infinityloop-api", "infinityloop-directory", "infinityloop-hotel", "infinityloop-jobs", "infinityloop-lms", "infinityloop-marketplace", "infinityloop-food", "infinityloop-news", "infinityloop-charity", "infinityloop-pos", "infinityloop-school", "infinityloop-search")
foreach ($app in $apps) {
    az webapp update --resource-group infinityloop-prod --name $app --https-only true
}
```

### For Next.js Frontend (Static Web App):
```powershell
# Bind root domain
az staticwebapp hostname set --name infinityloop-frontend --resource-group infinityloop-prod --hostname infinityloop.online

# Bind www subdomain
az staticwebapp hostname set --name infinityloop-frontend --resource-group infinityloop-prod --hostname www.infinityloop.online
```

---

## Step 4: Verify SSL Certificates

Azure automatically provisions FREE managed SSL certificates for custom domains.

Check certificate status:
```powershell
az webapp config ssl list --resource-group infinityloop-prod
```

---

## Final URLs After Configuration:

### Main Website (Frontend):
- https://infinityloop.online
- https://www.infinityloop.online

### Backend APIs:
- https://api.infinityloop.online
- https://directory.infinityloop.online
- https://hotel.infinityloop.online
- https://jobs.infinityloop.online
- https://lms.infinityloop.online
- https://marketplace.infinityloop.online
- https://food.infinityloop.online
- https://news.infinityloop.online
- https://charity.infinityloop.online
- https://pos.infinityloop.online
- https://school.infinityloop.online
- https://search.infinityloop.online

---

## Troubleshooting:

**"Hostname already assigned to another app":**
```powershell
# Remove hostname from old app first
az webapp config hostname delete --resource-group infinityloop-prod --webapp-name OLD_APP_NAME --hostname subdomain.infinityloop.online
```

**"CNAME record not found":**
- Verify DNS records at registrar
- Wait longer for DNS propagation
- Check with: `nslookup api.infinityloop.online`

**SSL Certificate not provisioned:**
- Wait 10-15 minutes after binding domain
- Ensure DNS is correctly configured
- Check: `az webapp config ssl list --resource-group infinityloop-prod`

---

## DNS Configuration by Popular Registrars:

### GoDaddy:
1. Login → My Products → DNS
2. Click "Add" under Records
3. Select "CNAME" from dropdown
4. Enter Name (e.g., "api") and Value (target URL)

### Namecheap:
1. Login → Domain List → Manage
2. Advanced DNS tab
3. Add New Record → CNAME
4. Enter Host (e.g., "api") and Value

### Cloudflare:
1. Login → Select domain
2. DNS tab → Add record
3. Type: CNAME, Name: api, Target: infinityloop-api.azurewebsites.net
4. **Important**: Set Proxy status to "DNS only" (gray cloud)

### Google Domains:
1. Login → My domains → Manage
2. DNS tab
3. Custom resource records
4. Name: api, Type: CNAME, Data: infinityloop-api.azurewebsites.net

---

**IMPORTANT**: The .azurewebsites.net URLs will continue to work even after you set up custom domains. They're permanent fallback URLs.
