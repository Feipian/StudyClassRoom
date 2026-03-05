# Debugging Guide: Verify Logout is Working

## Summary
✅ **Logout endpoint is working correctly**
✅ **Sessions are being marked as 'logged_out'**
✅ **Tokens are being invalidated after logout**

The backend logs show:
```
✅ User [ID] logged out - marked 1 session(s) as logged_out
❌ Session not active (status: logged_out): [ID]
```

This means logout IS WORKING in the backend!

## How to Debug Your Godot Client

### Method 1: Check Godot Logs for Logout Response

Add logging to your `CloudAuthSystem.gd` to see if logout gets a response:

```gdscript
# In your logout_user() function, add:

func logout_user():
    print("🔐 Calling logout_user()...")
    
    if not token:
        print("⚠️ No token to logout")
        return
    
    var headers = ["Authorization: Bearer " + token, "Content-Type: application/json"]
    
    var http_request = HTTPRequest.new()
    add_child(http_request)
    
    http_request.request_completed.connect(func(result, response_code, headers, body):
        print("📡 Logout response received!")
        print("   Status Code: ", response_code)  # SHOULD BE 200
        print("   Response: ", body.get_string_from_utf8())  # SHOULD BE {"message": "Logged out successfully"}
        
        if response_code == 200:
            print("✅ Logout successful!")
            _cleanup_local_session()
        else:
            print("❌ Logout failed with status: ", response_code)
    )
    
    var error = http_request.request(
        backend_url + "/auth/logout",
        headers,
        HTTPClient.METHOD_POST,
        ""
    )
    
    if error != OK:
        print("❌ Failed to send logout request: ", error)
```

### Method 2: Monitor Backend Logs While Testing

Open a terminal and watch backend logs in real-time:

```powershell
# Terminal 1: Watch backend logs
docker logs learning-classroom-backend -f

# Terminal 2: Run your Godot game
# When you close the game, you should see in Terminal 1:
# "✅ User [ID] logged out - marked 1 session(s) as logged_out"
```

### Method 3: Test Logout Directly via PowerShell

```powershell
# This is what the backend is expecting:
powershell -ExecutionPolicy Bypass -File test_logout_endpoint.ps1

# If this works, then the endpoint is fine
# If Godot logout doesn't work, the issue is in Godot code
```

## Debugging Checklist

### ✅ Backend Side (VERIFIED)
- [x] Logout endpoint exists at `/api/v1/auth/logout`
- [x] Middleware validates JWT token
- [x] Handler marks session status as 'logged_out'
- [x] Returns 200 OK with "Logged out successfully" message
- [x] Token becomes invalid after logout (401 on next API call)

### ⚠️ Godot Client Side (NEEDS VERIFICATION)
- [ ] Check if `logout_user()` function is being called
- [ ] Check if HTTP request is being sent to `/auth/logout`
- [ ] Check if Authorization header is being included
- [ ] Check if response is being received (200 status code)
- [ ] Check if local token is being cleared after response

## Step-by-Step Debugging

### Step 1: Add Debug Prints in Godot

```gdscript
# In CloudAuthSystem.gd logout_user():

func logout_user():
    print("[DEBUG] logout_user() called")
    print("[DEBUG] Token exists: ", token != null and token != "")
    print("[DEBUG] Backend URL: ", backend_url)
    print("[DEBUG] Logout endpoint: ", backend_url + "/auth/logout")
    
    # Send request...
    # Log the response...
```

### Step 2: Check Request Headers

```gdscript
# Before sending request, log the headers:

var headers = ["Authorization: Bearer " + token, "Content-Type: application/json"]
print("[DEBUG] Request headers: ", headers)
print("[DEBUG] Token to send: ", token.substr(0, 30) + "...")
```

### Step 3: Check Response Handling

```gdscript
# In the request_completed callback:

http_request.request_completed.connect(func(result, response_code, headers, body):
    print("[DEBUG] Response received!")
    print("[DEBUG] Result: ", result)  # Should be 0 (OK)
    print("[DEBUG] Status Code: ", response_code)  # Should be 200
    print("[DEBUG] Body: ", body.get_string_from_utf8())
    print("[DEBUG] Headers: ", headers)
)
```

### Step 4: Verify Logs Show Logout

```bash
# Run this while your game is closing:
docker logs learning-classroom-backend --tail 5 | grep -i logout

# Should show:
# "✅ User [ID] logged out - marked 1 session(s) as logged_out"
```

## What the Logs Tell You

| Log Message | Meaning | Action |
|-------------|---------|--------|
| `✅ User [ID] logged out` | Logout successful | ✓ Backend working |
| `❌ Could not extract user_id` | Token not in context | Check JWT middleware |
| `❌ Failed to logout user` | Database error | Check database connection |
| `❌ Session not active (status: logged_out)` | Token no longer valid | ✓ Expected (logout worked!) |

## Example: What Success Looks Like

When you close the game and it logs out correctly, backend logs should show:

```
2026/03/05 03:26:02 ✅ User 20c94940-a954-4f43-bea9-49a8d8b26417 logged out - marked 1 session(s) as logged_out
2026/03/05 03:26:02 📝 [POST] /api/v1/auth/logout - Status: 200 - Duration: 12.242328ms
```

Then, if you try to use the token:

```
2026/03/05 03:26:02 ❌ Session not active (status: logged_out): 20c94940-a954-4f43-bea9-49a8d8b26417
2026/03/05 03:26:02 📝 [GET] /api/v1/users - Status: 401 - Duration: 3.001662ms
```

This is CORRECT! ✓

## Summary

**The backend is 100% working.** If Godot isn't showing successful logout, check:

1. ✅ Is `logout_user()` being called?
2. ✅ Is the HTTP request being sent?
3. ✅ Is a 200 response being received?
4. ✅ Are you checking the backend logs?

Run the test script and watch the backend logs at the same time!

```bash
# Terminal 1:
docker logs learning-classroom-backend -f

# Terminal 2:
powershell -ExecutionPolicy Bypass -File test_logout_endpoint.ps1
```

You should see logout confirmation in both terminals!
