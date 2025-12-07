#!/bin/bash
AZURE_DEVOPS_URL="https://dev.azure.com/infinityloop-devops/InfinityLoop/_git/InfinityLoop"
cd /home/bhardwajaditya113/Desktop/company_website
git remote remove azure-devops 2>/dev/null || true
git remote add azure-devops "$AZURE_DEVOPS_URL" 2>/dev/null || true
CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "main")
echo "Pushing $CURRENT_BRANCH to Azure DevOps..."
git push azure-devops "$CURRENT_BRANCH" || echo "Push failed - may need authentication"
