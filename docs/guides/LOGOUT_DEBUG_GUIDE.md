# 🔍 Logout Response Not Received - Debugging Guide

## Problem
- Godot sends logout request to backend ✅
- Backend receives and processes logout ✅
- Godot's callback is NOT being triggered ❌

## Root Cause Analysis

The issue is likely that:
1. HTTPRequest node is being garbage collected before callback fires
2. OR the callback is firing but `_on_logout_complete` is not being called
3. OR the wait time (30 frames) is too short

## What I Fixed

### 1. **Increased Wait Time**
**Before:** 30 frames (~0.5 seconds)
**After:** 100 frames (~1.6 seconds at 60fps)

### 2. **Added Detailed Logging**
- HTTPRequest creation logged
- Wait time progress tracked
- Callback invocation logged with timing

### 3. **Fixed main_menu.gd**
- Changed from `var result = await` to just `await`
- `logout_user_async()` returns void, not a boolean

---

## How to Debug Now

### Step 1: Close Game & Watch Console
Close your Godot game and look for these messages:

**Expected Godot Console Output:**
```
🚪 Game closing - logging out user...
🔐 Calling logout_user_async() and waiting...
🚪 [ASYNC] Logging out and waiting for response...
   Token: eyJhbGciOiJIUzI1...
🔗 [HTTPRequest Created] URL: http://localhost:8080/api/v1/auth/logout Callback: _on_logout_complete
📡 Request sent to: http://localhost:8080/api/v1/auth/logout
📡 Logout request sent, waiting for response...
   [Waiting for response... ~400ms elapsed]
   [Waiting for response... ~800ms elapsed]
📞 Logout callback triggered! Result: 0 Response Code: 200
✅ Logout successful!
✓ Local session cleared
✓ Logout finalized (waited for response or timeout)
✅ Logout finalized before exit
```

### Step 2: Watch Backend Logs Simultaneously
In another terminal:
```powershell
docker logs learning-classroom-backend -f
```

**Expected Backend Output:**
```
📝 [POST] /api/v1/auth/logout - Status: 200
✅ User [ID] logged out - marked 1 session(s) as logged_out
```

---

## Debugging Checklist

### ✅ Check 1: Is HTTPRequest being created?
Look for:
```
🔗 [HTTPRequest Created] URL: http://localhost:8080/api/v1/auth/logout
```

**If NOT seen:**
- CloudAuthSystem might not be in the scene
- logout_user_async() is not being called
- Check: Is _logout_on_exit() being triggered?

**If seen:** Continue to Check 2

---

### ✅ Check 2: Is request reaching backend?
Look for in backend logs:
```
📝 [POST] /api/v1/auth/logout - Status: 200
```

**If NOT seen:**
- Network issue (check firewall, port 8080)
- Backend not running (check: `docker ps`)
- Wrong URL in Godot

**If seen:** Continue to Check 3

---

### ✅ Check 3: Is callback being triggered?
Look for:
```
📞 Logout callback triggered! Result: 0 Response Code: 200
```

**If NOT seen:**
- Callback signal not connected properly
- HTTPRequest node being garbage collected too early
- Timeout before response arrives (increase wait time more)

**If seen:** ✅ System working! Continue to Check 4

---

### ✅ Check 4: Is response code 200?
```
Response Code: 200  ← This is good!
```

**If NOT 200:**
- Backend returned error
- JWT validation failed
- User not found

---

## If Callback Never Fires

**Likely Cause:** HTTPRequest node is being destroyed before response arrives.

**Solution:** HTTPRequest node should stay alive longer. The node is added as a child of CloudAuthSystem, so it should persist during the wait. If it's being freed:

1. Check if CloudAuthSystem is still in the scene tree
2. Check if HTTPRequest has time to complete
3. Try increasing wait time even more

**Test with increased timeout:**
Edit `CloudAuthSystem.gd` line 171:
```gdscript
# Change from:
for i in range(100):  # 1.6 seconds

# To:
for i in range(200):  # 3.3 seconds
```

---

## Key Messages to Watch For

| Message | Meaning | Status |
|---------|---------|--------|
| `🔗 [HTTPRequest Created]` | Node created | Good |
| `📡 Request sent to: ` | HTTP request queued | Good |
| `[Waiting for response...]` | Waiting for callback | Good |
| `📞 Logout callback triggered!` | Response received! | ✅ CRITICAL |
| `✅ Logout successful!` | Status 200 received | ✅ PERFECT |
| `✓ Local session cleared` | Token deleted locally | ✅ GOOD |
| `✓ Logout finalized` | Wait complete | Good |

---

## Manual Test Without Closing Game

If you want to test logout without closing the game:

**Add a logout button to your game:**
```gdscript
# In your scene (e.g., pause menu)
func _on_logout_button_pressed():
    var cloud_auth = get_node_or_null("/root/CloudAuthSystem")
    if cloud_auth:
        cloud_auth.logout_user()  # Use normal logout, not async
        print("Logout request sent!")
```

Then check:
1. Backend logs for logout confirmation
2. Godot console for callback message
3. Try to call API - should get 401

---

## Network Debugging

If callback never fires, it might be a network issue:

```powershell
# Test if backend is reachable:
curl -X POST http://localhost:8080/api/v1/auth/logout -H "Authorization: Bearer YOUR_TOKEN_HERE" -H "Content-Type: application/json"

# Should return: 200 OK (if token is valid)
```

---

## Possible Fixes in Order

### Fix 1: Increase Wait Time
In `CloudAuthSystem.gd` line 171, change:
```gdscript
# From:
for i in range(100):  # 1.6 seconds

# To:
for i in range(300):  # 5 seconds
```

### Fix 2: Force HTTPRequest to Stay Alive
Store HTTPRequest as member variable instead of local:
```gdscript
var _logout_http: HTTPRequest = null

func _make_request(...):
    if _logout_http:
        _logout_http.queue_free()
    _logout_http = HTTPRequest.new()
    add_child(_logout_http)
    # ... rest of code
```

### Fix 3: Simpler Approach - Just Wait Without Callback
Instead of waiting for callback, just wait a fixed time:
```gdscript
func logout_user_async() -> void:
    print("🚪 Sending logout request...")
    var url = BACKEND_URL + "/auth/logout"
    _make_request(url, HTTPClient.METHOD_POST, {}, "_on_logout_complete", true)
    
    # Just wait 1 second and clean up
    # The backend will process it regardless of callback
    await get_tree().create_timer(1.0).timeout
    _cleanup_local_session()
    print("✓ Logout completed")
```

---

## Now Test With These Changes

1. Compile your Godot project (reload scripts)
2. Start the game
3. Login
4. **Close the game by clicking X**
5. Watch the Godot console for the detailed log messages
6. Also watch backend logs in parallel
7. Report which message is the LAST one you see

---

## What to Report

If it's still not working, check:

1. **Last message in Godot console:** What is it?
2. **Do you see callback triggered?** Yes/No
3. **Backend logs:** Do they show the logout request?
4. **Error messages:** Any red errors in console?

With this information, we can pinpoint exactly where it's failing!

---

**Try closing the game now and report which messages you see!** 🎯
