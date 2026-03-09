# 🎬 What You'll See Now - Visual Guide

## When You Close the Game

### Godot Console Output

```
🚪 Game closing - logging out user...
🔐 Calling logout_user_async() and waiting...
🚪 [ASYNC] Logging out and waiting for response...
📡 Logout request sent, waiting for response...
📡 Logout response received: Status 200
✅ [ASYNC] Logout successful!
✓ Logout finalized
```

Expected time: **~0.5 seconds**

---

### Backend Logs (Watch in Terminal)

```
2026/03/05 03:36:18 🚪 [ASYNC] Logging out and waiting for response...
2026/03/05 03:36:18 📡 Logout request sent, waiting for response...
2026/03/05 03:36:18 📡 Logout response received: Status 200
2026/03/05 03:36:18 📝 [POST] /api/v1/auth/logout - Status: 200
2026/03/05 03:36:18 ✅ User [ID] logged out - marked 1 session(s) as logged_out
2026/03/05 03:36:18 ✅ [ASYNC] Logout successful!
2026/03/05 03:36:18 ✓ Logout finalized
```

Key lines to look for:
- ✅ `[POST] /api/v1/auth/logout - Status: 200`
- ✅ `logged out - marked 1 session(s) as logged_out`

---

## Before vs After Comparison

### ❌ BEFORE (Old Code)

```
Time    Godot                          Backend
────────────────────────────────────────────────────
T=0.0s  Click X button
        └─ _logout_on_exit()
          └─ logout_user()
            └─ Send HTTP request
            └─ Return immediately ❌
            
T=0.1s  get_tree().quit()
        └─ Game closes ❌ (request still pending!)
        
T=0.2s  ...window closes...
        └─ HTTP connection dropped ❌
        
        [Backend never received logout]
        [Session stays ACTIVE forever] ❌
```

### ✅ AFTER (New Code)

```
Time    Godot                           Backend
─────────────────────────────────────────────────
T=0.0s  Click X button
        └─ _logout_on_exit()
          └─ logout_user_async()
            └─ Send HTTP request
            └─ AWAIT response ✅
            
T=0.1s  [Waiting for response...]      Process logout
                                        └─ Mark session as 'logged_out' ✅
                                        └─ Return 200 OK ✅
            
T=0.2s  Callback fires ✅
        └─ Cleanup local session ✅
        └─ Return from async ✅
            
T=0.3s  get_tree().quit()
        └─ Game closes ✅
        
        [Session properly logged out] ✅
```

---

## Test Scenarios

### Scenario 1: Close Game While Logged In ✅

**What to do:**
1. Start game
2. Login with "ming"
3. Click X button to close
4. Watch backend logs

**Expected Result:**
```
Godot Console:
  ✅ [ASYNC] Logout successful!

Backend Logs:
  ✅ User [ID] logged out - marked 1 session(s) as logged_out
  📝 [POST] /api/v1/auth/logout - Status: 200
```

**Then try to login again (same device, same account):**
- ✅ Should login successfully immediately
- ❌ Should NOT be blocked with 409

---

### Scenario 2: Multi-Device Blocking Still Works ✅

**What to do:**
1. Device 1: Login with "alice"
2. Device 2: Try to login with "alice" while Device 1 is logged in
3. Device 1: Close game (triggers logout)
4. Device 2: Try to login with "alice" again

**Expected Result:**

Step 2 (Device 1 logged in):
```
Backend Logs:
  ⚠️ BLOCKED: User alice already logged in from another device
  📝 [POST] /api/v1/auth/login - Status: 409
```

Step 3 (Close Device 1):
```
Godot Console:
  ✅ [ASYNC] Logout successful!

Backend Logs:
  ✅ User [ID] logged out - marked 1 session(s) as logged_out
```

Step 4 (Device 2 retry):
```
Backend Logs:
  ✅ LOGIN SUCCESSFUL: User alice
  📝 [POST] /api/v1/auth/login - Status: 200
```

---

## What NOT To Expect

### ❌ These Are NOT Good Signs:

```
When closing game, you see:
❌ No logout message in Godot console
❌ No logout request in backend logs
❌ Game closes before logout completes
❌ Backend shows "Session not active (status: logged_out)" 
   AND you were NOT logged in
```

---

## How to Monitor Backend Logs

### Terminal Command (Keep Running)

```powershell
docker logs learning-classroom-backend -f --tail 10
```

This shows:
- ✅ Real-time backend activity
- ✅ Login/logout requests
- ✅ Session status changes
- ✅ Error messages

### What You're Looking For

```
✅ [POST] /api/v1/auth/logout - Status: 200
✅ logged out - marked 1 session(s) as logged_out
```

---

## Timing - How Long Should It Take?

| Action | Expected Duration | Notes |
|--------|-------------------|-------|
| Click X button | Instant | User action |
| Async logout waits | ~500ms | Network + processing |
| HTTP response | ~20ms | Backend latency |
| Local cleanup | ~10ms | File operations |
| Game closes | ~1s total | From click to window close |

---

## Quick Sanity Check

Run this PowerShell test:

```powershell
cd "c:\Users\HongMingWang\Documents\learning_classroom"
powershell -ExecutionPolicy Bypass -File test_logout_endpoint.ps1
```

You should see:
```
✅ [STEP 1] Login...
✅ [STEP 2] Call logout endpoint...
   Status: 200
   Message: Logged out successfully

✅ [STEP 3] Verify token is now invalid...
   Status: 401 Unauthorized
```

If test passes ✅ = Backend is ready, frontend can test

---

## Troubleshooting

### If you don't see logout message:

1. **Check if game is actually closing:**
   - Does window disappear? YES = Game closed
   - Does Godot console show any logout? 
     - YES → Logout happened (good!)
     - NO → Logout didn't trigger

2. **Check backend logs:**
   ```
   docker logs learning-classroom-backend --tail 20
   ```
   - Look for `[POST] /api/v1/auth/logout`
   - If NOT found → Request never reached backend
   - If found → Backend processed it ✅

3. **Common issues:**
   - Backend not running? → Start Docker: `docker-compose up -d`
   - Godot not waiting? → Check updated code in `main_menu.gd` has `await`
   - Old build cached? → Restart Godot and reload scene

---

## Success Indicators ✅

After closing game, you should see:

- ✅ Logout message in Godot console
- ✅ Logout request in backend logs  
- ✅ Session marked as 'logged_out' in logs
- ✅ Game window closes after ~1 second
- ✅ Can login again immediately with same account
- ✅ New login session is fresh (not the old one)

---

**Now go test it! Click X to close your game and watch the logs.** 🎉
