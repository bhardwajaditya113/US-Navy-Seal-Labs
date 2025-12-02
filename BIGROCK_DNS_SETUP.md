# BigRock DNS Configuration for infinityloop.online

## Step-by-Step Instructions for BigRock

### 1. Login to BigRock
1. Go to https://www.bigrock.in
2. Click "Login" (top right)
3. Enter your credentials

### 2. Access DNS Management
1. After login, go to **"My Account"** → **"Manage Orders"**
2. Find **infinityloop.online** in your domain list
3. Click **"Manage"** next to the domain
4. Click **"DNS Management"** or **"Manage DNS"**
5. You'll see existing DNS records (A, CNAME, MX, etc.)

### 3. Add CNAME Records for Backend APIs

Click **"Add Record"** and add these one by one:

| Type  | Host/Name    | Points To/Value                           | TTL  |
|-------|--------------|-------------------------------------------|------|
| CNAME | api          | infinityloop-api.azurewebsites.net       | 3600 |
| CNAME | directory    | infinityloop-directory.azurewebsites.net | 3600 |
| CNAME | hotel        | infinityloop-hotel.azurewebsites.net     | 3600 |
| CNAME | jobs         | infinityloop-jobs.azurewebsites.net      | 3600 |
| CNAME | lms          | infinityloop-lms.azurewebsites.net       | 3600 |
| CNAME | marketplace  | infinityloop-marketplace.azurewebsites.net| 3600 |
| CNAME | food         | infinityloop-food.azurewebsites.net      | 3600 |
| CNAME | news         | infinityloop-news.azurewebsites.net      | 3600 |
| CNAME | charity      | infinityloop-charity.azurewebsites.net   | 3600 |
| CNAME | pos          | infinityloop-pos.azurewebsites.net       | 3600 |
| CNAME | school       | infinityloop-school.azurewebsites.net    | 3600 |
| CNAME | search       | infinityloop-search.azurewebsites.net    | 3600 |
| CNAME | www          | ashy-ocean-0c236150f.3.azurestaticapps.net | 3600 |

**Important Notes:**
- In **"Host/Name"** field, enter ONLY the subdomain (e.g., "api", NOT "api.infinityloop.online")
- In **"Points To"** field, enter the full Azure URL
- **TTL**: Use 3600 (1 hour) or leave as default
- Make sure to add the **trailing dot** if BigRock requires it: `infinityloop-api.azurewebsites.net.`

### 4. Configure Root Domain (@)

For the root domain (infinityloop.online), BigRock typically requires an A record:

**Option A - Get Azure Static Web App IP (Recommended):**
1. Wait, I'll help you get the IP address using Azure CLI
2. Then add an A record pointing to that IP

**Option B - CNAME Flattening (if BigRock supports it):**
- Type: CNAME
- Host: @ (or leave blank)
- Points To: ashy-ocean-0c236150f.3.azurestaticapps.net

### 5. Save Changes
1. Click **"Save"** or **"Update"** after adding each record
2. BigRock may ask for confirmation - confirm all changes

### 6. Verify DNS Records
After saving, you should see all your CNAME records in the DNS management panel.

---

## DNS Propagation Time
- **BigRock typical propagation**: 2-6 hours
- **Maximum**: 48 hours
- **Check status**: Use https://dnschecker.org

---

## After DNS Propagates (2-6 hours)

Once your DNS records are live, run the automated binding script I've created:

```powershell
cd C:\Users\dell\Desktop\azure
.\bind-custom-domains.ps1
```

This script will automatically:
- Verify DNS propagation
- Bind all 12 subdomains to your Laravel apps
- Bind infinityloop.online and www to your frontend
- Enable HTTPS-only mode
- Configure FREE SSL certificates

---

## Troubleshooting BigRock Issues

### Issue: "Host field doesn't accept subdomain"
**Solution**: Enter only the subdomain name without the main domain
- ✅ Correct: `api`
- ❌ Wrong: `api.infinityloop.online`

### Issue: "CNAME record conflicts with existing record"
**Solution**: 
1. Check if there's already an A record for the subdomain
2. Delete the conflicting A record first
3. Then add the CNAME record

### Issue: "Trailing dot required"
**Solution**: Add a dot at the end of the target URL
- Example: `infinityloop-api.azurewebsites.net.` (with dot)

### Issue: "Root domain CNAME not allowed"
**Solution**: Use A record instead
1. Get IP from Azure Static Web App
2. Add A record for @ pointing to that IP

---

## BigRock Support
If you face issues:
- **Phone**: 1800-212-2582 (Toll-free in India)
- **Email**: support@bigrock.com
- **Chat**: Available on BigRock website

---

## Verification Commands

After adding DNS records in BigRock, verify from your local machine:

```powershell
# Check CNAME records
nslookup api.infinityloop.online
nslookup directory.infinityloop.online
nslookup www.infinityloop.online

# Or use dig (if available)
Resolve-DnsName api.infinityloop.online -Type CNAME
```

Expected output should show the Azure URL.

---

## Quick Checklist

- [ ] Logged into BigRock account
- [ ] Accessed DNS Management for infinityloop.online
- [ ] Added 12 CNAME records for backend subdomains
- [ ] Added CNAME record for www
- [ ] Configured root domain (@ or blank)
- [ ] Saved all changes
- [ ] Waited 2-6 hours for DNS propagation
- [ ] Verified DNS with nslookup
- [ ] Run bind-custom-domains.ps1 script
- [ ] Tested all URLs with HTTPS

---

**Next Action**: Go to BigRock now and add the DNS records. Once done, let me know and I'll help you verify and bind the domains in Azure!
