# Script to verify backend environment is correctly configured
# Run this BEFORE starting Godot to catch environment issues early

$BackendPath = "c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"
$EnvFile = Join-Path $BackendPath ".env"
$ExeFile = Join-Path $BackendPath "classroom-server.exe"

Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  Backend Environment Verification Tool" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Counter for issues
$issues = 0
$warnings = 0

# 1. Check .env file exists
Write-Host "1️⃣  Checking .env file..." -ForegroundColor White
if (Test-Path $EnvFile) {
    Write-Host "   ✅ .env exists at: $EnvFile" -ForegroundColor Green
} else {
    Write-Host "   ❌ .env NOT found at: $EnvFile" -ForegroundColor Red
    $issues++
}

Write-Host ""

# 2. Check JWT_SECRET is set
Write-Host "2️⃣  Checking JWT_SECRET configuration..." -ForegroundColor White
if (Test-Path $EnvFile) {
    $jwtLine = Get-Content $EnvFile | Select-String "^JWT_SECRET="
    if ($jwtLine) {
        $jwtValue = $jwtLine -replace "JWT_SECRET=", ""
        if ($jwtValue -like "*your-super-secret*" -or $jwtValue -like "*change-this*") {
            Write-Host "   ⚠️  JWT_SECRET using default value (OK for development)" -ForegroundColor Yellow
            Write-Host "      Value: $jwtValue" -ForegroundColor Yellow
            $warnings++
        } else {
            Write-Host "   ✅ JWT_SECRET is configured" -ForegroundColor Green
            Write-Host "      Value: $($jwtValue.Substring(0, [Math]::Min(20, $jwtValue.Length)))..." -ForegroundColor Gray
        }
    } else {
        Write-Host "   ❌ JWT_SECRET not found in .env" -ForegroundColor Red
        $issues++
    }
} else {
    Write-Host "   ⏭️  Skipping (can't read .env)" -ForegroundColor Gray
}

Write-Host ""

# 3. Check DB_PATH is set
Write-Host "3️⃣  Checking database configuration..." -ForegroundColor White
if (Test-Path $EnvFile) {
    $dbPath = Get-Content $EnvFile | Select-String "^DB_PATH="
    if ($dbPath) {
        $dbValue = $dbPath -replace "DB_PATH=", ""
        Write-Host "   ✅ DB_PATH is configured" -ForegroundColor Green
        Write-Host "      Path: $dbValue" -ForegroundColor Gray
        
        # Check if database file exists
        $fullDbPath = Join-Path $BackendPath "classroom.db"
        if (Test-Path $fullDbPath) {
            Write-Host "   ✅ Database file exists" -ForegroundColor Green
        } else {
            Write-Host "   ℹ️  Database file will be created on first run" -ForegroundColor Blue
        }
    } else {
        Write-Host "   ❌ DB_PATH not found in .env" -ForegroundColor Red
        $issues++
    }
} else {
    Write-Host "   ⏭️  Skipping (can't read .env)" -ForegroundColor Gray
}

Write-Host ""

# 4. Check PORT is set
Write-Host "4️⃣  Checking port configuration..." -ForegroundColor White
if (Test-Path $EnvFile) {
    $port = Get-Content $EnvFile | Select-String "^PORT="
    if ($port) {
        $portValue = $port -replace "PORT=", ""
        Write-Host "   ✅ PORT is configured to: $portValue" -ForegroundColor Green
    } else {
        Write-Host "   ❌ PORT not found in .env (will use default 8080)" -ForegroundColor Yellow
        $warnings++
    }
} else {
    Write-Host "   ⏭️  Skipping (can't read .env)" -ForegroundColor Gray
}

Write-Host ""

# 5. Check if port is in use
Write-Host "5️⃣  Checking if port 8080 is available..." -ForegroundColor White
$portInUse = Get-NetTCPConnection -LocalPort 8080 -ErrorAction SilentlyContinue
if ($portInUse) {
    Write-Host "   ⚠️  Port 8080 is IN USE" -ForegroundColor Red
    Write-Host "      Process ID: $($portInUse.OwningProcess)" -ForegroundColor Red
    Write-Host "      State: $($portInUse.State)" -ForegroundColor Red
    Write-Host "   💡 Kill old process with: taskkill /IM classroom-server.exe /F" -ForegroundColor Yellow
    $issues++
} else {
    Write-Host "   ✅ Port 8080 is available" -ForegroundColor Green
}

Write-Host ""

# 6. Check executable exists and is built
Write-Host "6️⃣  Checking backend executable..." -ForegroundColor White
if (Test-Path $ExeFile) {
    $exeInfo = Get-Item $ExeFile
    Write-Host "   ✅ Executable exists: $ExeFile" -ForegroundColor Green
    Write-Host "      Size: $([Math]::Round($exeInfo.Length / 1MB, 2)) MB" -ForegroundColor Gray
    Write-Host "      Modified: $($exeInfo.LastWriteTime)" -ForegroundColor Gray
} else {
    Write-Host "   ❌ Executable NOT found at: $ExeFile" -ForegroundColor Red
    Write-Host "   💡 Build with: cd $BackendPath && go build -o classroom-server.exe ./cmd/server/main.go" -ForegroundColor Yellow
    $issues++
}

Write-Host ""

# 7. Check backend directory is accessible
Write-Host "7️⃣  Checking backend directory access..." -ForegroundColor White
if (Test-Path $BackendPath) {
    Write-Host "   ✅ Backend directory is accessible" -ForegroundColor Green
    Write-Host "      Path: $BackendPath" -ForegroundColor Gray
    
    # Count files in directory
    $fileCount = (Get-ChildItem $BackendPath -File).Count
    Write-Host "      Files: $fileCount" -ForegroundColor Gray
} else {
    Write-Host "   ❌ Backend directory NOT accessible: $BackendPath" -ForegroundColor Red
    $issues++
}

Write-Host ""

# 8. Test if backend can start manually (optional)
Write-Host "8️⃣  Optional: Test manual backend startup..." -ForegroundColor White
Write-Host "   💡 To test manually, run:" -ForegroundColor Cyan
Write-Host "      cd $BackendPath" -ForegroundColor Cyan
Write-Host "      .\classroom-server.exe" -ForegroundColor Cyan
Write-Host "   Then check console for errors" -ForegroundColor Cyan

Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan

# Summary
Write-Host ""
Write-Host "📋 Summary:" -ForegroundColor White
Write-Host "   ✅ Passed: $(8 - $issues - $warnings)" -ForegroundColor Green
Write-Host "   ⚠️  Warnings: $warnings" -ForegroundColor Yellow
Write-Host "   ❌ Issues: $issues" -ForegroundColor Red
Write-Host ""

if ($issues -eq 0) {
    Write-Host "✅ All critical checks passed! Environment is ready." -ForegroundColor Green
    Write-Host ""
    Write-Host "You can now:" -ForegroundColor Green
    Write-Host "   1. Open Godot Editor" -ForegroundColor Green
    Write-Host "   2. Press Play to start the game" -ForegroundColor Green
    Write-Host "   3. Backend will launch automatically" -ForegroundColor Green
    Write-Host "   4. Check console for '✅ Backend is now ready!' message" -ForegroundColor Green
} else {
    Write-Host "❌ Some issues found. Please fix them before starting Godot." -ForegroundColor Red
    Write-Host ""
    Write-Host "Common fixes:" -ForegroundColor Yellow
    Write-Host "   • .env file missing: Create it with correct contents" -ForegroundColor Yellow
    Write-Host "   • Port in use: Run: taskkill /IM classroom-server.exe /F" -ForegroundColor Yellow
    Write-Host "   • Exe missing: Build with go build command" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""

# Exit with appropriate code
exit $issues
