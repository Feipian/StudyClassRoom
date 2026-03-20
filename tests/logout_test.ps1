# Test logout endpoint
$baseUrl = "http://localhost:8080"
$username = "mmmm"
$password = "test123"

Write-Host "=== Testing Logout Endpoint ===" -ForegroundColor Cyan

# Step 1: Login to get token
Write-Host "`n1. Logging in as '$username'..." -ForegroundColor Yellow
$loginBody = @{
    username = $username
    password = $password
} | ConvertTo-Json

$loginResponse = Invoke-WebRequest -Uri "$baseUrl/api/v1/auth/login" `
    -Method POST `
    -Headers @{"Content-Type" = "application/json"} `
    -Body $loginBody `
    -ErrorAction SilentlyContinue

if ($loginResponse.StatusCode -eq 409) {
    Write-Host "User already logged in. Extracting active token from error..." -ForegroundColor Red
    $loginData = $loginResponse.Content | ConvertFrom-Json
    Write-Host "Error: $($loginData.message)" -ForegroundColor Red
    Write-Host "Session expires at: $($loginData.expires_at)" -ForegroundColor Yellow
    
    # Since we can't get the old token, let's try to force logout by hitting database
    # Option: Delete old sessions directly
    Write-Host "`n2. Force clearing old sessions from database..." -ForegroundColor Yellow
    docker exec learning-classroom-backend sh -c 'cd /app && sqlite3 classroom.db "DELETE FROM sessions WHERE user_id IN (SELECT id FROM users WHERE username = '\''mmmm'\'');"' 2>&1
    
    Write-Host "Old sessions cleared. Now trying to login again..." -ForegroundColor Green
    Start-Sleep -Seconds 1
    
    $loginResponse = Invoke-WebRequest -Uri "$baseUrl/api/v1/auth/login" `
        -Method POST `
        -Headers @{"Content-Type" = "application/json"} `
        -Body $loginBody `
        -ErrorAction SilentlyContinue
}

if ($loginResponse.StatusCode -eq 200) {
    $loginData = $loginResponse.Content | ConvertFrom-Json
    $token = $loginData.token
    Write-Host "✅ Login successful! Token received" -ForegroundColor Green
    Write-Host "Token: $($token.Substring(0, 50))..." -ForegroundColor Gray
    
    # Step 2: Logout with the token
    Write-Host "`n3. Calling logout endpoint with token..." -ForegroundColor Yellow
    $logoutResponse = Invoke-WebRequest -Uri "$baseUrl/api/v1/auth/logout" `
        -Method POST `
        -Headers @{"Authorization" = "Bearer $token"} `
        -ErrorAction SilentlyContinue
    
    if ($logoutResponse.StatusCode -eq 200) {
        $logoutData = $logoutResponse.Content | ConvertFrom-Json
        Write-Host "✅ Logout successful!" -ForegroundColor Green
        Write-Host "Message: $($logoutData.message)" -ForegroundColor Green
        
        # Step 3: Try to login again to confirm session was cleared
        Write-Host "`n4. Trying to login again to confirm session was cleared..." -ForegroundColor Yellow
        $loginResponse2 = Invoke-WebRequest -Uri "$baseUrl/api/v1/auth/login" `
            -Method POST `
            -Headers @{"Content-Type" = "application/json"} `
            -Body $loginBody `
            -ErrorAction SilentlyContinue
        
        if ($loginResponse2.StatusCode -eq 200) {
            Write-Host "✅ Second login successful! Session cleared successfully." -ForegroundColor Green
            $loginData2 = $loginResponse2.Content | ConvertFrom-Json
            Write-Host "New token: $($loginData2.token.Substring(0, 50))..." -ForegroundColor Gray
        } else {
            Write-Host "❌ Second login failed: $($loginResponse2.StatusCode)" -ForegroundColor Red
            Write-Host $loginResponse2.Content -ForegroundColor Red
        }
    } else {
        Write-Host "❌ Logout failed: $($logoutResponse.StatusCode)" -ForegroundColor Red
        Write-Host $logoutResponse.Content -ForegroundColor Red
    }
} else {
    Write-Host "❌ Login failed: $($loginResponse.StatusCode)" -ForegroundColor Red
    Write-Host $loginResponse.Content -ForegroundColor Red
}
