# Test: Verify logout endpoint is reachable

param(
    [string]$ApiBase = "http://localhost:8080/api/v1"
)

Write-Host ""
Write-Host "Testing Logout Endpoint Accessibility" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Login
Write-Host "[STEP 1] Login..." -ForegroundColor Yellow

$randomId = Get-Random -Minimum 1000 -Maximum 9999
$testUsername = "testuser_$randomId"

Invoke-WebRequest -Uri "$ApiBase/auth/register" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = $testUsername
        email = "test_$randomId@test.com"
        password = "testpass123"
    }) `
    -UseBasicParsing `
    -ErrorAction SilentlyContinue | Out-Null

$loginResp = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = $testUsername
        password = "testpass123"
    }) `
    -UseBasicParsing

$data = $loginResp.Content | ConvertFrom-Json
$token = $data.token

Write-Host "   Token: $($token.Substring(0, 30))..." -ForegroundColor Green
Write-Host ""

# Step 2: Call logout with proper headers
Write-Host "[STEP 2] Call logout endpoint..." -ForegroundColor Yellow
Write-Host "   URL: $ApiBase/auth/logout" -ForegroundColor Gray
Write-Host "   Method: POST" -ForegroundColor Gray
Write-Host "   Authorization: Bearer <token>" -ForegroundColor Gray
Write-Host ""

try {
    $logoutResp = Invoke-WebRequest -Uri "$ApiBase/auth/logout" `
        -Method POST `
        -Headers @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -UseBasicParsing `
        -ErrorAction Stop
    
    $logoutData = $logoutResp.Content | ConvertFrom-Json
    
    Write-Host "   SUCCESS!" -ForegroundColor Green
    Write-Host "   Status: $($logoutResp.StatusCode)" -ForegroundColor Green
    Write-Host "   Message: $($logoutData.message)" -ForegroundColor Green
    Write-Host ""
    
} catch {
    Write-Host "   FAILED!" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host ""
    exit 1
}

# Step 3: Verify token is now invalid
Write-Host "[STEP 3] Verify token is now invalid..." -ForegroundColor Yellow

try {
    $verifyResp = Invoke-WebRequest -Uri "$ApiBase/users" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "   FAILED - Token still valid!" -ForegroundColor Red
    exit 1
    
} catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    
    if ($statusCode -eq 401) {
        Write-Host "   SUCCESS!" -ForegroundColor Green
        Write-Host "   Token properly invalidated (401)" -ForegroundColor Green
    } else {
        Write-Host "   Unexpected status: $statusCode" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "======================================" -ForegroundColor Green
Write-Host "Logout endpoint is working correctly!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""
