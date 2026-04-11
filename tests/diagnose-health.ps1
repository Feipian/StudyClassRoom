#!/usr/bin/env powershell
# Comprehensive Backend Health Diagnostics

Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "BACKEND HEALTH DIAGNOSTICS" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Check if port 8080 is in use
Write-Host "[1] Checking if port 8080 is in use..." -ForegroundColor Yellow
$portInUse = netstat -ano | Select-String ":8080"
if ($portInUse) {
    Write-Host "    [OK] Something is listening on port 8080" -ForegroundColor Green
    Write-Host "    Details: $portInUse" -ForegroundColor Gray
} else {
    Write-Host "    [FAIL] Nothing listening on port 8080!" -ForegroundColor Red
    Write-Host "    Action: Backend is NOT running" -ForegroundColor Red
}
Write-Host ""

# Step 2: Try to call the health endpoint
Write-Host "[2] Attempting to call http://localhost:8080/health..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/health" -TimeoutSec 5 -ErrorAction Stop
    Write-Host "    [OK] Health endpoint responded!" -ForegroundColor Green
    Write-Host "    Status Code: $($response.StatusCode)" -ForegroundColor Green
    Write-Host "    Response: $($response.Content)" -ForegroundColor Green
} catch {
    Write-Host "    [FAIL] Could not reach health endpoint!" -ForegroundColor Red
    Write-Host "    Error: $($_.Exception.Message)" -ForegroundColor Red
}
Write-Host ""

# Step 3: Check backend directory
Write-Host "[3] Checking backend directory..." -ForegroundColor Yellow
$backendDir = "C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
if (Test-Path $backendDir) {
    Write-Host "    [OK] Backend directory exists: $backendDir" -ForegroundColor Green
} else {
    Write-Host "    [FAIL] Backend directory NOT found!" -ForegroundColor Red
}
Write-Host ""

# Step 4: Check .env file
Write-Host "[4] Checking .env file..." -ForegroundColor Yellow
$envFile = "$backendDir\.env"
if (Test-Path $envFile) {
    Write-Host "    [OK] .env file exists" -ForegroundColor Green
    $envContent = Get-Content $envFile
    if ($envContent -match "JWT_SECRET") {
        Write-Host "    [OK] JWT_SECRET is configured in .env" -ForegroundColor Green
    } else {
        Write-Host "    [FAIL] JWT_SECRET NOT found in .env!" -ForegroundColor Red
    }
} else {
    Write-Host "    [FAIL] .env file NOT found!" -ForegroundColor Red
}
Write-Host ""

# Step 5: Check executable
Write-Host "[5] Checking backend executable..." -ForegroundColor Yellow
$exePath = "$backendDir\cmd\server\classroom-server.exe"
if (Test-Path $exePath) {
    $fileSize = (Get-Item $exePath).Length / 1MB
    Write-Host "    [OK] Executable exists: $exePath" -ForegroundColor Green
    Write-Host "    Size: $([Math]::Round($fileSize, 2)) MB" -ForegroundColor Green
} else {
    Write-Host "    [FAIL] Executable NOT found at: $exePath" -ForegroundColor Red
}
Write-Host ""

# Step 6: Check if process is running
Write-Host "[6] Checking for running backend process..." -ForegroundColor Yellow
$processes = Get-Process | Where-Object { $_.ProcessName -eq "classroom-server" }
if ($processes) {
    Write-Host "    [OK] Backend process is running!" -ForegroundColor Green
    foreach ($proc in $processes) {
        Write-Host "    Process ID: $($proc.Id)" -ForegroundColor Green
        Write-Host "    Memory: $([Math]::Round($proc.WorkingSet / 1MB, 2)) MB" -ForegroundColor Green
    }
} else {
    Write-Host "    [FAIL] Backend process NOT found!" -ForegroundColor Red
}
Write-Host ""

# Step 7: Recommendations
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host "RECOMMENDATIONS" -ForegroundColor Cyan
Write-Host "===============================================" -ForegroundColor Cyan
Write-Host ""

if (!$portInUse) {
    Write-Host "1. Backend is NOT running!" -ForegroundColor Red
    Write-Host "   Try one of these:" -ForegroundColor Yellow
    Write-Host "   - Option A: Start Godot, which will auto-launch the backend" -ForegroundColor White
    Write-Host "   - Option B: Manually start from PowerShell:" -ForegroundColor White
    Write-Host "     cd $backendDir" -ForegroundColor Gray
    Write-Host "     .\cmd\server\classroom-server.exe" -ForegroundColor Gray
    Write-Host ""
} else {
    Write-Host "2. Backend IS running on port 8080" -ForegroundColor Green
    Write-Host "   But /health endpoint not responding?" -ForegroundColor Yellow
    Write-Host "   - Check firewall is not blocking localhost:8080" -ForegroundColor White
    Write-Host "   - Check backend logs for errors" -ForegroundColor White
    Write-Host "   - Try: curl http://localhost:8080/health" -ForegroundColor White
    Write-Host ""
}

Write-Host "===============================================" -ForegroundColor Cyan
