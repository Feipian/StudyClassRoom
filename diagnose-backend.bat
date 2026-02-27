@echo off
REM Backend Diagnostic Script - Windows Batch Version
REM Run this: diagnose-backend.bat

echo.
echo ============================================================
echo              BACKEND DIAGNOSTIC SCAN
echo ============================================================
echo.

set backendDir=c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
set backendExe=%backendDir%\classroom-server.exe
set envFile=%backendDir%\.env

REM Test 1: Backend directory exists
echo [1] Backend Directory
if exist "%backendDir%" (
    echo     [OK] Directory exists
) else (
    echo     [FAIL] Directory NOT found
)

REM Test 2: .env file exists
echo.
echo [2] Environment File (.env)
if exist "%envFile%" (
    echo     [OK] .env file exists
    type "%envFile%"
) else (
    echo     [FAIL] .env file NOT found!
)

REM Test 3: Backend executable exists
echo.
echo [3] Backend Executable
if exist "%backendExe%" (
    echo     [OK] Executable exists
    dir "%backendExe%"
) else (
    echo     [FAIL] Executable NOT found
    echo     Run: go build -o classroom-server.exe ./cmd/server
)

REM Test 4: Check if port 8080 is in use
echo.
echo [4] Port 8080 Status
netstat -ano ^| findstr :8080 >nul
if %errorlevel% equ 0 (
    echo     [WARN] Port 8080 is IN USE
    netstat -ano ^| findstr :8080
) else (
    echo     [OK] Port 8080 is FREE
)

REM Test 5: Database file
echo.
echo [5] Database File
set dbFile=%backendDir%\classroom.db
if exist "%dbFile%" (
    echo     [OK] Database exists
    dir "%dbFile%"
) else (
    echo     [INFO] Database will be created on first run
)

REM Summary
echo.
echo ============================================================
echo                    NEXT STEPS
echo ============================================================
echo.
echo If all checks are [OK]:
echo   1. cd "%backendDir%"
echo   2. classroom-server.exe
echo.
echo If something is [FAIL]:
echo   1. Read: BACKEND_TROUBLESHOOTING_GUIDE.md
echo   2. Find your issue
echo   3. Follow the solution
echo.
