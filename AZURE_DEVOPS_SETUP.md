# Azure DevOps Pipelines Setup Guide

All 11 pipeline YAML files have been created in the `azure-pipelines/` folder.

## Quick Setup Steps:

### 1. Create Azure DevOps Organization (One-time)
1. Go to https://dev.azure.com
2. Sign in with: bhardwajaditya113@gmail.com
3. Click "Create new organization"
4. Name it: `infinityloop-devops`
5. Click "Continue"

### 2. Create Project
1. Click "New project"
2. Project name: `InfinityLoop`
3. Visibility: Private
4. Click "Create"

### 3. Import GitHub Repository
1. In your new project, go to "Repos"
2. Click "Import repository"
3. Repository URL: https://github.com/bhardwajaditya113/company_website
4. Click "Import"

### 4. Create Service Connection
1. Go to "Project Settings" (bottom left)
2. Under "Pipelines", click "Service connections"
3. Click "New service connection"
4. Select "Azure Resource Manager"
5. Select "Service principal (automatic)"
6. Choose your subscription: "Azure subscription 1"
7. Resource group: `infinityloop-prod`
8. Service connection name: `Azure-ServiceConnection`
9. Check "Grant access permission to all pipelines"
10. Click "Save"

### 5. Create Pipelines (Do this 11 times)

For each app, create a pipeline:

**API App:**
1. Go to "Pipelines" → "New pipeline"
2. Select "Azure Repos Git"
3. Select your repository
4. Select "Existing Azure Pipelines YAML file"
5. Path: `/azure-pipelines/api-pipeline.yml`
6. Click "Continue" then "Run"

**Repeat for all 11 apps:**
- `/azure-pipelines/directory-pipeline.yml`
- `/azure-pipelines/hotel-pipeline.yml`
- `/azure-pipelines/jobs-pipeline.yml`
- `/azure-pipelines/lms-pipeline.yml`
- `/azure-pipelines/marketplace-pipeline.yml`
- `/azure-pipelines/food-pipeline.yml`
- `/azure-pipelines/news-pipeline.yml`
- `/azure-pipelines/charity-pipeline.yml`
- `/azure-pipelines/pos-pipeline.yml`
- `/azure-pipelines/school-pipeline.yml`

## Benefits:
- ✅ 1800 free build minutes per month
- ✅ Automatic deployment on push to main branch
- ✅ Better timeout handling than GitHub Actions
- ✅ Native Azure integration
- ✅ Parallel deployments

## After Setup:
All pipelines will automatically run when you push changes to the main branch. Each app will deploy independently when its folder changes.
