# Quick deployment status checker
$apps = @("api", "directory", "hotel", "jobs", "lms", "marketplace", "food", "news", "charity", "pos", "school")

Write-Host "`nChecking deployment status..." -ForegroundColor Cyan

foreach ($app in $apps) {
    $url = "https://infinityloop-$app.azurewebsites.net"
    Write-Host "infinityloop-$app : " -NoNewline
    
    try {
        $response = Invoke-WebRequest -Uri $url -TimeoutSec 10 -UseBasicParsing -ErrorAction Stop
        $size = $response.Content.Length
        
        if ($size -eq 4554) {
            Write-Host "Default page (not deployed)" -ForegroundColor Yellow
        } elseif ($size -gt 10000) {
            Write-Host "DEPLOYED ($size bytes)" -ForegroundColor Green
        } else {
            Write-Host "Unknown ($size bytes)" -ForegroundColor Gray
        }
    } catch {
        Write-Host "Error/Timeout" -ForegroundColor Red
    }
}
