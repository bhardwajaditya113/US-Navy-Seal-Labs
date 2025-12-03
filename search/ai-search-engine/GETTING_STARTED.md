# 🚀 GETTING STARTED - Your New Search Engine

## Welcome! You now have a production-ready search engine! 🎉

This guide will get you up and running in **5 minutes**.

---

## 📋 Prerequisites Check

Before starting, ensure you have:
- ✅ Windows, Linux, or macOS
- ✅ Python 3.9 or higher
- ✅ 4GB RAM minimum (8GB recommended)
- ✅ 10GB free disk space
- ✅ Internet connection (for crawling)

**Check Python version:**
```powershell
python --version
```
Should show: `Python 3.9.x` or higher

---

## 🎯 Quick Start (Choose Your Method)

### Method 1: Super Easy (Windows) ⭐ RECOMMENDED

1. **Double-click** `START.bat`
2. Choose option **6** (Install Requirements)
3. Wait for installation to complete
4. Choose option **1** (Complete Setup)
5. Choose option **4** (Start Both)
6. **Open browser**: http://localhost:5000

**Done!** You're searching! 🎉

---

### Method 2: Command Line (All Platforms)

**Step 1: Install Dependencies**
```powershell
pip install -r requirements.txt
```
Wait 2-3 minutes for installation.

**Step 2: Test Installation**
```powershell
python test_installation.py
```
Should show: "All tests passed!"

**Step 3: Setup Database**
```powershell
python start_search_engine.py --mode setup
```
Creates database and initializes system.

**Step 4: Start the Engine**
```powershell
python start_search_engine.py --mode all --max-pages 1000
```
Starts crawler + web interface.

**Step 5: Open Browser**
Navigate to: **http://localhost:5000**

**Done!** Start searching! 🎉

---

## 🎨 Your First Search

1. **Open**: http://localhost:5000
2. **Type**: "what is artificial intelligence"
3. **Press Enter** or click Search
4. **See**:
   - Query analysis (intent, keywords)
   - Instant answer (AI-powered)
   - Search results with badges
   - Related searches

---

## 📊 Understanding What's Happening

### During Setup
- Creates database (`search_engine.db`)
- Initializes tables
- Seeds initial URLs (Wikipedia, GitHub, etc.)
- Prepares search engine components

### During Crawling
- Discovers domains automatically
- Crawls web pages (respects robots.txt)
- Extracts content and links
- Indexes for search
- Continues until max-pages reached

### During Searching
- Analyzes your query (AI)
- Searches database (semantic + keyword)
- Ranks results (BM25 + AI + freshness)
- Generates instant answers
- Shows related searches

---

## 🔍 Try These Example Searches

### Questions (Get Instant Answers)
```
what is machine learning
how does bitcoin work
why is the sky blue
```

### Topics (Get Rich Results)
```
artificial intelligence
web development
climate change
```

### Informational
```
python tutorial
react components
sql joins
```

---

## 📈 Monitor Progress

### Check Crawler Status
```powershell
python start_search_engine.py --mode status
```

Shows:
- Total pages indexed
- Total domains
- Recent crawls
- System health

### View Logs
```powershell
# View last 50 lines
Get-Content search_engine.log -Tail 50
```

### Check Statistics API
Open in browser: http://localhost:5000/api/stats

---

## ⚙️ Common Tasks

### Start Just Web Interface (Search Only)
```powershell
python start_search_engine.py --mode web
```
Good for: Searching already indexed content

### Start Just Crawler (Index Pages)
```powershell
python start_search_engine.py --mode crawler --max-pages 5000
```
Good for: Background indexing

### Start Both (Recommended)
```powershell
python start_search_engine.py --mode all --max-pages 5000
```
Good for: Continuous operation

---

## 🎯 Customization Quick Tips

### Crawl More Pages
```powershell
# Crawl 10,000 pages
python start_search_engine.py --mode all --max-pages 10000
```

### Change Port
```powershell
# Use port 8080 instead
python start_search_engine.py --mode web --port 8080
```

### Speed Up Crawling
Edit `config.py`:
```python
CONCURRENT_REQUESTS = 3000  # More concurrent requests
CRAWL_DELAY = 0.1  # Shorter delay (be careful!)
```

### Improve AI Search
Install additional models:
```powershell
pip install sentence-transformers torch
```

---

## 🐛 Troubleshooting

### Problem: "Module not found"
**Solution:**
```powershell
pip install -r requirements.txt
```

### Problem: "Port already in use"
**Solution:**
```powershell
# Use different port
python start_search_engine.py --mode web --port 8080
```

### Problem: "No results found"
**Solution:**
- Wait for crawler to index pages (check logs)
- Or start crawler: `python start_search_engine.py --mode crawler`
- Check status: `python start_search_engine.py --mode status`

### Problem: "Database locked"
**Solution:**
```powershell
# Stop all instances, then restart
# Delete database if needed:
Remove-Item search_engine.db
python start_search_engine.py --mode setup
```

### Problem: "Slow search"
**Solution:**
- Ensure AI models loaded (check logs)
- Use SQLite for <10K pages, PostgreSQL for more
- Check system resources (RAM, CPU)

---

## 📚 Documentation Guide

### Quick Reference
- **QUICK_REFERENCE.md** - Command cheat sheet
- **START.bat** - Windows easy start

### Learning
- **README.md** - Complete overview
- **ENTERPRISE_GUIDE.md** - Deep dive
- **FEATURE_MATRIX.md** - vs Google/Perplexity/Baidu

### Summary
- **PROJECT_SUMMARY.md** - What was built
- **FEATURE_COMPARISON.md** - Feature list

---

## 🎓 Next Steps After Setup

### Day 1: Get Familiar
1. ✅ Complete setup (you're here!)
2. ✅ Try example searches
3. ✅ Explore the UI
4. ✅ Check statistics
5. ✅ Read logs

### Week 1: Build Index
1. Run crawler overnight (10K-100K pages)
2. Monitor progress daily
3. Test different queries
4. Tune ranking if needed

### Month 1: Scale Up
1. Increase to 1M+ pages
2. Optimize configuration
3. Consider PostgreSQL
4. Add custom domains

### Long Term: Production
1. Deploy on dedicated server
2. Set up monitoring
3. Regular backups
4. Load balancing

---

## 🌟 Pro Tips

### Tip 1: Start Small
Begin with 1,000 pages, then scale up gradually.

### Tip 2: Run Overnight
Let crawler run overnight for continuous indexing.

### Tip 3: Monitor Logs
Check `search_engine.log` regularly for insights.

### Tip 4: Use Filters
Date filters help find recent content quickly.

### Tip 5: Try Questions
Ask questions to get instant answers with AI.

### Tip 6: Backup Database
Regularly backup `search_engine.db` file.

---

## 🎯 Success Checklist

After following this guide, you should have:

- ✅ Installed all dependencies
- ✅ Run setup successfully
- ✅ Started the search engine
- ✅ Opened web interface at http://localhost:5000
- ✅ Performed your first search
- ✅ Seen instant answers
- ✅ Crawler is indexing pages
- ✅ Can check statistics

**If all checked, you're ready to go!** 🎉

---

## 📞 Need Help?

### Self-Service
1. **Run test**: `python test_installation.py`
2. **Check status**: `python start_search_engine.py --mode status`
3. **View logs**: `search_engine.log`
4. **Read docs**: Start with `README.md`

### Check These Files
- `QUICK_REFERENCE.md` - Command reference
- `ENTERPRISE_GUIDE.md` - Comprehensive guide
- `PROJECT_SUMMARY.md` - What's included

---

## 🎉 You Did It!

**Congratulations!** You now have:

✅ A fully functional search engine  
✅ AI-powered semantic search  
✅ Internet-wide crawler  
✅ Modern web interface  
✅ Production-ready system  

### What You Can Do Now

1. **Search**: Use it like Google
2. **Customize**: Modify for your needs
3. **Scale**: Grow to millions of pages
4. **Learn**: Understand search engines
5. **Build**: Create custom applications

---

## 🚀 Start Searching!

**Your search engine is ready at:**
# http://localhost:5000

**Have fun searching the internet!** 🌍🔍

---

## Quick Commands Reference

```powershell
# One-time setup
pip install -r requirements.txt
python start_search_engine.py --mode setup

# Daily use
python start_search_engine.py --mode all

# Check status
python start_search_engine.py --mode status

# Test installation
python test_installation.py

# Web only
python start_search_engine.py --mode web

# Crawler only
python start_search_engine.py --mode crawler --max-pages 5000
```

---

**Made with ❤️ - Now go discover the internet!**
