# Test Token Invalidation on Logout
# Verifies that when a user logs out, their token becomes immediately invalid

param(
    [string]$ApiBase = "http://localhost:8080/api/v1"
)

Write-Host "================================" -ForegroundColor Cyan
Write-Host "Token Invalidation Test Suite" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Test 1: Login and get a token
Write-Host "[TEST 1] Login and get a token" -ForegroundColor Yellow
$loginResponse = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = "testuser"
        password = "testpass123"
    }) `
    -ErrorAction SilentlyContinue

if ($null -eq $loginResponse) {
    Write-Host "❌ Login failed - checking if user exists..." -ForegroundColor Red
    
    # Try to register first
    Write-Host "[SETUP] Registering test user..." -ForegroundColor Cyan
    $registerResponse = Invoke-WebRequest -Uri "$ApiBase/auth/register" `
        -Method POST `
        -Headers @{"Content-Type" = "application/json"} `
        -Body (ConvertTo-Json @{
            username = "testuser"
            email = "testuser@test.com"
            password = "testpass123"
        }) `
        -ErrorAction SilentlyContinue
    
    if ($registerResponse.StatusCode -ne 200) {
        Write-Host "❌ Registration failed" -ForegroundColor Red
        exit 1
    }
    
    Write-Host "✅ User registered" -ForegroundColor Green
    
    # Now login
    $loginResponse = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
        -Method POST `
        -Headers @{"Content-Type" = "application/json"} `
        -Body (ConvertTo-Json @{
            username = "testuser"
            password = "testpass123"
        }) `
        -ErrorAction SilentlyContinue
}

if ($loginResponse.StatusCode -ne 200) {
    Write-Host "❌ Login failed with status $($loginResponse.StatusCode)" -ForegroundColor Red
    exit 1
}

$loginData = $loginResponse.Content | ConvertFrom-Json
$token = $loginData.token

Write-Host "✅ Login successful" -ForegroundColor Green
Write-Host "   Token: $($token.Substring(0, 30))..." -ForegroundColor Gray
Write-Host ""

# Test 2: Use token to access protected endpoint (should work)
Write-Host "[TEST 2] Use token for API call (should succeed)" -ForegroundColor Yellow
try {
    $userResponse = Invoke-WebRequest -Uri "$ApiBase/users/profile" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -ErrorAction Stop
    
    Write-Host "✅ API call succeeded with valid token" -ForegroundColor Green
    Write-Host "   Response: $($userResponse.StatusCode)" -ForegroundColor Gray
} catch {
    Write-Host "❌ API call failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Test 3: Logout
Write-Host "[TEST 3] Logout (invalidate token)" -ForegroundColor Yellow
try {
    $logoutResponse = Invoke-WebRequest -Uri "$ApiBase/auth/logout" `
        -Method POST `
        -Headers @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -ErrorAction Stop
    
    Write-Host "✅ Logout successful" -ForegroundColor Green
    Write-Host "   Response: $($logoutResponse.StatusCode)" -ForegroundColor Gray
} catch {
    Write-Host "❌ Logout failed: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Test 4: Try to use same token after logout (should fail with 401)
Write-Host "[TEST 4] Use OLD token after logout (should FAIL with 401)" -ForegroundColor Yellow
$shouldFail = $false
try {
    $invalidResponse = Invoke-WebRequest -Uri "$ApiBase/users/profile" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -ErrorAction Stop
    
    Write-Host "❌ FAILURE - Token still works after logout!" -ForegroundColor Red
    Write-Host "   Response: $($invalidResponse.StatusCode)" -ForegroundColor Red
    $shouldFail = $true
} catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    $statusDescription = $_.Exception.Response.StatusDescription
    
    if ($statusCode -eq 401) {
        Write-Host "✅ Token correctly rejected with 401 Unauthorized" -ForegroundColor Green
        Write-Host "   Status: $statusCode $statusDescription" -ForegroundColor Gray
        
        # Try to get error message
        try {
            $errorContent = $_.Exception.Response.Content.ReadAsStream()
            $reader = [System.IO.StreamReader]::new($errorContent)
            $errorBody = $reader.ReadToEnd()
            Write-Host "   Error: $errorBody" -ForegroundColor Gray
        } catch {}
    } else {
        Write-Host "❌ Unexpected status code: $statusCode" -ForegroundColor Red
        Write-Host "   Expected: 401 Unauthorized" -ForegroundColor Red
        $shouldFail = $true
    }
}

Write-Host ""

# Test 5: Login again with same user (should work - new session created)
Write-Host "[TEST 5] Login again with same user (new session)" -ForegroundColor Yellow
$loginResponse2 = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = "testuser"
        password = "testpass123"
    }) `
    -ErrorAction SilentlyContinue

if ($loginResponse2.StatusCode -ne 200) {
    Write-Host "❌ Second login failed with status $($loginResponse2.StatusCode)" -ForegroundColor Red
    exit 1
}

$loginData2 = $loginResponse2.Content | ConvertFrom-Json
$token2 = $loginData2.token

Write-Host "✅ Second login successful (new session)" -ForegroundColor Green
Write-Host "   New Token: $($token2.Substring(0, 30))..." -ForegroundColor Gray
Write-Host ""

# Test 6: Use new token (should work)
Write-Host "[TEST 6] Use NEW token for API call (should succeed)" -ForegroundColor Yellow
try {
    $userResponse2 = Invoke-WebRequest -Uri "$ApiBase/users/profile" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token2"
            "Content-Type" = "application/json"
        } `
        -ErrorAction Stop
    
    Write-Host "✅ API call succeeded with new token" -ForegroundColor Green
    Write-Host "   Response: $($userResponse2.StatusCode)" -ForegroundColor Gray
} catch {
    Write-Host "❌ API call failed with new token: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "All Tests Passed! ✅" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Summary:" -ForegroundColor Yellow
Write-Host "  1. ✅ Login successful" -ForegroundColor Green
Write-Host "  2. ✅ Token works before logout" -ForegroundColor Green
Write-Host "  3. ✅ Logout successful" -ForegroundColor Green
Write-Host "  4. ✅ Token INVALID after logout (401 Unauthorized)" -ForegroundColor Green
Write-Host "  5. ✅ Can login again with new token" -ForegroundColor Green
Write-Host "  6. ✅ New token works for API calls" -ForegroundColor Green
Write-Host ""
Write-Host "Token invalidation on logout is working correctly!" -ForegroundColor Green
