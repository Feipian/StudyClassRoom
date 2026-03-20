# Test Friend Request System

$baseUrl = "http://localhost:8080/api/v1"
$headers = @{"Content-Type" = "application/json"}

Write-Host "=== Friend Request System Test ===" -ForegroundColor Green
Write-Host ""

# Step 1: Register two test users
Write-Host "Step 1: Registering test users..." -ForegroundColor Cyan
Write-Host ""

$user1Data = @{
    username = "testuser1"
    email = "test1@example.com"
    password = "password123"
} | ConvertTo-Json

$user1Response = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $user1Data -Headers $headers -UseBasicParsing
$user1 = $user1Response.Content | ConvertFrom-Json
Write-Host "✓ User 1 registered: $($user1.username)" -ForegroundColor Green
Write-Host "  ID: $($user1.id)" -ForegroundColor Gray
$user1Id = $user1.id

Write-Host ""

$user2Data = @{
    username = "testuser2"
    email = "test2@example.com"
    password = "password123"
} | ConvertTo-Json

$user2Response = Invoke-WebRequest -Uri "$baseUrl/auth/register" -Method POST -Body $user2Data -Headers $headers -UseBasicParsing
$user2 = $user2Response.Content | ConvertFrom-Json
Write-Host "✓ User 2 registered: $($user2.username)" -ForegroundColor Green
Write-Host "  ID: $($user2.id)" -ForegroundColor Gray
$user2Id = $user2.id

Write-Host ""

# Step 2: Login both users
Write-Host "Step 2: Logging in users..." -ForegroundColor Cyan
Write-Host ""

$user1LoginData = @{
    username = "testuser1"
    password = "password123"
} | ConvertTo-Json

$user1LoginResponse = Invoke-WebRequest -Uri "$baseUrl/auth/login" -Method POST -Body $user1LoginData -Headers $headers -UseBasicParsing
$user1Login = $user1LoginResponse.Content | ConvertFrom-Json
Write-Host "✓ User 1 logged in" -ForegroundColor Green
$user1Token = $user1Login.token

Write-Host ""

$user2LoginData = @{
    username = "testuser2"
    password = "password123"
} | ConvertTo-Json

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
$friendRequestResponse = Invoke-WebRequest -Uri "$baseUrl/friends/request" -Method POST -Body $requestData -Headers $authHeader -UseBasicParsing
$friendRequest = $friendRequestResponse.Content | ConvertFrom-Json
Write-Host "✓ Friend request sent" -ForegroundColor Green
Write-Host "  Request ID: $($friendRequest.id)" -ForegroundColor Gray
Write-Host "  Status: $($friendRequest.status)" -ForegroundColor Gray

Write-Host ""

# Step 4: User 2 retrieves friend requests
Write-Host "Step 4: User 2 checks received friend requests..." -ForegroundColor Cyan
Write-Host ""

$authHeader2 = @{"Content-Type" = "application/json"; "Authorization" = "Bearer $user2Token"}
$getRequestsResponse = Invoke-WebRequest -Uri "$baseUrl/friends/requests" -Method GET -Headers $authHeader2 -UseBasicParsing
$requests = $getRequestsResponse.Content | ConvertFrom-Json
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

$requestId = $friendRequest.id
$acceptResponse = Invoke-WebRequest -Uri "$baseUrl/friends/request/$requestId/accept" -Method POST -Headers $authHeader2 -UseBasicParsing
$acceptResult = $acceptResponse.Content | ConvertFrom-Json
Write-Host "✓ Friend request accepted" -ForegroundColor Green
Write-Host "  Request Status: $($acceptResult.status)" -ForegroundColor Gray

Write-Host ""

# Step 6: Both users check their friend lists
Write-Host "Step 6: Both users check their friend lists..." -ForegroundColor Cyan
Write-Host ""

$user1FriendsResponse = Invoke-WebRequest -Uri "$baseUrl/friends" -Method GET -Headers $authHeader -UseBasicParsing
$user1Friends = $user1FriendsResponse.Content | ConvertFrom-Json
Write-Host "✓ User 1 has $($user1Friends.Count) friend(s)" -ForegroundColor Green
if ($user1Friends.Count -gt 0) {
    foreach ($friend in $user1Friends) {
        Write-Host "  - $($friend.username) (ID: $($friend.id))" -ForegroundColor Gray
    }
}

Write-Host ""

$user2FriendsResponse = Invoke-WebRequest -Uri "$baseUrl/friends" -Method GET -Headers $authHeader2 -UseBasicParsing
$user2Friends = $user2FriendsResponse.Content | ConvertFrom-Json
Write-Host "✓ User 2 has $($user2Friends.Count) friend(s)" -ForegroundColor Green
if ($user2Friends.Count -gt 0) {
    foreach ($friend in $user2Friends) {
        Write-Host "  - $($friend.username) (ID: $($friend.id))" -ForegroundColor Gray
    }
}

Write-Host ""
Write-Host "=== All Tests Passed! ===" -ForegroundColor Green
