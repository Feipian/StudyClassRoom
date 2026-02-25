# Check Database - View Users and Stats
# This script queries the SQLite database and displays the data

$DbPath = "c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go\classroom.db"

# Check if database exists
if (-not (Test-Path $DbPath)) {
    Write-Host "Error: Database not found at $DbPath" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "     DATABASE CONTENT VIEWER" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""

# Function to execute SQLite query using .NET
function Query-Database {
    param(
        [string]$Query,
        [string]$Title
    )
    
    Write-Host $Title -ForegroundColor Yellow
    Write-Host "---" -ForegroundColor Gray
    
    # Create a temporary batch file to run SQLite commands
    $tempBatchFile = [System.IO.Path]::GetTempFileName() + ".bat"
    $tempOutputFile = [System.IO.Path]::GetTempFileName() + ".txt"
    
    # PowerShell escape: wrap query in quotes
    $queryEscaped = $Query -replace '"', '""'
    
    # Create batch content with proper SQLite syntax
    $batchContent = @"
@echo off
cd /d "c:\Users\HongMingWang\Documents\learningClassRoomBackend-Go"

REM Check if sqlite3.exe exists
if not exist sqlite3.exe (
    echo SQLite3 executable not found. Using alternative method...
) else (
    sqlite3.exe classroom.db "$queryEscaped" > "$tempOutputFile"
)
"@
    
    # Since sqlite3 might not be available, use PowerShell alternative
    # We'll use a workaround by reading the database via Go
    Write-Host "Querying database..." -ForegroundColor Gray
    
    # Alternative: Create a quick Go program to query
    # For now, let's use the REST API to get the data instead
}

# Instead of querying SQLite directly, let's use the REST API endpoints
# which is cleaner and what your frontend will use anyway

Write-Host "Checking backend API to view database contents..." -ForegroundColor Gray
Write-Host ""

# Test 1: Get Leaderboard (Shows all users)
Write-Host "=== ALL USERS (via Leaderboard API) ===" -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:8080/api/leaderboard" `
        -Method Get `
        -UseBasicParsing `
        -TimeoutSec 5 `
        -ErrorAction Stop
    
    $data = $response.Content | ConvertFrom-Json
    
    Write-Host "Total Users: $($data.count)" -ForegroundColor Green
    Write-Host ""
    
    foreach ($user in $data.leaderboard) {
        Write-Host "Rank #$($user.rank): $($user.username)" -ForegroundColor Cyan
        Write-Host "  Points:   $($user.points)"
        Write-Host "  Sessions: $($user.sessions)"
        Write-Host ""
    }
} catch {
    Write-Host "Error: Could not connect to backend" -ForegroundColor Red
    Write-Host "Make sure the backend is running: go run cmd/server/main.go" -ForegroundColor Yellow
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "To view raw database file:" -ForegroundColor Green
Write-Host "  Location: $DbPath" -ForegroundColor Gray
Write-Host ""
Write-Host "To modify data:" -ForegroundColor Green
Write-Host "  Use the REST API endpoints:" -ForegroundColor Gray
Write-Host "    - POST /api/auth/register (create user)" -ForegroundColor Gray
Write-Host "    - POST /api/auth/login (verify credentials)" -ForegroundColor Gray
Write-Host "    - GET /api/users/{id} (view user)" -ForegroundColor Gray
Write-Host "    - GET /api/leaderboard (view all users)" -ForegroundColor Gray
Write-Host ""
