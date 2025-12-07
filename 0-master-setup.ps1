# ============================================
# Master Setup Script - Complete Azure Deployment
# Orchestrates the entire deployment process
# ============================================

param(
    [Parameter(Mandatory=$true)]
    [string]$SubscriptionId,
    
    [Parameter(Mandatory=$true)]
    [string]$MySQLPassword,
    
    [Parameter(Mandatory=$false)]
    [string]$ResourceGroup = "infinityloop-prod",
    
    [Parameter(Mandatory=$false)]
    [string]$Location = "eastus",
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipReset = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipInfrastructure = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipDomains = $false,
    
    [Parameter(Mandatory=$false)]
    [switch]$SkipDeployment = $false
)

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  INFINITYLOOP AZURE MASTER SETUP" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "This script will:" -ForegroundColor Yellow
Write-Host "1. Reset Azure (delete all resources)" -ForegroundColor White
Write-Host "2. Deploy infrastructure" -ForegroundColor White
Write-Host "3. Configure domains" -ForegroundColor White
Write-Host "4. Deploy applications" -ForegroundColor White
Write-Host "5. Generate pipeline files" -ForegroundColor White
Write-Host "`nEstimated time: 1-2 hours" -ForegroundColor Cyan

$confirm = Read-Host "`nContinue? (y/n)"
if ($confirm -ne "y" -and $confirm -ne "Y") {
    Write-Host "Cancelled." -ForegroundColor Yellow
    exit
}

$scriptRoot = $PSScriptRoot
$errors = @()

# Step 1: Reset Azure
if (-not $SkipReset) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  STEP 1: RESET AZURE" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
    
    try {
        & "$scriptRoot\1-reset-azure.ps1" -SubscriptionId $SubscriptionId
        if ($LASTEXITCODE -ne 0) {
            $errors += "Step 1: Reset Azure failed"
        }
        Write-Host "`nWaiting 2 minutes for deletions to process..." -ForegroundColor Yellow
        Start-Sleep -Seconds 120
    } catch {
        $errors += "Step 1: Reset Azure error - $_"
        Write-Host "Error in Step 1: $_" -ForegroundColor Red
    }
} else {
    Write-Host "`nSkipping Step 1: Reset Azure" -ForegroundColor Yellow
}

# Step 2: Deploy Infrastructure
if (-not $SkipInfrastructure) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  STEP 2: DEPLOY INFRASTRUCTURE" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
    
    try {
        & "$scriptRoot\2-deploy-infrastructure.ps1" `
            -SubscriptionId $SubscriptionId `
            -MySQLPassword $MySQLPassword `
            -ResourceGroup $ResourceGroup `
            -Location $Location
        
        if ($LASTEXITCODE -ne 0) {
            $errors += "Step 2: Deploy Infrastructure failed"
        }
    } catch {
        $errors += "Step 2: Deploy Infrastructure error - $_"
        Write-Host "Error in Step 2: $_" -ForegroundColor Red
    }
} else {
    Write-Host "`nSkipping Step 2: Deploy Infrastructure" -ForegroundColor Yellow
}

# Step 3: Configure Domains
if (-not $SkipDomains) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  STEP 3: CONFIGURE DOMAINS" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
    
    try {
        & "$scriptRoot\3-configure-domains.ps1" -ResourceGroup $ResourceGroup
        if ($LASTEXITCODE -ne 0) {
            $errors += "Step 3: Configure Domains failed"
        }
        
        Write-Host "`n⚠ IMPORTANT: Configure DNS records now!" -ForegroundColor Yellow
        Write-Host "See dns-config.json for DNS records to add in your domain provider." -ForegroundColor White
        $dnsConfirm = Read-Host "`nHave you configured DNS records? (y/n)"
        if ($dnsConfirm -ne "y" -and $dnsConfirm -ne "Y") {
            Write-Host "⚠ Continuing, but DNS must be configured for domains to work." -ForegroundColor Yellow
        }
    } catch {
        $errors += "Step 3: Configure Domains error - $_"
        Write-Host "Error in Step 3: $_" -ForegroundColor Red
    }
} else {
    Write-Host "`nSkipping Step 3: Configure Domains" -ForegroundColor Yellow
}

# Step 4: Deploy Applications
if (-not $SkipDeployment) {
    Write-Host "`n========================================" -ForegroundColor Cyan
    Write-Host "  STEP 4: DEPLOY APPLICATIONS" -ForegroundColor Cyan
    Write-Host "========================================`n" -ForegroundColor Cyan
    
    try {
        & "$scriptRoot\4-deploy-apps.ps1" -ResourceGroup $ResourceGroup
        if ($LASTEXITCODE -ne 0) {
            $errors += "Step 4: Deploy Applications failed"
        }
    } catch {
        $errors += "Step 4: Deploy Applications error - $_"
        Write-Host "Error in Step 4: $_" -ForegroundColor Red
    }
} else {
    Write-Host "`nSkipping Step 4: Deploy Applications" -ForegroundColor Yellow
}

# Step 5: Generate Pipeline Files
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  STEP 5: GENERATE PIPELINE FILES" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

try {
    & "$scriptRoot\generate-all-pipelines.ps1"
    if ($LASTEXITCODE -ne 0) {
        $errors += "Step 5: Generate Pipeline Files failed"
    }
} catch {
    $errors += "Step 5: Generate Pipeline Files error - $_"
    Write-Host "Error in Step 5: $_" -ForegroundColor Red
}

# Step 6: Verify Deployment
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  STEP 6: VERIFY DEPLOYMENT" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

try {
    & "$scriptRoot\6-verify-deployment.ps1" -ResourceGroup $ResourceGroup
} catch {
    Write-Host "Verification had issues, but continuing..." -ForegroundColor Yellow
}

# Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  SETUP SUMMARY" -ForegroundColor Cyan
Write-Host "========================================`n" -ForegroundColor Cyan

if ($errors.Count -eq 0) {
    Write-Host "✓ All steps completed successfully!" -ForegroundColor Green
} else {
    Write-Host "⚠ Some steps had errors:" -ForegroundColor Yellow
    foreach ($error in $errors) {
        Write-Host "  - $error" -ForegroundColor Red
    }
}

Write-Host "`nNext Steps:" -ForegroundColor Cyan
Write-Host "1. Configure DNS records (see dns-config.json)" -ForegroundColor White
Write-Host "2. Set up Azure DevOps pipelines (see QUICK_START_AZURE.md)" -ForegroundColor White
Write-Host "3. Deploy frontend to Static Web Apps (see QUICK_START_AZURE.md)" -ForegroundColor White
Write-Host "4. Test all applications" -ForegroundColor White
Write-Host "5. Set up cost monitoring and alerts" -ForegroundColor White

Write-Host "`nDocumentation:" -ForegroundColor Cyan
Write-Host "- START_HERE_AZURE.md - Complete guide" -ForegroundColor White
Write-Host "- QUICK_START_AZURE.md - Step-by-step instructions" -ForegroundColor White
Write-Host "- local-dev-workflow.md - Daily development workflow" -ForegroundColor White

Write-Host "`n========================================" -ForegroundColor Green
Write-Host "  SETUP COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Green

