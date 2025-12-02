# Azure DNS Setup - INSTANT Propagation (Like AWS Route 53)

## This is the AWS-equivalent method for Azure!

Azure DNS = AWS Route 53
Same instant propagation within Azure's network!

---

## Step 1: Create Azure DNS Zone (FREE)

Run this now:

```powershell
# Refresh PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")

# Create DNS zone in Azure
az network dns zone create --resource-group infinityloop-prod --name infinityloop.online
```

---

## Step 2: Add All DNS Records to Azure DNS

```powershell
# Add CNAME records for backend apps
az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name api --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name api --cname infinityloop-api.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name directory --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name directory --cname infinityloop-directory.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name hotel --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name hotel --cname infinityloop-hotel.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name jobs --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name jobs --cname infinityloop-jobs.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name lms --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name lms --cname infinityloop-lms.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name marketplace --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name marketplace --cname infinityloop-marketplace.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name food --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name food --cname infinityloop-food.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name news --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name news --cname infinityloop-news.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name charity --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name charity --cname infinityloop-charity.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name pos --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name pos --cname infinityloop-pos.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name school --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name school --cname infinityloop-school.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name search --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name search --cname infinityloop-search.azurewebsites.net

az network dns record-set cname create --resource-group infinityloop-prod --zone-name infinityloop.online --name www --ttl 300
az network dns record-set cname set-record --resource-group infinityloop-prod --zone-name infinityloop.online --record-set-name www --cname ashy-ocean-0c236150f.3.azurestaticapps.net

# Add A record for root domain
az network dns record-set a create --resource-group infinityloop-prod --zone-name infinityloop.online --name @ --ttl 300
# We'll get the IP for Static Web App and add it
```

---

## Step 3: Get Azure Nameservers

After creating the DNS zone, Azure will give you nameservers:

```powershell
az network dns zone show --resource-group infinityloop-prod --name infinityloop.online --query nameServers
```

You'll get something like:
```
[
  "ns1-01.azure-dns.com.",
  "ns2-01.azure-dns.net.",
  "ns3-01.azure-dns.org.",
  "ns4-01.azure-dns.info."
]
```

---

## Step 4: Update Nameservers in BigRock (ONE TIME, 2-4 hours)

This is the ONLY time you wait (just like AWS):

1. Login to BigRock
2. Go to Domain Management → Nameservers
3. Change from BigRock nameservers to Azure nameservers (from step 3)
4. Save

**This takes 2-4 hours** (one-time setup, like AWS)

---

## Step 5: After Nameservers Propagate

Once nameservers are changed (verify at https://dnschecker.org):

**ALL future DNS changes are INSTANT!** (Just like AWS Route 53!)

You can add/modify/delete records in Azure DNS and they work within seconds.

---

## Benefits (Same as AWS):
✅ Instant DNS changes (after initial nameserver switch)
✅ Free for first 25 hosted zones
✅ Integrated with Azure services
✅ No need to login to BigRock again
✅ Manage everything from Azure CLI/Portal
✅ Better performance globally
✅ Built-in monitoring

---

## Cost:
- **Azure DNS Zone**: $0.50/month per zone
- **DNS Queries**: $0.40 per million queries (first 1 billion queries/month)
- **Your cost**: ~$0.50-1.00/month (negligible for your $1000 credit)

---

**This is EXACTLY what AWS does with Route 53!**

Want me to set this up now? (Takes 5 minutes + 2-4 hours for nameserver propagation)
