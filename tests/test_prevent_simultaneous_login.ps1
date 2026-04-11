# Test: Prevent Simultaneous Login from Multiple Devices
# Verifies that a second login attempt is blocked if user is already logged in

param(
    [string]$ApiBase = "http://localhost:8080/api/v1"
)

Write-Host "================================" -ForegroundColor Cyan
Write-Host "Simultaneous Login Prevention Test" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Test 1: Register or login with a test user
Write-Host "[TEST 1] Login first device" -ForegroundColor Yellow

# First, try to cleanup - register fresh user
$randomId = Get-Random -Minimum 1000 -Maximum 9999
$testUsername = "testuser_$randomId"
$testEmail = "test_$randomId@test.com"

Write-Host "   Registering user: $testUsername" -ForegroundColor Gray

$registerResponse = Invoke-WebRequest -Uri "$ApiBase/auth/register" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = $testUsername
        email = $testEmail
        password = "testpass123"
    }) `
    -UseBasicParsing `
    -ErrorAction SilentlyContinue

if ($registerResponse.StatusCode -ne 201) {
    Write-Host "[NOTICE] User may already exist, attempting login..." -ForegroundColor Yellow
}

Write-Host "   Logging in from DEVICE 1..." -ForegroundColor Gray

$loginResponse1 = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = $testUsername
        password = "testpass123"
    }) `
    -UseBasicParsing `
    -ErrorAction SilentlyContinue

if ($loginResponse1.StatusCode -ne 200) {
    Write-Host "[FAIL] First login failed: $($loginResponse1.StatusCode)" -ForegroundColor Red
    exit 1
}

$loginData1 = $loginResponse1.Content | ConvertFrom-Json
$token1 = $loginData1.token

Write-Host "[PASS] DEVICE 1 logged in successfully" -ForegroundColor Green
Write-Host "   Token: $($token1.Substring(0, 30))..." -ForegroundColor Gray
Write-Host ""

# Test 2: Attempt second login (should be blocked)
Write-Host "[TEST 2] Attempt login from DEVICE 2 (should FAIL with 409)" -ForegroundColor Yellow
Write-Host "   Logging in from DEVICE 2 with same account..." -ForegroundColor Gray

$blocked = $false
try {
    $loginResponse2 = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
        -Method POST `
        -Headers @{"Content-Type" = "application/json"} `
        -Body (ConvertTo-Json @{
            username = $testUsername
            password = "testpass123"
        }) `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "[FAIL] Second login should be blocked but got status: $($loginResponse2.StatusCode)" -ForegroundColor Red
    exit 1
} catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    
    if ($statusCode -eq 409) {
        Write-Host "[PASS] Second login correctly BLOCKED with HTTP 409 Conflict" -ForegroundColor Green
        Write-Host "   Status: 409 (Already logged in)" -ForegroundColor Gray
    } else {
        Write-Host "[FAIL] Unexpected status code: $statusCode (expected 409)" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""

# Test 3: Verify first device can still use token
Write-Host "[TEST 3] Verify DEVICE 1 token still works" -ForegroundColor Yellow

try {
    $userResponse = Invoke-WebRequest -Uri "$ApiBase/users" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token1"
            "Content-Type" = "application/json"
        } `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "[PASS] DEVICE 1 token still valid" -ForegroundColor Green
    Write-Host "   Response: $($userResponse.StatusCode)" -ForegroundColor Gray
} catch {
    Write-Host "[FAIL] DEVICE 1 token failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Test 4: Logout from device 1
Write-Host "[TEST 4] Logout from DEVICE 1" -ForegroundColor Yellow

try {
    $logoutResponse = Invoke-WebRequest -Uri "$ApiBase/auth/logout" `
        -Method POST `
        -Headers @{
            "Authorization" = "Bearer $token1"
            "Content-Type" = "application/json"
        } `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "[PASS] DEVICE 1 logged out successfully" -ForegroundColor Green
    Write-Host "   Response: $($logoutResponse.StatusCode)" -ForegroundColor Gray
} catch {
    Write-Host "[FAIL] Logout failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Test 5: Now DEVICE 2 should be able to login (since DEVICE 1 is logged out)
Write-Host "[TEST 5] Attempt login from DEVICE 2 again (should SUCCEED now)" -ForegroundColor Yellow
Write-Host "   Logging in from DEVICE 2..." -ForegroundColor Gray

$loginResponse3 = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = $testUsername
        password = "testpass123"
    }) `
    -UseBasicParsing `
    -ErrorAction SilentlyContinue

if ($loginResponse3.StatusCode -eq 200) {
    $loginData3 = $loginResponse3.Content | ConvertFrom-Json
    $token3 = $loginData3.token
    
    Write-Host "[PASS] DEVICE 2 now logged in successfully" -ForegroundColor Green
    Write-Host "   Token: $($token3.Substring(0, 30))..." -ForegroundColor Gray
} else {
    Write-Host "[FAIL] DEVICE 2 login failed: $($loginResponse3.StatusCode)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Test 6: Verify old DEVICE 1 token is now invalid
Write-Host "[TEST 6] Verify old DEVICE 1 token is now invalid (after logout)" -ForegroundColor Yellow

try {
    $invalidResponse = Invoke-WebRequest -Uri "$ApiBase/users" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token1"
            "Content-Type" = "application/json"
        } `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "[FAIL] Old token should be invalid but still works!" -ForegroundColor Red
    exit 1
} catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    
    if ($statusCode -eq 401) {
        Write-Host "[PASS] Old DEVICE 1 token correctly rejected with 401" -ForegroundColor Green
        Write-Host "   Status: 401 Unauthorized" -ForegroundColor Gray
    } else {
        Write-Host "[FAIL] Unexpected status code: $statusCode" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "All Tests Passed!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Summary:" -ForegroundColor Yellow
Write-Host "  1. DEVICE 1 login successful" -ForegroundColor Green
Write-Host "  2. DEVICE 2 login BLOCKED (409 Conflict)" -ForegroundColor Green
Write-Host "  3. DEVICE 1 token still works while logged in" -ForegroundColor Green
Write-Host "  4. DEVICE 1 logout successful" -ForegroundColor Green
Write-Host "  5. DEVICE 2 can now login (after DEVICE 1 logged out)" -ForegroundColor Green
Write-Host "  6. Old DEVICE 1 token is now invalid (401)" -ForegroundColor Green
Write-Host ""
Write-Host "Simultaneous login prevention is working correctly!" -ForegroundColor Green
Write-Host "Only one device can be logged in per account at a time." -ForegroundColor Green
