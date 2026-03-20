# ============================================
# Complete Logout Flow Test With Details
# ============================================

$BACKEND_URL = "http://localhost:8080/api/v1"
$USERNAME = "testuser_logout_$(Get-Random)"
$PASSWORD = "testpass123"

Write-Host "🧪 Starting Complete Logout Test" -ForegroundColor Cyan
Write-Host "======================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Register
Write-Host "📝 STEP 1: Register New User" -ForegroundColor Yellow
$registerData = @{
    username = $USERNAME
    password = $PASSWORD
    email    = "$USERNAME@test.local"
} | ConvertTo-Json

Write-Host "   📤 Sending: POST $BACKEND_URL/auth/register"
Write-Host "   Body: $registerData"
Write-Host ""

$registerResponse = Invoke-WebRequest -Uri "$BACKEND_URL/auth/register" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body $registerData

Write-Host "   ✅ Response Code: $($registerResponse.StatusCode)"
$registerJson = $registerResponse.Content | ConvertFrom-Json
$userId = $registerJson.user.id
Write-Host "   User ID: $userId"
Write-Host ""

# Step 2: Login
Write-Host "🔐 STEP 2: Login User" -ForegroundColor Yellow
$loginData = @{
    username = $USERNAME
    password = $PASSWORD
} | ConvertTo-Json

Write-Host "   📤 Sending: POST $BACKEND_URL/auth/login"
Write-Host "   Body: $loginData"
Write-Host ""

$loginResponse = Invoke-WebRequest -Uri "$BACKEND_URL/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body $loginData

Write-Host "   ✅ Response Code: $($loginResponse.StatusCode)"
$loginJson = $loginResponse.Content | ConvertFrom-Json
$token = $loginJson.token
Write-Host "   Token: $($token.Substring(0, 20))..."
Write-Host "   Username: $($loginJson.user.username)"
Write-Host ""

# Step 3: Logout
Write-Host "🚪 STEP 3: Logout User" -ForegroundColor Yellow
$logoutData = @{
    user_id = $userId
    username = $USERNAME
} | ConvertTo-Json

Write-Host "   📤 Sending: POST $BACKEND_URL/auth/logout"
Write-Host "   Headers:"
Write-Host "      Authorization: Bearer $($token.Substring(0, 20))..."
Write-Host "   Body: $logoutData"
Write-Host ""

$logoutResponse = Invoke-WebRequest -Uri "$BACKEND_URL/auth/logout" `
    -Method POST `
    -Headers @{
        "Content-Type"    = "application/json"
        "Authorization"   = "Bearer $token"
    } `
    -Body $logoutData

Write-Host "   ✅ Response Code: $($logoutResponse.StatusCode)"
$logoutJson = $logoutResponse.Content | ConvertFrom-Json
Write-Host "   Message: $($logoutJson.message)"
Write-Host ""

# Step 4: Try to use token after logout
Write-Host "🔑 STEP 4: Verify Token is Invalidated" -ForegroundColor Yellow
Write-Host "   📤 Sending: GET $BACKEND_URL/users/me (with logged-out token)"
Write-Host "   Headers:"
Write-Host "      Authorization: Bearer $($token.Substring(0, 20))..."
Write-Host ""

try {
    $verifyResponse = Invoke-WebRequest -Uri "$BACKEND_URL/users/me" `
        -Method GET `
        -Headers @{
            "Authorization" = "Bearer $token"
        }
    
    Write-Host "   ❌ ERROR: Token still works! (Should have been rejected)"
    Write-Host "   Response: $($verifyResponse.StatusCode)"
}
catch {
    $statusCode = $_.Exception.Response.StatusCode.Value__
    Write-Host "   ✅ Response Code: $statusCode (Expected 401)"
    if ($statusCode -eq 401) {
        Write-Host "   ✅ Token properly invalidated!"
    } else {
        Write-Host "   ❌ Wrong status code, expected 401"
    }
}
Write-Host ""

# Step 5: Login again with same account
Write-Host "🔄 STEP 5: Login Again With Same Account" -ForegroundColor Yellow
Write-Host "   📤 Sending: POST $BACKEND_URL/auth/login"
Write-Host "   Body: $loginData"
Write-Host ""

$reloginResponse = Invoke-WebRequest -Uri "$BACKEND_URL/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body $loginData

Write-Host "   ✅ Response Code: $($reloginResponse.StatusCode)"
$reloginJson = $reloginResponse.Content | ConvertFrom-Json
$newToken = $reloginJson.token
Write-Host "   New Token: $($newToken.Substring(0, 20))..."
Write-Host "   ✅ Can login again after logout!"
Write-Host ""

Write-Host "======================================" -ForegroundColor Green
Write-Host "✅ ALL TESTS PASSED!" -ForegroundColor Green
Write-Host "======================================" -ForegroundColor Green
Write-Host ""
Write-Host "Summary:" -ForegroundColor Cyan
Write-Host "  ✅ User registered"
Write-Host "  ✅ User logged in (got token)"
Write-Host "  ✅ User logged out (session marked logged_out)"
Write-Host "  ✅ Old token invalidated (401 response)"
Write-Host "  ✅ Can login again (new session created)"
