@echo off
echo ==========================================
echo Azure CLI Quick Setup
echo ==========================================
echo.

REM Check if Azure CLI is installed
if exist "C:\Program Files (x86)\Microsoft SDKs\Azure\CLI2\wbin\az.cmd" (
    echo Azure CLI found!
    set "AZURE_CLI_PATH=C:\Program Files (x86)\Microsoft SDKs\Azure\CLI2\wbin"
) else if exist "C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin\az.cmd" (
    echo Azure CLI found!
    set "AZURE_CLI_PATH=C:\Program Files\Microsoft SDKs\Azure\CLI2\wbin"
) else (
    echo Azure CLI not found in standard locations
    echo Installing now...
    msiexec.exe /I "%USERPROFILE%\Downloads\AzureCLI.msi" /quiet
    timeout /t 180
    set "AZURE_CLI_PATH=C:\Program Files (x86)\Microsoft SDKs\Azure\CLI2\wbin"
)

echo.
echo Adding Azure CLI to PATH...
set "PATH=%AZURE_CLI_PATH%;%PATH%"

echo Adding Git to PATH...
set "PATH=C:\Program Files\Git\cmd;%PATH%"

echo.
echo ==========================================
echo Verifying Installation
echo ==========================================
echo.

call az --version
echo.
git --version
echo.
composer --version

echo.
echo ==========================================
echo All tools verified!
echo ==========================================
echo.
echo Next step: Login to Azure
echo Run: az login
echo.
pause
