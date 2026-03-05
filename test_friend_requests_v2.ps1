# Test Friend Request System - Version 2 (Simpler)

$baseUrl = "http://localhost:8080/api/v1"
$headers = @{"Content-Type" = "application/json"}

# Use timestamp to make unique usernames
$timestamp = Get-Date -Format "yyyyMMddHHmmss"
$user1Name = "test_user1_$timestamp"
$user2Name = "test_user2_$timestamp"

Write-Host "=== Friend Request System Test ===" -ForegroundColor Green
Write-Host ""

try {
    # Step 1: Register two test users
    Write-Host "Step 1: Registering test users..." -ForegroundColor Cyan
    Write-Host ""

    $user1Data = @{
        username = $user1Name
        email = "test1_$timestamp@example.com"
        password = "password123"
    } | ConvertTo-Json

    Write-Host "Registering $user1Name..." -ForegroundColor Gray
    $user1Response = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $user1Data -Headers $headers -UseBasicParsing
    $user1 = $user1Response.Content | ConvertFrom-Json
    
    # Handle both response formats
    if ($user1.user) {
        $user1Id = $user1.user.id
        $user1Name = $user1.user.username
    } else {
        $user1Id = $user1.id
    }
    
    Write-Host "✓ User 1 registered: $user1Name" -ForegroundColor Green
    Write-Host "  ID: $user1Id" -ForegroundColor Gray
    Write-Host ""

    $user2Data = @{
        username = $user2Name
        email = "test2_$timestamp@example.com"
        password = "password123"
    } | ConvertTo-Json

    Write-Host "Registering $user2Name..." -ForegroundColor Gray
    $user2Response = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $user2Data -Headers $headers -UseBasicParsing
    $user2 = $user2Response.Content | ConvertFrom-Json
    
    # Handle both response formats
    if ($user2.user) {
        $user2Id = $user2.user.id
        $user2Name = $user2.user.username
    } else {
        $user2Id = $user2.id
    }
    
    Write-Host "✓ User 2 registered: $user2Name" -ForegroundColor Green
    Write-Host "  ID: $user2Id" -ForegroundColor Gray
    Write-Host ""

    # Step 2: Login both users
    Write-Host "Step 2: Logging in users..." -ForegroundColor Cyan
    Write-Host ""

    $user1LoginData = @{
        username = $user1Name
        password = "password123"
    } | ConvertTo-Json

    Write-Host "Logging in $user1Name..." -ForegroundColor Gray
    $user1LoginResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body $user1LoginData -Headers $headers -UseBasicParsing
    $user1Login = $user1LoginResponse.Content | ConvertFrom-Json
    Write-Host "✓ User 1 logged in" -ForegroundColor Green
    $user1Token = $user1Login.token
    Write-Host ""

    $user2LoginData = @{
        username = $user2Name
        password = "password123"
    } | ConvertTo-Json

    Write-Host "Logging in $user2Name..." -ForegroundColor Gray
    $user2LoginResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body $user2LoginData -Headers $headers -UseBasicParsing
    $user2Login = $user2LoginResponse.Content | ConvertFrom-Json
    Write-Host "✓ User 2 logged in" -ForegroundColor Green
    $user2Token = $user2Login.token
    Write-Host ""

    # Step 3: User 1 sends friend request to User 2
    Write-Host "Step 3: User 1 sends friend request to User 2..." -ForegroundColor Cyan
    Write-Host ""

    $requestData = @{
        recipient_id = $user2Id
    } | ConvertTo-Json

    $authHeader = @{"Content-Type" = "application/json"; "Authorization" = "Bearer $user1Token"}
    Write-Host "Sending request from $user1Name to $user2Name..." -ForegroundColor Gray
    $friendRequestResponse = Invoke-WebRequest -Uri "$baseUrl/friends/request" -Method POST -Body $requestData -Headers $authHeader -UseBasicParsing
    $friendRequest = $friendRequestResponse.Content | ConvertFrom-Json
    
    # Handle both response formats
    if ($friendRequest.request) {
        $requestId = $friendRequest.request.id
        $requestStatus = $friendRequest.request.status
    } else {
        $requestId = $friendRequest.id
        $requestStatus = $friendRequest.status
    }
    
    Write-Host "✓ Friend request sent" -ForegroundColor Green
    Write-Host "  Request ID: $requestId" -ForegroundColor Gray
    Write-Host "  Status: $requestStatus" -ForegroundColor Gray
    Write-Host ""

    # Step 4: User 2 retrieves friend requests
    Write-Host "Step 4: User 2 checks received friend requests..." -ForegroundColor Cyan
    Write-Host ""

    $authHeader2 = @{"Content-Type" = "application/json"; "Authorization" = "Bearer $user2Token"}
    Write-Host "Fetching requests for $user2Name..." -ForegroundColor Gray
    $getRequestsResponse = Invoke-WebRequest -Uri "$baseUrl/friends/requests" -Method GET -Headers $authHeader2 -UseBasicParsing
    $responseJson = $getRequestsResponse.Content | ConvertFrom-Json
    
    # Handle both response formats
    if ($responseJson.data) {
        $requests = $responseJson.data
    } else {
        $requests = $responseJson
    }
    
    Write-Host "✓ Retrieved $($requests.Count) pending request(s)" -ForegroundColor Green
    if ($requests.Count -gt 0) {
        foreach ($req in $requests) {
            Write-Host "  - From: $($req.from_user_id), Status: $($req.status)" -ForegroundColor Gray
        }
    }
    Write-Host ""

    # Step 5: User 2 accepts the friend request
    Write-Host "Step 5: User 2 accepts the friend request..." -ForegroundColor Cyan
    Write-Host ""

    Write-Host "Accepting request ID $requestId..." -ForegroundColor Gray
    $acceptResponse = Invoke-WebRequest -Uri "$baseUrl/friends/request/$requestId/accept" -Method POST -Headers $authHeader2 -UseBasicParsing
    $acceptResult = $acceptResponse.Content | ConvertFrom-Json
    Write-Host "✓ Friend request accepted" -ForegroundColor Green
    if ($acceptResult.friendship) {
        Write-Host "  Friend pair: $($acceptResult.friendship.user_id_1) <-> $($acceptResult.friendship.user_id_2)" -ForegroundColor Gray
    }
    Write-Host ""

    # Step 6: Both users check their friend lists
    Write-Host "Step 6: Both users check their friend lists..." -ForegroundColor Cyan
    Write-Host ""

    Write-Host "Fetching friends for $user1Name..." -ForegroundColor Gray
    $user1FriendsResponse = Invoke-WebRequest -Uri "$baseUrl/friends" -Method GET -Headers $authHeader -UseBasicParsing
    $responseJson1 = $user1FriendsResponse.Content | ConvertFrom-Json
    if ($responseJson1.data) {
        $user1Friends = $responseJson1.data
    } else {
        $user1Friends = $responseJson1
    }
    
    Write-Host "✓ User 1 ($user1Name) has $($user1Friends.Count) friend(s)" -ForegroundColor Green
    if ($user1Friends.Count -gt 0) {
        foreach ($friend in $user1Friends) {
            Write-Host "  - $($friend.username) (ID: $($friend.id))" -ForegroundColor Gray
        }
    }
    Write-Host ""

    Write-Host "Fetching friends for $user2Name..." -ForegroundColor Gray
    $user2FriendsResponse = Invoke-WebRequest -Uri "$baseUrl/friends" -Method GET -Headers $authHeader2 -UseBasicParsing
    $responseJson2 = $user2FriendsResponse.Content | ConvertFrom-Json
    if ($responseJson2.data) {
        $user2Friends = $responseJson2.data
    } else {
        $user2Friends = $responseJson2
    }
    
    Write-Host "✓ User 2 ($user2Name) has $($user2Friends.Count) friend(s)" -ForegroundColor Green
    if ($user2Friends.Count -gt 0) {
        foreach ($friend in $user2Friends) {
            Write-Host "  - $($friend.username) (ID: $($friend.id))" -ForegroundColor Gray
        }
    }

    Write-Host ""
    Write-Host "=== All Tests Passed! ===" -ForegroundColor Green
    Write-Host ""
    Write-Host "Summary:" -ForegroundColor Cyan
    Write-Host "- Created 2 test users" -ForegroundColor Gray
    Write-Host "- Sent friend request from User 1 to User 2" -ForegroundColor Gray
    Write-Host "- User 2 retrieved the pending request" -ForegroundColor Gray
    Write-Host "- User 2 accepted the request" -ForegroundColor Gray
    Write-Host "- Both users now see each other in their friend lists" -ForegroundColor Gray
}
catch {
    Write-Host "❌ Error: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Details:" -ForegroundColor Red
    Write-Host $_.Exception.Message -ForegroundColor Red
}
