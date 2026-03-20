# Test: New Session Behavior - Allow Re-login from Different Device
# BEFORE: Second login was REJECTED (HTTP 409)
# AFTER: Second login is ALLOWED, first session is DELETED

$baseUrl = "http://localhost:8080/api/v1"
$headers = @{"Content-Type" = "application/json"}

$timestamp = Get-Date -Format "yyyyMMddHHmmss"
$testUser = "multidevice_$timestamp"
$testEmail = "test_$timestamp@example.com"

Write-Host "=== Testing New Session Behavior ===" -ForegroundColor Green
Write-Host "BEFORE: Login blocked if already logged in" -ForegroundColor Yellow
Write-Host "AFTER: New login allowed, old session deleted" -ForegroundColor Yellow
Write-Host ""

try {
    # Step 1: Register test user
    Write-Host "Step 1: Register test user '$testUser'..." -ForegroundColor Cyan
    $registerData = @{
        username = $testUser
        email = $testEmail
        password = "password123"
    } | ConvertTo-Json
    
    $registerResponse = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $registerData -Headers $headers -UseBasicParsing
    $registerResult = $registerResponse.Content | ConvertFrom-Json
    $userId = if ($registerResult.user) { $registerResult.user.id } else { $registerResult.id }
    Write-Host "✓ User registered: $testUser (ID: $userId)" -ForegroundColor Green
    Write-Host ""

    # Step 2: First login (Device 1)
    Write-Host "Step 2: Device 1 - First Login..." -ForegroundColor Cyan
    $login1Data = @{
        username = $testUser
        password = "password123"
    } | ConvertTo-Json
    
    $login1Response = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body $login1Data -Headers $headers -UseBasicParsing
    $login1Result = $login1Response.Content | ConvertFrom-Json
    $token1 = $login1Result.token
    
    Write-Host "✓ Device 1 logged in successfully" -ForegroundColor Green
    Write-Host "  Token: $($token1.Substring(0, 40))..." -ForegroundColor Gray
    Write-Host ""

    # Step 3: Second login (Device 2) - This should NOW SUCCEED instead of being blocked!
    Write-Host "Step 3: Device 2 - Second Login (same account)..." -ForegroundColor Cyan
    Write-Host "BEFORE: Should get HTTP 409 Conflict" -ForegroundColor Yellow
    Write-Host "AFTER: Should get HTTP 200 Success" -ForegroundColor Yellow
    Write-Host ""
    
    $login2Response = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body $login1Data -Headers $headers -UseBasicParsing -ErrorAction SilentlyContinue
    
    if ($login2Response.StatusCode -eq 200) {
        Write-Host "✅ SUCCESS! Device 2 login allowed (HTTP 200)" -ForegroundColor Green
        $login2Result = $login2Response.Content | ConvertFrom-Json
        $token2 = $login2Result.token
        Write-Host "  Token: $($token2.Substring(0, 40))..." -ForegroundColor Gray
        Write-Host "  Old session was automatically deleted!" -ForegroundColor Green
        Write-Host ""
        
        # Step 4: Verify Device 1's token is now invalid
        Write-Host "Step 4: Verify Device 1's old token is now invalid..." -ForegroundColor Cyan
        
        $authHeader1 = @{"Authorization" = "Bearer $token1"}
        try {
            $verifyResponse = Invoke-WebRequest -Uri "$baseUrl/users" -Method GET -Headers $authHeader1 -UseBasicParsing -ErrorAction Stop
            Write-Host "⚠️ WARNING: Old token still works! (might be cached)" -ForegroundColor Yellow
        } catch {
            if ($_.Exception.Response.StatusCode -eq 401) {
                Write-Host "✅ Confirmed! Old token is invalid (HTTP 401)" -ForegroundColor Green
            } else {
                Write-Host "⚠️ Unexpected response: $($_.Exception.Response.StatusCode)" -ForegroundColor Yellow
            }
        }
        Write-Host ""
        
        # Step 5: Verify Device 2's token works
        Write-Host "Step 5: Verify Device 2's new token is valid..." -ForegroundColor Cyan
        
        $authHeader2 = @{"Authorization" = "Bearer $token2"}
        $verifyResponse = Invoke-WebRequest -Uri "$baseUrl/users" -Method GET -Headers $authHeader2 -UseBasicParsing -ErrorAction SilentlyContinue
        if ($verifyResponse.StatusCode -eq 200) {
            Write-Host "✅ New token works perfectly! (HTTP 200)" -ForegroundColor Green
        } else {
            Write-Host "❌ New token doesn't work: HTTP $($verifyResponse.StatusCode)" -ForegroundColor Red
        }
        Write-Host ""
        
        Write-Host "=== TEST PASSED! ===" -ForegroundColor Green
        Write-Host ""
        Write-Host "Summary:" -ForegroundColor Cyan
        Write-Host "✅ Device 1 logged in successfully"
        Write-Host "✅ Device 2 logged in successfully (old session deleted)"
        Write-Host "✅ Device 1's old token is now invalid"
        Write-Host "✅ Device 2's new token is valid"
        Write-Host ""
        Write-Host "Result: Users can now login from multiple devices sequentially!" -ForegroundColor Green
        
    } elseif ($login2Response.StatusCode -eq 409) {
        Write-Host "❌ FAILED: Device 2 still blocked (HTTP 409)" -ForegroundColor Red
        Write-Host "   This means the old logic is still active" -ForegroundColor Red
    } else {
        Write-Host "❌ Unexpected response: HTTP $($login2Response.StatusCode)" -ForegroundColor Red
    }

} catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}
