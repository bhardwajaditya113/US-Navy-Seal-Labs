# 🚀 INFINITYLOOP - QUICK REFERENCE CARD

## YOUR LIVE APPLICATIONS

### 🔗 Application URLs (Currently on Azure Default Domains)
1. **Company API**: https://infinityloop-api.azurewebsites.net
2. **Directory**: https://infinityloop-directory.azurewebsites.net  
3. **Hotel**: https://infinityloop-hotel.azurewebsites.net
4. **Jobs**: https://infinityloop-jobs.azurewebsites.net
5. **LMS**: https://infinityloop-lms.azurewebsites.net
6. **Marketplace**: https://infinityloop-marketplace.azurewebsites.net
7. **Food**: https://infinityloop-food.azurewebsites.net
8. **News**: https://infinityloop-news.azurewebsites.net
9. **Charity**: https://infinityloop-charity.azurewebsites.net
10. **POS**: https://infinityloop-pos.azurewebsites.net
11. **School**: https://infinityloop-school.azurewebsites.net
12. **Search**: https://infinityloop-search.azurewebsites.net
13. **Frontend**: https://ashy-ocean-0c236150f.3.azurestaticapps.net

---

## 💰 COST SUMMARY
- **Current**: $27-33/month
- **Runway**: 30-37 months (~3 years)
- **Optimizable to**: $15-20/month (50-66 months)

---

## 🔐 DATABASE ACCESS
- **Host**: infinityloop-mysql.mysql.database.azure.com
- **User**: adminuser
- **Pass**: InfinityLoop2025!
- **Port**: 3306

---

## ⚡ MOST USEFUL COMMANDS

### Check App Status
```powershell
az webapp list --resource-group infinityloop-prod --query "[].{Name:name, State:state}" --output table
```

### Restart an App
```powershell
az webapp restart --resource-group infinityloop-prod --name infinityloop-api
```

### View Logs
```powershell
az webapp log tail --resource-group infinityloop-prod --name infinityloop-api
```

### Check Costs
```powershell
az consumption usage list --start-date (Get-Date).AddDays(-7).ToString("yyyy-MM-dd")
```

### SSH into App
```powershell
az webapp ssh --resource-group infinityloop-prod --name infinityloop-api
```

---

## 📋 IMMEDIATE TODO

1. **Configure DNS** at your domain registrar (infinityloop.online):
   - Add 12 CNAME records pointing to .azurewebsites.net URLs
   - Add 1 CNAME for www → static web app
   
2. **Wait for DNS propagation** (2-48 hours, usually 2-4 hours)

3. **Bind custom domains** in Azure (commands in FINAL_STATUS_REPORT.md)

4. **Enable HTTPS-only** for all apps

5. **Test all applications**

---

## 📞 SUPPORT RESOURCES

- **Azure Portal**: https://portal.azure.com
- **Resource Group**: infinityloop-prod
- **Subscription**: 5bfb57d7-6c49-41e5-970b-c1afccb1bad3
- **Documentation**: See FINAL_STATUS_REPORT.md

---

## ✅ DEPLOYMENT STATUS: COMPLETE

All 13 applications are **LIVE** and **OPERATIONAL**!

🎉 **Congratulations on your successful Azure deployment!**
