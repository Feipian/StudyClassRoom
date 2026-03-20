# Test logout endpoint

param(
    [string]$ApiBase = "http://localhost:8080/api/v1"
)

Write-Host ""
Write-Host "Testing Logout Endpoint" -ForegroundColor Cyan
Write-Host "======================" -ForegroundColor Cyan
Write-Host ""

# Register user
$randomId = Get-Random -Minimum 1000 -Maximum 9999
$testUsername = "testuser_$randomId"
$testEmail = "test_$randomId@test.com"

Write-Host "[1] Register user..." -ForegroundColor Yellow
Invoke-WebRequest -Uri "$ApiBase/auth/register" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = $testUsername
        email = $testEmail
        password = "testpass123"
    }) `
    -UseBasicParsing `
    -ErrorAction SilentlyContinue | Out-Null

# Login
Write-Host "[2] Login..." -ForegroundColor Yellow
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

Write-Host "   Got token: $($token.Substring(0, 30))..." -ForegroundColor Green
Write-Host ""

# Try logout
Write-Host "[3] Logout..." -ForegroundColor Yellow

try {
    $logoutResp = Invoke-WebRequest -Uri "$ApiBase/auth/logout" `
        -Method POST `
        -Headers @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "   SUCCESS (Status $($logoutResp.StatusCode))" -ForegroundColor Green
    $logoutData = $logoutResp.Content | ConvertFrom-Json
    Write-Host "   Message: $($logoutData.message)" -ForegroundColor Gray
    
} catch {
    Write-Host "   FAILED!" -ForegroundColor Red
    Write-Host "   Error: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Verify token is now invalid
Write-Host "[4] Verify token is invalid after logout..." -ForegroundColor Yellow

try {
    $verifyResp = Invoke-WebRequest -Uri "$ApiBase/users" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token"
            "Content-Type" = "application/json"
        } `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "   FAILED - Token should be invalid!" -ForegroundColor Red
    exit 1
    
} catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    
    if ($statusCode -eq 401) {
        Write-Host "   SUCCESS - Token properly invalidated (401)" -ForegroundColor Green
    } else {
        Write-Host "   UNEXPECTED - Status $statusCode" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "======================" -ForegroundColor Cyan
Write-Host "Logout test PASSED!" -ForegroundColor Green
Write-Host "======================" -ForegroundColor Cyan
