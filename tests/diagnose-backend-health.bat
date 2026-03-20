@echo off
REM Quick diagnostic to check backend status

echo.
echo ════════════════════════════════════════════════════════════════
echo BACKEND HEALTH DIAGNOSTIC
echo ════════════════════════════════════════════════════════════════
echo.

REM Check if port 8080 is in use
echo [1] Checking if port 8080 is in use...
netstat -ano | findstr :8080
if %errorlevel% equ 0 (
    echo     [OK] Something is listening on port 8080
) else (
    echo     [FAIL] Nothing listening on port 8080!
    echo     Your backend is NOT running!
)
echo.

REM Try to ping the health endpoint
echo [2] Testing health endpoint...
powershell -NoProfile -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/health' -TimeoutSec 3 -ErrorAction Stop; Write-Host '    [OK] Health endpoint responded!' -ForegroundColor Green; Write-Host '    Status: '$response.StatusCode; Write-Host '    Response: '$response.Content } catch { Write-Host '    [FAIL] Health endpoint not responding!' -ForegroundColor Red; Write-Host '    Error: '$_.Exception.Message }"
echo.

REM Check processes
echo [3] Checking for classroom-server processes...
tasklist | findstr classroom-server
if %errorlevel% equ 0 (
    echo     [OK] classroom-server process is running
) else (
    echo     [FAIL] classroom-server process NOT found!
)
echo.

REM Check backend directory
echo [4] Checking backend directory...
if exist "learningClassRoomBackend-Go\classroom-server.exe" (
    echo     [OK] Executable exists
) else (
    echo     [FAIL] Executable not found!
)
echo.

REM Check .env file
echo [5] Checking .env file...
if exist "learningClassRoomBackend-Go\.env" (
    echo     [OK] .env file exists
    REM Check for JWT_SECRET
    findstr "JWT_SECRET=" "learningClassRoomBackend-Go\.env" > nul
    if %errorlevel% equ 0 (
        echo     [OK] JWT_SECRET is set
    ) else (
        echo     [FAIL] JWT_SECRET not found in .env!
    )
) else (
    echo     [FAIL] .env file NOT found!
)
echo.

echo ════════════════════════════════════════════════════════════════
echo SUMMARY:
echo ════════════════════════════════════════════════════════════════
echo.
echo If you started backend in VS Code:
echo   1. Make sure backend process is STILL running
echo   2. Check VS Code terminal for error messages
echo   3. Look for: "http server started on" message
echo   4. Make sure it says: "port 8080"
echo.
echo If health endpoint shows FAIL:
echo   1. Backend crashed or won't start
echo   2. Check VS Code terminal for errors
echo   3. Try restarting backend manually
echo.
echo ════════════════════════════════════════════════════════════════
echo.
pause
