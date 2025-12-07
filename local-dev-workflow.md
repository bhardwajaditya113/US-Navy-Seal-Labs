# 🔧 Local Development Workflow

## Overview

This guide explains how to work on applications locally, test changes, and deploy to production with zero downtime.

---

## Local Development Setup

### 1. Clone Repository

```bash
git clone https://github.com/bhardwajaditya113/company_website.git
cd company_website
```

### 2. Set Up Local Environment

#### For Laravel Apps (Backend API, Hotel, Jobs, etc.)

```bash
# Navigate to app directory
cd company_website/Project/backend  # or any other Laravel app

# Install PHP dependencies
composer install

# Copy environment file
cp .env.example .env

# Generate application key
php artisan key:generate

# Configure database (use local MySQL or SQLite)
# Edit .env file with local database credentials

# Run migrations
php artisan migrate

# Start local server
php artisan serve
# App runs on http://localhost:8000
```

#### For Next.js Frontend

```bash
# Navigate to frontend
cd company_website/Project/website

# Install dependencies
npm install

# Configure environment
# Create .env.local with:
# NEXT_PUBLIC_API_URL=http://localhost:8000/api

# Start development server
npm run dev
# App runs on http://localhost:3000
```

---

## Development Workflow

### 1. Create Feature Branch

```bash
git checkout -b feature/your-feature-name
```

### 2. Make Changes

- Edit code in your local environment
- Test locally using `php artisan serve` or `npm run dev`
- Verify changes work as expected

### 3. Commit Changes

```bash
git add .
git commit -m "Description of your changes"
```

### 4. Push to GitHub

```bash
git push origin feature/your-feature-name
```

### 5. Create Pull Request (Optional)

- Go to GitHub
- Create pull request from feature branch to `main`
- Review changes
- Merge to `main` when ready

### 6. Automatic Deployment

When you push to `main` branch:

1. **Azure DevOps Pipeline Triggers**
   - Detects changes in your app's directory
   - Starts deployment process

2. **Deployment Process** (Zero-Downtime):
   ```
   Build → Test → Deploy to Staging → Health Check → Swap to Production
   ```

3. **Your Changes Go Live**
   - Typically 5-10 minutes after push
   - Zero downtime (users don't notice)
   - Automatic rollback if health check fails

---

## Testing Before Deployment

### Local Testing Checklist

- [ ] Code works locally
- [ ] No syntax errors
- [ ] Database migrations tested
- [ ] API endpoints tested
- [ ] Frontend displays correctly
- [ ] No console errors

### Staging Testing (After Deployment)

1. **Check Staging URL:**
   ```
   https://infinityloop-api-staging.azurewebsites.net
   ```

2. **Test Functionality:**
   - Verify all features work
   - Check database connections
   - Test API endpoints
   - Verify frontend integration

3. **If Issues Found:**
   - Fix locally
   - Push again
   - Pipeline will redeploy

---

## Working on Multiple Apps

### Scenario: You need to update API and Frontend

```bash
# 1. Update API
cd company_website/Project/backend
# Make changes
git add .
git commit -m "Update API endpoint"
git push origin main

# 2. Update Frontend (after API is deployed)
cd company_website/Project/website
# Make changes
git add .
git commit -m "Update frontend to use new API"
git push origin main
```

**Note:** Each app has its own pipeline, so they deploy independently.

---

## Database Migrations

### Local Development

```bash
# Create migration
php artisan make:migration create_example_table

# Run migrations
php artisan migrate

# Rollback if needed
php artisan migrate:rollback
```

### Production Deployment

Migrations run automatically during deployment:

1. Pipeline deploys to staging
2. Runs migrations on staging database
3. Swaps to production
4. Runs migrations on production database

**Important:** Always test migrations locally first!

---

## Environment Variables

### Local (.env)

```env
APP_ENV=local
APP_DEBUG=true
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_DATABASE=local_db
DB_USERNAME=root
DB_PASSWORD=
```

### Production (Azure App Settings)

Set via Azure Portal or CLI:

```powershell
az webapp config appsettings set `
    --name infinityloop-api `
    --resource-group infinityloop-prod `
    --settings APP_ENV="production" APP_DEBUG="false"
```

**Never commit `.env` files to Git!**

---

## Debugging Production Issues

### View Logs

```bash
# Real-time logs
az webapp log tail --name infinityloop-api --resource-group infinityloop-prod

# Download logs
az webapp log download --name infinityloop-api --resource-group infinityloop-prod
```

### SSH into App Service

```bash
az webapp ssh --name infinityloop-api --resource-group infinityloop-prod
```

### Check Deployment History

```bash
az webapp deployment list --name infinityloop-api --resource-group infinityloop-prod
```

---

## Rollback Strategy

### Automatic Rollback

If health check fails after swap, pipeline can:
- Automatically swap back to previous version
- Send notification
- Log error details

### Manual Rollback

```bash
# Swap staging back to production (if previous version is in staging)
az webapp deployment slot swap `
    --resource-group infinityloop-prod `
    --name infinityloop-api `
    --slot staging `
    --target-slot production
```

### Git Rollback

```bash
# Revert to previous commit
git revert HEAD
git push origin main
# Pipeline will redeploy previous version
```

---

## Best Practices

### 1. Small, Frequent Commits

✅ **Good:**
```bash
git commit -m "Add user authentication"
git commit -m "Update API endpoint"
```

❌ **Bad:**
```bash
git commit -m "Everything"
```

### 2. Test Before Pushing

- Always test locally first
- Use staging environment for integration testing
- Don't push broken code to `main`

### 3. Use Feature Branches

- Create branch for each feature
- Test thoroughly before merging
- Use pull requests for code review

### 4. Monitor Deployments

- Watch Azure DevOps pipeline logs
- Check application logs after deployment
- Monitor error rates

### 5. Database Changes

- Always create migrations
- Test migrations locally
- Backup production database before major changes

---

## Common Workflows

### Adding a New Feature

```bash
# 1. Create feature branch
git checkout -b feature/new-feature

# 2. Develop locally
# Make changes, test

# 3. Commit
git add .
git commit -m "Add new feature"

# 4. Push to GitHub
git push origin feature/new-feature

# 5. Create PR, review, merge to main
# 6. Automatic deployment happens
```

### Hotfix (Urgent Fix)

```bash
# 1. Create hotfix branch from main
git checkout -b hotfix/critical-bug

# 2. Fix issue
# Make minimal changes

# 3. Test quickly
# Verify fix works

# 4. Commit and push
git add .
git commit -m "Fix critical bug"
git push origin hotfix/critical-bug

# 5. Merge to main immediately
# 6. Deployment happens automatically
```

### Updating Dependencies

```bash
# 1. Update composer.json or package.json
# 2. Install locally
composer update  # or npm update

# 3. Test thoroughly
# 4. Commit
git add composer.json composer.lock
git commit -m "Update dependencies"
git push origin main

# 5. Pipeline will install updated dependencies during deployment
```

---

## Troubleshooting

### Issue: Changes Not Appearing After Deployment

**Check:**
1. Pipeline completed successfully?
2. Correct branch pushed?
3. Cache cleared? (pipeline does this automatically)
4. Browser cache? (hard refresh: Ctrl+F5)

### Issue: Database Migration Failed

**Solutions:**
1. Check migration syntax
2. Verify database connection
3. Check migration logs in pipeline
4. Manually run migration via SSH if needed

### Issue: Pipeline Fails

**Check:**
1. Pipeline logs in Azure DevOps
2. Syntax errors in code
3. Missing dependencies
4. Environment variables configured?

---

## Quick Commands Reference

```bash
# Local development
php artisan serve              # Start Laravel server
npm run dev                    # Start Next.js dev server
php artisan migrate            # Run migrations
composer install               # Install PHP dependencies
npm install                    # Install Node dependencies

# Git workflow
git status                     # Check changes
git add .                      # Stage all changes
git commit -m "Message"        # Commit changes
git push origin main           # Push to GitHub

# Azure CLI
az webapp log tail --name infinityloop-api --resource-group infinityloop-prod
az webapp restart --name infinityloop-api --resource-group infinityloop-prod
az webapp deployment list --name infinityloop-api --resource-group infinityloop-prod
```

---

## Summary

**Your Daily Workflow:**
1. Work locally → Test → Commit → Push
2. Pipeline automatically deploys
3. Changes go live in 5-10 minutes
4. Zero downtime for users

**That's it! Simple and automated! 🚀**

