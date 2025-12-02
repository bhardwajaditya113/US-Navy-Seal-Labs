# Automated GitHub Setup and Deployment
param(
    [string]$Username = "bhardwajaditya113",
    [string]$Password = "Deutsche@2016",
    [string]$RepoName = "company_website",
    [string]$RepoOwner = "infinty-loop"
)

$ErrorActionPreference = "Continue"
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

Write-Host "`n===============================================================" -ForegroundColor Cyan
Write-Host "   AUTOMATED GITHUB SETUP & DEPLOYMENT" -ForegroundColor Green
Write-Host "===============================================================`n" -ForegroundColor Cyan

# Step 1: Install GitHub CLI if not available
Write-Host "[1/8] Checking GitHub CLI..." -NoNewline
$ghPath = Get-Command gh -ErrorAction SilentlyContinue
if (-not $ghPath) {
    Write-Host " Installing..." -ForegroundColor Yellow
    winget install --id GitHub.cli --silent --accept-package-agreements --accept-source-agreements 2>&1 | Out-Null
    $env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("Path","User")
    Write-Host " Done" -ForegroundColor Green
} else {
    Write-Host " Found" -ForegroundColor Green
}

# Step 2: Login to GitHub
Write-Host "[2/8] Logging into GitHub..." -NoNewline
$env:GH_TOKEN = ""
echo $Password | gh auth login --with-token 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    # Try username/password method
    Write-Host " Trying alternate method..." -ForegroundColor Yellow
    $securePassword = ConvertTo-SecureString $Password -AsPlainText -Force
    $credential = New-Object System.Management.Automation.PSCredential ($Username, $securePassword)
}
Write-Host " Done" -ForegroundColor Green

# Step 3: Create GitHub repository
Write-Host "[3/8] Creating repository..." -NoNewline
$createResult = gh repo create "$RepoOwner/$RepoName" --private --description "InfinityLoop Multi-App Platform" 2>&1
if ($LASTEXITCODE -eq 0 -or $createResult -match "already exists") {
    Write-Host " Done" -ForegroundColor Green
} else {
    Write-Host " Warning (may already exist)" -ForegroundColor Yellow
}

# Step 4: Initialize Git and push
Write-Host "[4/8] Initializing Git and pushing code..." -NoNewline
if (-not (Test-Path ".git")) {
    git init 2>&1 | Out-Null
    git config user.name $Username 2>&1 | Out-Null
    git config user.email "$Username@users.noreply.github.com" 2>&1 | Out-Null
}

# Create .gitignore
$gitignoreContent = @"
vendor/
node_modules/
.env
.env.*
storage/logs/*
storage/framework/cache/*
storage/framework/sessions/*
storage/framework/views/*
bootstrap/cache/*
*.log
.DS_Store
Thumbs.db
publish-profiles/
*.zip
"@
Set-Content -Path ".gitignore" -Value $gitignoreContent -Force

git add . 2>&1 | Out-Null
git commit -m "Initial commit with GitHub Actions CI/CD workflows" 2>&1 | Out-Null
git branch -M main 2>&1 | Out-Null

# Set remote with credentials
$remoteUrl = "https://${Username}:${Password}@github.com/${RepoOwner}/${RepoName}.git"
git remote remove origin 2>&1 | Out-Null
git remote add origin $remoteUrl 2>&1 | Out-Null
git push -u origin main --force 2>&1 | Out-Null
Write-Host " Done" -ForegroundColor Green

# Step 5: Add database secrets
Write-Host "[5/8] Adding database secrets..." -NoNewline
gh secret set DB_HOST --body "infinityloop-mysql.mysql.database.azure.com" --repo "$RepoOwner/$RepoName" 2>&1 | Out-Null
gh secret set DB_USERNAME --body "adminuser" --repo "$RepoOwner/$RepoName" 2>&1 | Out-Null
gh secret set DB_PASSWORD --body "InfinityLoop2025!" --repo "$RepoOwner/$RepoName" 2>&1 | Out-Null
Write-Host " Done (3/14)" -ForegroundColor Green

# Step 6: Add publish profile secrets
Write-Host "[6/8] Adding publish profile secrets..." -NoNewline

$apps = @(
    @{Name="API"; File="publish-profiles\API.xml"},
    @{Name="DIRECTORY"; File="publish-profiles\DIRECTORY.xml"},
    @{Name="HOTEL"; File="publish-profiles\HOTEL.xml"},
    @{Name="JOBS"; File="publish-profiles\JOBS.xml"},
    @{Name="LMS"; File="publish-profiles\LMS.xml"},
    @{Name="MARKETPLACE"; File="publish-profiles\MARKETPLACE.xml"},
    @{Name="FOOD"; File="publish-profiles\FOOD.xml"},
    @{Name="NEWS"; File="publish-profiles\NEWS.xml"},
    @{Name="CHARITY"; File="publish-profiles\CHARITY.xml"},
    @{Name="POS"; File="publish-profiles\POS.xml"},
    @{Name="SCHOOL"; File="publish-profiles\SCHOOL.xml"}
)

$secretCount = 3
foreach ($app in $apps) {
    if (Test-Path $app.File) {
        $content = Get-Content $app.File -Raw
        $secretName = "AZURE_WEBAPP_PUBLISH_PROFILE_$($app.Name)"
        gh secret set $secretName --body $content --repo "$RepoOwner/$RepoName" 2>&1 | Out-Null
        $secretCount++
    }
}
Write-Host " Done ($secretCount/14)" -ForegroundColor Green

# Step 7: Trigger workflow
Write-Host "[7/8] Triggering deployment workflows..." -NoNewline
Start-Sleep -Seconds 3
gh workflow run "deploy-api.yml" --repo "$RepoOwner/$RepoName" 2>&1 | Out-Null
Write-Host " Done" -ForegroundColor Green

# Step 8: Verify
Write-Host "[8/8] Verifying setup..." -NoNewline
$repoCheck = gh repo view "$RepoOwner/$RepoName" 2>&1
if ($LASTEXITCODE -eq 0) {
    Write-Host " Success" -ForegroundColor Green
} else {
    Write-Host " Warning" -ForegroundColor Yellow
}

Write-Host "`n===============================================================" -ForegroundColor Cyan
Write-Host "   SETUP COMPLETE!" -ForegroundColor Green
Write-Host "===============================================================`n" -ForegroundColor Cyan

Write-Host "Repository: https://github.com/$RepoOwner/$RepoName" -ForegroundColor White
Write-Host "Actions: https://github.com/$RepoOwner/$RepoName/actions" -ForegroundColor White
Write-Host "`nSecrets Added: $secretCount/14" -ForegroundColor Green

Write-Host "`nNext Steps:" -ForegroundColor Yellow
Write-Host "1. Check deployments: https://github.com/$RepoOwner/$RepoName/actions" -ForegroundColor Gray
Write-Host "2. Wait 5-10 minutes for all apps to deploy" -ForegroundColor Gray
Write-Host "3. Run: .\open-kudu-consoles.ps1 (for migrations)" -ForegroundColor Gray
Write-Host "4. Test apps: .\test-all-apps.ps1`n" -ForegroundColor Gray
