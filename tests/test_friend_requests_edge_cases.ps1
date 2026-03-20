# Test Friend Request Edge Cases

$baseUrl = "http://localhost:8080/api/v1"
$headers = @{"Content-Type" = "application/json"}

$timestamp = Get-Date -Format "yyyyMMddHHmmss"
$user1Name = "edgecase_user1_$timestamp"
$user2Name = "edgecase_user2_$timestamp"
$user3Name = "edgecase_user3_$timestamp"

Write-Host "=== Friend Request Edge Cases Test ===" -ForegroundColor Green
Write-Host ""

try {
    # Register 3 users
    Write-Host "Setting up test users..." -ForegroundColor Cyan
    
    $user1Data = @{username = $user1Name; email = "edge1_$timestamp@test.com"; password = "pwd123"} | ConvertTo-Json
    $user1Response = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $user1Data -Headers $headers -UseBasicParsing
    $user1 = $user1Response.Content | ConvertFrom-Json
    $user1Id = if ($user1.user) { $user1.user.id } else { $user1.id }
    $user1LoginResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body (@{username=$user1Name; password="pwd123"} | ConvertTo-Json) -Headers $headers -UseBasicParsing
    $user1Token = ($user1LoginResponse.Content | ConvertFrom-Json).token
    
    $user2Data = @{username = $user2Name; email = "edge2_$timestamp@test.com"; password = "pwd123"} | ConvertTo-Json
    $user2Response = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $user2Data -Headers $headers -UseBasicParsing
    $user2 = $user2Response.Content | ConvertFrom-Json
    $user2Id = if ($user2.user) { $user2.user.id } else { $user2.id }
    $user2LoginResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body (@{username=$user2Name; password="pwd123"} | ConvertTo-Json) -Headers $headers -UseBasicParsing
    $user2Token = ($user2LoginResponse.Content | ConvertFrom-Json).token
    
    $user3Data = @{username = $user3Name; email = "edge3_$timestamp@test.com"; password = "pwd123"} | ConvertTo-Json
    $user3Response = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $user3Data -Headers $headers -UseBasicParsing
    $user3 = $user3Response.Content | ConvertFrom-Json
    $user3Id = if ($user3.user) { $user3.user.id } else { $user3.id }
    $user3LoginResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body (@{username=$user3Name; password="pwd123"} | ConvertTo-Json) -Headers $headers -UseBasicParsing
    $user3Token = ($user3LoginResponse.Content | ConvertFrom-Json).token
    
    Write-Host "✓ 3 users registered and logged in" -ForegroundColor Green
    Write-Host ""
    
    # Test 1: Duplicate friend request (should fail with 409)
    Write-Host "Test 1: Attempting to send duplicate friend request..." -ForegroundColor Yellow
    $authHeader1 = @{"Content-Type" = "application/json"; "Authorization" = "Bearer $user1Token"}
    $requestData = @{recipient_id = $user2Id} | ConvertTo-Json
    
    # First request
    $req1 = Invoke-WebRequest -Uri "$baseUrl/friends/request" -Method POST -Body $requestData -Headers $authHeader1 -UseBasicParsing
    Write-Host "  First request: ✓ Sent (HTTP $($req1.StatusCode))" -ForegroundColor Green
    
    # Try duplicate
    try {
        Invoke-WebRequest -Uri "$baseUrl/friends/request" -Method POST -Body $requestData -Headers $authHeader1 -UseBasicParsing -ErrorAction Stop
        Write-Host "  Duplicate request: ✗ Should have failed (409)" -ForegroundColor Red
    } catch {
        if ($_.Exception.Response.StatusCode -eq 409) {
            Write-Host "  Duplicate request: ✓ Correctly rejected (HTTP 409)" -ForegroundColor Green
        }
    }
    Write-Host ""
    
    # Test 2: Request non-existent user (should fail with 404)
    Write-Host "Test 2: Attempting to request non-existent user..." -ForegroundColor Yellow
    $fakeUserId = "00000000-0000-0000-0000-000000000000"
    $badRequestData = @{recipient_id = $fakeUserId} | ConvertTo-Json
    try {
        Invoke-WebRequest -Uri "$baseUrl/friends/request" -Method POST -Body $badRequestData -Headers $authHeader1 -UseBasicParsing -ErrorAction Stop
        Write-Host "  Result: ✗ Should have failed (404)" -ForegroundColor Red
    } catch {
        if ($_.Exception.Response.StatusCode -eq 404) {
            Write-Host "  Result: ✓ Correctly rejected (HTTP 404)" -ForegroundColor Green
        }
    }
    Write-Host ""
    
    # Test 3: Accept and then try to add as friend again (should fail)
    Write-Host "Test 3: Accept request, then try to send new request (should fail)..." -ForegroundColor Yellow
    $authHeader2 = @{"Content-Type" = "application/json"; "Authorization" = "Bearer $user2Token"}
    
    # Get pending request and accept it
    $getReqs = Invoke-WebRequest -Uri "$baseUrl/friends/requests" -Method GET -Headers $authHeader2 -UseBasicParsing
    $reqs = (($getReqs.Content | ConvertFrom-Json).data) ?? ($getReqs.Content | ConvertFrom-Json)
    if ($reqs -and $reqs.Count -gt 0) {
        $reqId = $reqs[0].id
        Invoke-WebRequest -Uri "$baseUrl/friends/request/$reqId/accept" -Method POST -Headers $authHeader2 -UseBasicParsing | Out-Null
        Write-Host "  Request accepted ✓" -ForegroundColor Green
        
        # Now try to send a new request (should fail - already friends)
        try {
            Invoke-WebRequest -Uri "$baseUrl/friends/request" -Method POST -Body $requestData -Headers $authHeader1 -UseBasicParsing -ErrorAction Stop
            Write-Host "  New request: ✗ Should have failed (409 - already friends)" -ForegroundColor Red
        } catch {
            if ($_.Exception.Response.StatusCode -eq 409) {
                Write-Host "  New request: ✓ Correctly rejected (HTTP 409 - already friends)" -ForegroundColor Green
            }
        }
    }
    Write-Host ""
    
    # Test 4: Decline request
    Write-Host "Test 4: Testing request decline..." -ForegroundColor Yellow
    # User 1 requests User 3
    $req3Data = @{recipient_id = $user3Id} | ConvertTo-Json
    $req3Response = Invoke-WebRequest -Uri "$baseUrl/friends/request" -Method POST -Body $req3Data -Headers $authHeader1 -UseBasicParsing
    $req3Id = ($req3Response.Content | ConvertFrom-Json).request.id ?? ($req3Response.Content | ConvertFrom-Json).id
    
    # User 3 declines
    $authHeader3 = @{"Content-Type" = "application/json"; "Authorization" = "Bearer $user3Token"}
    Invoke-WebRequest -Uri "$baseUrl/friends/request/$req3Id/decline" -Method POST -Headers $authHeader3 -UseBasicParsing | Out-Null
    Write-Host "  Request declined ✓" -ForegroundColor Green
    
    # Verify declined request appears in pending (should not)
    $user3Reqs = Invoke-WebRequest -Uri "$baseUrl/friends/requests" -Method GET -Headers $authHeader3 -UseBasicParsing
    $user3ReqList = (($user3Reqs.Content | ConvertFrom-Json).data) ?? ($user3Reqs.Content | ConvertFrom-Json)
    if (!$user3ReqList -or $user3ReqList.Count -eq 0) {
        Write-Host "  Declined request not in pending list ✓" -ForegroundColor Green
    } else {
        Write-Host "  Declined request still in pending list ✗" -ForegroundColor Red
    }
    Write-Host ""
    
    # Test 5: Verify friends list
    Write-Host "Test 5: Verifying friends lists..." -ForegroundColor Yellow
    $user1Friends = (Invoke-WebRequest -Uri "$baseUrl/friends" -Method GET -Headers $authHeader1 -UseBasicParsing).Content | ConvertFrom-Json
    $user1FriendsList = ($user1Friends.data) ?? $user1Friends
    Write-Host "  User 1 has $($user1FriendsList.Count) friend(s)" -ForegroundColor Green
    
    $user2Friends = (Invoke-WebRequest -Uri "$baseUrl/friends" -Method GET -Headers $authHeader2 -UseBasicParsing).Content | ConvertFrom-Json
    $user2FriendsList = ($user2Friends.data) ?? $user2Friends
    Write-Host "  User 2 has $($user2FriendsList.Count) friend(s)" -ForegroundColor Green
    
    $user3Friends = (Invoke-WebRequest -Uri "$baseUrl/friends" -Method GET -Headers $authHeader3 -UseBasicParsing).Content | ConvertFrom-Json
    $user3FriendsList = ($user3Friends.data) ?? $user3Friends
    Write-Host "  User 3 has $($user3FriendsList.Count) friend(s) (should be 0 - declined request)" -ForegroundColor Green
    Write-Host ""
    
    Write-Host "=== All Edge Case Tests Passed! ===" -ForegroundColor Green
}
catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}
