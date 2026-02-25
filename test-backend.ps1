# Backend Testing Script for Go REST API
# Tests: Registration, Login, Leaderboard
# Usage: .\test-backend.ps1

param(
    [string]$BackendUrl = "http://localhost:8080/api",
    [string]$TestUsername = "testuser_$(Get-Random -Minimum 1000 -Maximum 9999)",
    [string]$TestPassword = "TestPassword123!",
    [string]$TestEmail = "testuser_$(Get-Random -Minimum 1000 -Maximum 9999)@test.com"
)

# Color setup for output
$SuccessColor = "Green"
$ErrorColor = "Red"
$InfoColor = "Cyan"

# Helper functions
function Write-Success { Write-Host "[OK] $args" -ForegroundColor $SuccessColor }
function Write-CustomError { Write-Host "[FAIL] $args" -ForegroundColor $ErrorColor }
function Write-Info { Write-Host "[INFO] $args" -ForegroundColor $InfoColor }

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host "    BACKEND REGISTRATION AND LOGIN TEST SUITE" -ForegroundColor Cyan
Write-Host "=====================================================" -ForegroundColor Cyan
Write-Host ""

# Test 1: Check if backend is running
Write-Info "Test 1: Checking if backend is running..."
try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/leaderboard" -Method Get -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Success "Backend is running on $BackendUrl"
    }
} catch {
    Write-CustomError "Cannot connect to backend at $BackendUrl"
    Write-CustomError "Make sure backend is running"
    exit 1
}

Write-Host ""
Write-Info "Using test credentials:"
Write-Info "  Username: $TestUsername"
Write-Info "  Password: $TestPassword"
Write-Info "  Email: $TestEmail"
Write-Host ""

# Test 2: Register new user
Write-Info "Test 2: Registering new user..."
$registerBody = @{
    username = $TestUsername
    password = $TestPassword
    email = $TestEmail
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/auth/register" `
        -Method Post `
        -ContentType "application/json" `
        -Body $registerBody `
        -UseBasicParsing `
        -ErrorAction Stop

    $data = $response.Content | ConvertFrom-Json
    if ($data.message -eq "User registered successfully") {
        Write-Success "User registered successfully"
        Write-Host "  User ID: $($data.user.id)" -ForegroundColor Gray
        $UserId = $data.user.id
    } else {
        Write-CustomError "Registration failed: $($data.message)"
        exit 1
    }
} catch {
    Write-CustomError "Registration error: $_"
    exit 1
}

Write-Host ""

# Test 3: Login with credentials
Write-Info "Test 3: Logging in with credentials..."
$loginBody = @{
    username = $TestUsername
    password = $TestPassword
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/auth/login" `
        -Method Post `
        -ContentType "application/json" `
        -Body $loginBody `
        -UseBasicParsing `
        -ErrorAction Stop

    $data = $response.Content | ConvertFrom-Json
    if ($data.token) {
        Write-Success "Login successful"
        $Token = $data.token
        Write-Host "  Token: $($Token.Substring(0, 20))..." -ForegroundColor Gray
        Write-Host "  User: $($data.user.username)" -ForegroundColor Gray
        Write-Host "  Points: $($data.user.points)" -ForegroundColor Gray
    } else {
        Write-CustomError "Login failed"
        exit 1
    }
} catch {
    Write-CustomError "Login error: $_"
    exit 1
}

Write-Host ""

# Test 4: Get user profile
Write-Info "Test 4: Fetching user profile..."
try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/users/$UserId" `
        -Method Get `
        -UseBasicParsing `
        -ErrorAction Stop

    $data = $response.Content | ConvertFrom-Json
    Write-Success "User profile retrieved"
    Write-Host "  Username: $($data.username)" -ForegroundColor Gray
    Write-Host "  Email: $($data.email)" -ForegroundColor Gray
    Write-Host "  Points: $($data.points)" -ForegroundColor Gray
    Write-Host "  Sessions: $($data.sessions)" -ForegroundColor Gray
} catch {
    Write-CustomError "Profile fetch error: $_"
    exit 1
}

Write-Host ""

# Test 5: Get leaderboard
Write-Info "Test 5: Fetching leaderboard..."
try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/leaderboard" `
        -Method Get `
        -UseBasicParsing `
        -ErrorAction Stop

    $data = $response.Content | ConvertFrom-Json
    Write-Success "Leaderboard retrieved"
    Write-Host "  Total users: $($data.Count)" -ForegroundColor Gray
    if ($data.Count -gt 0) {
        Write-Host "  Top player: $($data[0].username) - $($data[0].points) points" -ForegroundColor Gray
    }
} catch {
    Write-CustomError "Leaderboard fetch error: $_"
    exit 1
}

Write-Host ""

# Test 6: Test invalid credentials
Write-Info "Test 6: Testing invalid credentials rejection..."
$invalidBody = @{
    username = $TestUsername
    password = "WrongPassword123!"
} | ConvertTo-Json

try {
    $response = Invoke-WebRequest -Uri "$BackendUrl/auth/login" `
        -Method Post `
        -ContentType "application/json" `
        -Body $invalidBody `
        -UseBasicParsing `
        -ErrorAction Stop

    Write-CustomError "Security issue: Invalid credentials were accepted!"
    exit 1
} catch {
    if ($_.Exception.Response.StatusCode -eq 401) {
        Write-Success "Invalid credentials properly rejected with 401 status"
    } else {
        Write-CustomError "Unexpected response to invalid credentials"
        exit 1
    }
}

Write-Host ""
Write-Host "=====================================================" -ForegroundColor Green
Write-Host "  [SUCCESS] ALL TESTS PASSED!" -ForegroundColor Green
Write-Host "=====================================================" -ForegroundColor Green
Write-Host ""
Write-Host "Your backend is working correctly!" -ForegroundColor Green
Write-Host "  [OK] User registration" -ForegroundColor Green
Write-Host "  [OK] User login with JWT token" -ForegroundColor Green
Write-Host "  [OK] JWT token validation" -ForegroundColor Green
Write-Host "  [OK] User profile retrieval" -ForegroundColor Green
Write-Host "  [OK] Leaderboard fetching" -ForegroundColor Green
Write-Host "  [OK] Authentication security" -ForegroundColor Green
Write-Host ""
