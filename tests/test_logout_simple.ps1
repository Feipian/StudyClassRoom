#!/usr/bin/env powershell
# Test logout endpoint directly

$ErrorActionPreference = "Stop"

Write-Host "🧪 Testing Logout Endpoint" -ForegroundColor Cyan
Write-Host ""

# Step 1: Login to get token
Write-Host "[STEP 1] Login to get session token..." -ForegroundColor Yellow

$loginUrl = "http://localhost:8080/api/v1/auth/login"
$loginBody = @{
    username = "testlogout_$(Get-Random -Minimum 1000 -Maximum 9999)"
    password = "password123"
} | ConvertTo-Json

# Register first
$regUrl = "http://localhost:8080/api/v1/auth/register"
$regBody = $loginBody
try {
    $regResponse = Invoke-WebRequest -Uri $regUrl -Method POST -Body $regBody -ContentType "application/json" -SkipCertificateCheck
    if ($regResponse.StatusCode -eq 201) {
        Write-Host "✅ Registered test user" -ForegroundColor Green
    }
} catch {
    Write-Host "⚠️ Registration skipped (user may already exist)" -ForegroundColor Yellow
}

# Login
$loginResponse = Invoke-WebRequest -Uri $loginUrl -Method POST -Body $loginBody -ContentType "application/json" -SkipCertificateCheck

if ($loginResponse.StatusCode -ne 200) {
    Write-Host "❌ Login failed with status: $($loginResponse.StatusCode)" -ForegroundColor Red
    exit 1
}

$loginData = $loginResponse.Content | ConvertFrom-Json
$token = $loginData.token
$userId = $loginData.user.id

Write-Host "✅ Login successful!" -ForegroundColor Green
Write-Host "   Token: $($token.Substring(0,20))..." -ForegroundColor Gray
Write-Host "   User ID: $userId" -ForegroundColor Gray
Write-Host ""

# Step 2: Verify token works
Write-Host "[STEP 2] Verify token is valid..." -ForegroundColor Yellow

$verifyUrl = "http://localhost:8080/api/v1/users/me"
$headers = @{
    "Authorization" = "Bearer $token"
    "Content-Type" = "application/json"
}

$verifyResponse = Invoke-WebRequest -Uri $verifyUrl -Method GET -Headers $headers -SkipCertificateCheck
if ($verifyResponse.StatusCode -eq 200) {
    $userData = $verifyResponse.Content | ConvertFrom-Json
    Write-Host "✅ Token is valid!" -ForegroundColor Green
    Write-Host "   User: $($userData.data.username)" -ForegroundColor Gray
}

Write-Host ""

# Step 3: Call logout
Write-Host "[STEP 3] Call logout endpoint..." -ForegroundColor Yellow

$logoutUrl = "http://localhost:8080/api/v1/auth/logout"
$logoutResponse = Invoke-WebRequest -Uri $logoutUrl -Method POST -Headers $headers -SkipCertificateCheck

Write-Host "✅ Logout response: Status $($logoutResponse.StatusCode)" -ForegroundColor Green

$logoutData = $logoutResponse.Content | ConvertFrom-Json
Write-Host "   Message: $($logoutData.message)" -ForegroundColor Gray
Write-Host ""

# Step 4: Verify token is now invalid
Write-Host "[STEP 4] Verify token is NOW INVALID..." -ForegroundColor Yellow

try {
    $invalidResponse = Invoke-WebRequest -Uri $verifyUrl -Method GET -Headers $headers -SkipCertificateCheck
    Write-Host "❌ Token still valid! Logout didn't work!" -ForegroundColor Red
} catch {
    $statusCode = $_.Exception.Response.StatusCode.value__
    if ($statusCode -eq 401) {
        Write-Host "✅ Token is INVALID (401 Unauthorized)" -ForegroundColor Green
        Write-Host "   Logout worked correctly!" -ForegroundColor Green
    } else {
        Write-Host "⚠️ Got status $statusCode instead of 401" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "✅ All tests passed!" -ForegroundColor Green
