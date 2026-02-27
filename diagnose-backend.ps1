# Backend Diagnostic Script - Simple Version
# Run this to diagnose backend issues

Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "              BACKEND DIAGNOSTIC SCAN" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

$backendDir = "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
$backendExe = "$backendDir\classroom-server.exe"
$envFile = "$backendDir\.env"

# Test 1: Backend directory exists
Write-Host "1️⃣  Backend Directory" -ForegroundColor Yellow
if (Test-Path $backendDir) {
    Write-Host "   ✅ Directory exists: $backendDir" -ForegroundColor Green
} else {
    Write-Host "   ❌ Directory NOT found: $backendDir" -ForegroundColor Red
}

# Test 2: .env file exists
Write-Host "`n2️⃣  Environment File (.env)" -ForegroundColor Yellow
if (Test-Path $envFile) {
    Write-Host "   ✅ .env file exists" -ForegroundColor Green
    $envContent = Get-Content $envFile | Select-String -Pattern "^[^#]" | Select-Object -First 5
    Write-Host "   Content preview:" -ForegroundColor Gray
    foreach ($line in $envContent) {
        Write-Host "     $line" -ForegroundColor Gray
    }
} else {
    Write-Host "   ❌ .env file NOT found!" -ForegroundColor Red
}

# Test 3: Backend executable exists
Write-Host "`n3️⃣  Backend Executable" -ForegroundColor Yellow
if (Test-Path $backendExe) {
    $fileInfo = Get-Item $backendExe
    Write-Host "   ✅ Executable exists" -ForegroundColor Green
    Write-Host "   📦 Size: $([math]::Round($fileInfo.Length / 1MB, 1)) MB" -ForegroundColor Gray
    Write-Host "   📅 Modified: $($fileInfo.LastWriteTime)" -ForegroundColor Gray
} else {
    Write-Host "   ❌ Executable NOT found: $backendExe" -ForegroundColor Red
    Write-Host "   💡 Hint: Run: go build -o classroom-server.exe ./cmd/server" -ForegroundColor Yellow
}

# Test 4: Check for running backend process
Write-Host "`n4️⃣  Running Processes" -ForegroundColor Yellow
$backendProcess = Get-Process classroom-server -ErrorAction SilentlyContinue
if ($backendProcess) {
    Write-Host "   ⚠️  Backend is RUNNING (PID: $($backendProcess.Id))" -ForegroundColor Yellow
    Write-Host "   💡 Kill it first: taskkill /IM classroom-server.exe /F" -ForegroundColor Gray
} else {
    Write-Host "   ✅ Backend is NOT running (good for fresh start)" -ForegroundColor Green
}

# Test 5: Port 8080 status
Write-Host "`n5️⃣  Port 8080 Status" -ForegroundColor Yellow
$portInUse = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
if ($portInUse) {
    Write-Host "   ⚠️  Port 8080 is IN USE" -ForegroundColor Yellow
    Write-Host "   State: $($portInUse.State)" -ForegroundColor Gray
    Write-Host "   💡 Hint: taskkill /PID $($portInUse.OwningProcess) /F" -ForegroundColor Gray
} else {
    Write-Host "   ✅ Port 8080 is FREE" -ForegroundColor Green
}

# Test 6: Database file
Write-Host "`n6️⃣  Database File" -ForegroundColor Yellow
$dbFile = "$backendDir\classroom.db"
if (Test-Path $dbFile) {
    $dbInfo = Get-Item $dbFile
    Write-Host "   ✅ Database exists" -ForegroundColor Green
    Write-Host "   📦 Size: $([math]::Round($dbInfo.Length / 1MB, 3)) MB" -ForegroundColor Gray
} else {
    Write-Host "   ℹ️  Database doesn't exist yet (will be created on first run)" -ForegroundColor Blue
}

# Test 7: Firewall check
Write-Host "`n7️⃣  Firewall Status" -ForegroundColor Yellow
try {
    $firewallRule = Get-NetFirewallRule -DisplayName "*8080*" -ErrorAction SilentlyContinue
    if ($firewallRule) {
        Write-Host "   ✅ Firewall rule exists for port 8080" -ForegroundColor Green
    } else {
        Write-Host "   ⚠️  No specific firewall rule for port 8080" -ForegroundColor Yellow
        Write-Host "   💡 If blocked, run: netsh advfirewall firewall add rule name='Backend 8080' dir=in action=allow protocol=tcp localport=8080" -ForegroundColor Gray
    }
} catch {
    Write-Host "   ℹ️  Couldn't check firewall (might be OK)" -ForegroundColor Blue
}

# Test 8: Connectivity test
Write-Host "`n8️⃣  Backend Health Check" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/health" -ErrorAction SilentlyContinue -TimeoutSec 2
    if ($response.StatusCode -eq 200) {
        Write-Host "   ✅ Backend is responding (HTTP 200)" -ForegroundColor Green
    }
} catch {
    Write-Host "   ℹ️  Backend not responding (not running, or check port)" -ForegroundColor Blue
}

# Summary
Write-Host "`n" -ForegroundColor Cyan
Write-Host "╔════════════════════════════════════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║                       NEXT STEPS                               ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════════════════════════════════════╝" -ForegroundColor Cyan

Write-Host "`n✅ If all checks above are green:" -ForegroundColor Green
Write-Host "   1. Run: cd '$backendDir'" -ForegroundColor White
Write-Host "   2. Run: .\classroom-server.exe" -ForegroundColor White
Write-Host "   3. You should see: '🚀 Starting Learning Classroom Backend on port 8080'" -ForegroundColor White

Write-Host "`n⚠️  If any check failed:" -ForegroundColor Yellow
Write-Host "   1. Read: BACKEND_TROUBLESHOOTING_GUIDE.md" -ForegroundColor White
Write-Host "   2. Look for your issue in the guide" -ForegroundColor White
Write-Host "   3. Follow the solution steps" -ForegroundColor White

Write-Host "`n💡 Common quick fixes:" -ForegroundColor Cyan
Write-Host "   - Port in use? Run: taskkill /IM classroom-server.exe /F" -ForegroundColor White
Write-Host "   - .exe missing? Run: cd '$backendDir' ; go build -o classroom-server.exe ./cmd/server" -ForegroundColor White
Write-Host "   - Database locked? Run: Remove-Item '$dbFile' -Force" -ForegroundColor White

Write-Host "`n"
