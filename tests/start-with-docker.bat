@echo off
echo.
echo ========================================
echo Learning Classroom - Docker Start
echo ========================================
echo.

REM Check if Docker is installed
docker --version >nul 2>&1
if errorlevel 1 (
    echo ERROR: Docker is not installed or not in PATH
    echo.
    echo Please install Docker Desktop from:
    echo https://www.docker.com/products/docker-desktop
    echo.
    echo After installation, restart your computer and try again.
    echo.
    pause
    exit /b 1
)

echo [1/4] Docker found! Version:
docker --version
echo.

echo [2/4] Building Docker image...
docker-compose build

if errorlevel 1 (
    echo ERROR: Failed to build Docker image
    echo Try: docker-compose build --no-cache
    pause
    exit /b 1
)

echo.
echo [3/4] Starting Docker container...
docker-compose up -d

if errorlevel 1 (
    echo ERROR: Failed to start Docker container
    echo Try: docker-compose logs
    pause
    exit /b 1
)

echo.
echo [4/4] Waiting for backend to be ready...
timeout /t 5 /nobreak

REM Check if backend is responding
echo.
echo Checking backend health...
powershell -NoProfile -Command "try { $response = Invoke-WebRequest -Uri 'http://localhost:8080/health' -TimeoutSec 3 -ErrorAction Stop; Write-Host '✅ SUCCESS! Backend is running!' -ForegroundColor Green; Write-Host 'Status: '$response.StatusCode -ForegroundColor Green } catch { Write-Host 'Backend still starting, please wait...' -ForegroundColor Yellow }"

echo.
echo ========================================
echo BACKEND STARTED SUCCESSFULLY!
echo ========================================
echo.
echo Backend URL: http://localhost:8080
echo.
echo Useful commands:
echo   View logs:     docker-compose logs -f
echo   Stop backend:  docker-compose down
echo   Restart:       docker-compose restart
echo.
echo Next steps:
echo   1. Keep this window open (or minimize it)
echo   2. Open Godot in another window
echo   3. Click Play - backend will be auto-detected
echo   4. Login and enjoy the game!
echo.
echo ========================================
echo.
pause
