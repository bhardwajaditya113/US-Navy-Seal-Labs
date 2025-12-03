# Quick Deploy - Deploy API App Manually
$AZ_PATH = "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd"

$appName = "infinityloop-api"
$appPath = "C:\Users\dell\Desktop\azure\company_website\company_website\Project\backend"
$dbName = "company_backend"

Write-Host "`n=== QUICK DEPLOY: $appName ===" -ForegroundColor Cyan

if (-not (Test-Path $appPath)) {
    Write-Host "Error: Path not found: $appPath" -ForegroundColor Red
    exit 1
}

# Create temp directory
$tempDir = "$env:TEMP\azure-deploy-quick"
if (Test-Path $tempDir) { Remove-Item $tempDir -Recurse -Force }
New-Item -ItemType Directory -Path $tempDir -Force | Out-Null

Write-Host "[1/7] Copying files (excluding node_modules, vendor)..." -NoNewline
# Function to copy directory excluding specific folders
function Copy-Filtered {
    param($Source, $Dest)
    Get-ChildItem -Path $Source -File | Copy-Item -Destination $Dest -Force
    Get-ChildItem -Path $Source -Directory | Where-Object { 
        $_.Name -notin @('node_modules', 'vendor', '.git', '.next', 'tests') 
    } | ForEach-Object {
        $newDest = Join-Path $Dest $_.Name
        New-Item -ItemType Directory -Path $newDest -Force | Out-Null
        Copy-Filtered -Source $_.FullName -Dest $newDest
    }
}
Copy-Filtered -Source $appPath -Dest $tempDir
# Ensure storage directories exist
$storDirs = @('storage\app\public', 'storage\framework\cache', 'storage\framework\sessions', 'storage\framework\views', 'storage\logs')
foreach ($dir in $storDirs) { New-Item -ItemType Directory -Path "$tempDir\$dir" -Force | Out-Null }
Write-Host " Done" -ForegroundColor Green

Write-Host "[2/7] Creating .env..." -NoNewline
$envContent = @"
APP_NAME=InfinityLoop
APP_ENV=production
APP_KEY=
APP_DEBUG=false
APP_URL=https://$appName.azurewebsites.net

LOG_CHANNEL=stack
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=infinityloop-mysql.mysql.database.azure.com
DB_PORT=3306
DB_DATABASE=$dbName
DB_USERNAME=adminuser
DB_PASSWORD=InfinityLoop2025!

BROADCAST_DRIVER=log
CACHE_DRIVER=file
FILESYSTEM_DRIVER=local
QUEUE_CONNECTION=sync
SESSION_DRIVER=file
SESSION_LIFETIME=120
"@
Set-Content -Path "$tempDir\.env" -Value $envContent -Force
Write-Host " Done" -ForegroundColor Green

Write-Host "[3/7] Skipping Composer (Azure will install)..." -NoNewline
# Azure App Service will automatically run composer install on deployment
# when it detects composer.json. We skip it here to keep the ZIP small.
if (Test-Path "$tempDir\vendor") {
    Remove-Item "$tempDir\vendor" -Recurse -Force
}
Write-Host " Done" -ForegroundColor Green

Write-Host "[4/7] Setting placeholder key..." -NoNewline
# Set a temporary key - will be regenerated on Azure after composer install
$envPath = "$tempDir\.env"
$envContent = Get-Content $envPath -Raw
$randomBytes = -join ((1..32) | ForEach-Object { '{0:X2}' -f (Get-Random -Maximum 256) })
$envContent = $envContent -replace 'APP_KEY=', "APP_KEY=base64:$randomBytes"
Set-Content -Path $envPath -Value $envContent -NoNewline
Write-Host " Done" -ForegroundColor Green

Write-Host "[5/7] Creating ZIP..." -NoNewline
$zipPath = "$env:TEMP\deploy-quick.zip"
if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Add-Type -Assembly 'System.IO.Compression.FileSystem'
[System.IO.Compression.ZipFile]::CreateFromDirectory($tempDir, $zipPath, 'Fastest', $false)
$zipSize = [math]::Round((Get-Item $zipPath).Length / 1MB, 2)
Write-Host " Done ($zipSize MB)" -ForegroundColor Green

Write-Host "[6/7] Deploying to Azure..." -NoNewline
$deployResult = & $AZ_PATH webapp deploy `
    --resource-group infinityloop-prod `
    --name $appName `
    --src-path $zipPath `
    --type zip `
    --async false 2>&1

if ($LASTEXITCODE -eq 0) {
    Write-Host " Done" -ForegroundColor Green
} else {
    Write-Host " Failed" -ForegroundColor Red
    Write-Host "Error: $deployResult" -ForegroundColor Red
    exit 1
}

Write-Host "[7/7] Restarting app..." -NoNewline
& $AZ_PATH webapp restart --name $appName --resource-group infinityloop-prod 2>&1 | Out-Null
Write-Host " Done" -ForegroundColor Green

# Cleanup
Remove-Item $tempDir -Recurse -Force -ErrorAction SilentlyContinue
Remove-Item $zipPath -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "Deployment complete!" -ForegroundColor Green
Write-Host "Test: https://$appName.azurewebsites.net" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next: Run migrations script" -ForegroundColor Yellow
