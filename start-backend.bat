@echo off
REM Start the backend server from the correct directory

echo Changing to backend directory...
cd /d "C:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go"

if %errorlevel% neq 0 (
    echo ERROR: Could not change to backend directory!
    pause
    exit /b 1
)

echo Current directory: %CD%
echo.

REM Check if go is installed
go version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Go is not installed or not in PATH!
    echo Please install Go from https://golang.org/dl/
    pause
    exit /b 1
)

echo Building backend...
go build -o classroom-server.exe ./cmd/server/main.go

if %errorlevel% neq 0 (
    echo ERROR: Failed to build backend!
    pause
    exit /b 1
)

echo.
echo Build successful! Starting backend...
echo.
echo Backend will be available at http://localhost:8080
echo Health check: http://localhost:8080/health
echo.
echo Press Ctrl+C to stop the backend
echo.

.\classroom-server.exe
