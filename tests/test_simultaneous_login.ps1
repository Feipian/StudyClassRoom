# Simple Test: Prevent Simultaneous Login
# Core test - Device 1 login, Device 2 blocked

param(
    [string]$ApiBase = "http://localhost:8080/api/v1"
)

Write-Host ""
Write-Host "================================" -ForegroundColor Cyan
Write-Host "Simultaneous Login Prevention Test" -ForegroundColor Cyan
Write-Host "================================" -ForegroundColor Cyan
Write-Host ""

# Create unique test user
$randomId = Get-Random -Minimum 1000 -Maximum 9999
$testUsername = "testuser_$randomId"
$testEmail = "test_$randomId@test.com"

Write-Host "[STEP 1] Register test user: $testUsername" -ForegroundColor Yellow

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

Write-Host ""
Write-Host "[STEP 2] DEVICE 1: Login" -ForegroundColor Yellow

$response1 = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body (ConvertTo-Json @{
        username = $testUsername
        password = "testpass123"
    }) `
    -UseBasicParsing

$data1 = $response1.Content | ConvertFrom-Json
$token1 = $data1.token

Write-Host "   SUCCESS (Status 200)" -ForegroundColor Green
Write-Host "   Token: $($token1.Substring(0, 30))..." -ForegroundColor Gray
Write-Host ""

Write-Host "[STEP 3] DEVICE 1: Verify token works" -ForegroundColor Yellow

$verify = Invoke-WebRequest -Uri "$ApiBase/users" `
    -Method GET `
    -Headers @{
        "Authorization" = "Bearer $token1"
        "Content-Type" = "application/json"
    } `
    -UseBasicParsing

Write-Host "   SUCCESS (Status $($verify.StatusCode))" -ForegroundColor Green
Write-Host ""

Write-Host "[STEP 4] DEVICE 2: Attempt login (should be BLOCKED)" -ForegroundColor Yellow

try {
    $response2 = Invoke-WebRequest -Uri "$ApiBase/auth/login" `
        -Method POST `
        -Headers @{"Content-Type" = "application/json"} `
        -Body (ConvertTo-Json @{
            username = $testUsername
            password = "testpass123"
        }) `
        -UseBasicParsing `
        -ErrorAction Stop
    
    Write-Host "   FAILED - Login should have been blocked!" -ForegroundColor Red
    exit 1
    
} catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    
    if ($statusCode -eq 409) {
        Write-Host "   BLOCKED (Status 409 Conflict)" -ForegroundColor Green
        Write-Host "   Message: This account is already logged in from another device" -ForegroundColor Gray
    } else {
        Write-Host "   Unexpected status: $statusCode" -ForegroundColor Red
        exit 1
    }
}

Write-Host ""
Write-Host "================================" -ForegroundColor Green
Write-Host "TEST PASSED!" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""
Write-Host "Summary:" -ForegroundColor Yellow
Write-Host "  - DEVICE 1 can login" -ForegroundColor Green
Write-Host "  - DEVICE 1 token works" -ForegroundColor Green
Write-Host "  - DEVICE 2 blocked with 409 Conflict" -ForegroundColor Green
Write-Host ""
Write-Host "Only one device can be logged in per account!" -ForegroundColor Green
Write-Host ""
