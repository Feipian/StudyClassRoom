@echo off
REM Quick test to see if backend is responding

echo Testing backend health endpoint...
echo.

REM Try using curl (if available in PowerShell/Windows 10+)
powershell -NoProfile -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/health' -TimeoutSec 3 -ErrorAction Stop; Write-Host 'SUCCESS: Backend is responding!' -ForegroundColor Green; Write-Host 'Status: '$response.StatusCode; Write-Host 'Response: '$response.Content } catch { Write-Host 'FAILED: Backend not responding' -ForegroundColor Red; Write-Host 'Error: '$_.Exception.Message }"

echo.
echo If that failed, the backend is NOT responding at http://localhost:8080/health
echo.
pause
