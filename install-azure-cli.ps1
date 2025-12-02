# Azure CLI Installation Script
# Run this as Administrator

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "  Azure CLI Installation" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan

$installerPath = "$env:USERPROFILE\Downloads\AzureCLI.msi"

if (Test-Path $installerPath) {
    Write-Host "`nInstalling Azure CLI..." -ForegroundColor Yellow
    Write-Host "This will take 2-3 minutes..." -ForegroundColor Gray
    
    Start-Process msiexec.exe -Wait -ArgumentList "/I `"$installerPath`" /quiet"
    
    Write-Host "`n✓ Azure CLI installation complete!" -ForegroundColor Green
    Write-Host "`nPlease close and reopen PowerShell for changes to take effect." -ForegroundColor Yellow
    Write-Host "Then run: az --version" -ForegroundColor Cyan
} else {
    Write-Host "`n✗ Installer not found at: $installerPath" -ForegroundColor Red
    Write-Host "Downloading now..." -ForegroundColor Yellow
    
    Invoke-WebRequest -Uri "https://aka.ms/installazurecliwindows" -OutFile $installerPath
    
    Write-Host "`nInstalling Azure CLI..." -ForegroundColor Yellow
    Start-Process msiexec.exe -Wait -ArgumentList "/I `"$installerPath`" /quiet"
    
    Write-Host "`n✓ Azure CLI installation complete!" -ForegroundColor Green
    Write-Host "`nPlease close and reopen PowerShell for changes to take effect." -ForegroundColor Yellow
}

Write-Host "`n==========================================" -ForegroundColor Cyan
Write-Host "  Next Steps:" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "1. Close this PowerShell window" -ForegroundColor White
Write-Host "2. Open NEW PowerShell as Administrator" -ForegroundColor White
Write-Host "3. cd c:\Users\dell\Desktop\azure" -ForegroundColor White
Write-Host "4. az --version (to verify)" -ForegroundColor White
Write-Host "5. Follow IMMEDIATE_NEXT_STEPS.md" -ForegroundColor White
