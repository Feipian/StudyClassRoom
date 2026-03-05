# 🧪 How to Test the Logout Fix

## What Changed

Your **Godot game was NOT waiting for the logout HTTP request to complete** before closing.

**Fixed by**: Adding `logout_user_async()` function that waits for the backend response before the game closes.

---

## Quick Test (5 minutes)

### Setup
1. Open **2 terminals**:
   - **Terminal A**: Monitor backend logs (already running, should show health checks)
   - **Terminal B**: Run your Godot game

2. Keep **Terminal A** visible while testing

---

## Test Scenario

### Step 1: Login
```
[Godot] Click "Login" with username: "ming" / password: "password"
[Terminal A] Watch for:
  ✅ LOGIN SUCCESSFUL: User ming (ID: fc5cf09d...)
  📝 [POST] /api/v1/auth/login - Status: 200
```

### Step 2: Close Game (NEW - THIS IS THE KEY TEST)
```
[Godot] Click the X button to close the game window
[Terminal A] Watch for:
  🚪 [ASYNC] Logging out and waiting for response...
  📝 [POST] /api/v1/auth/logout - Status: 200
  ✅ User fc5cf09d-f26c... logged out - marked 1 session(s) as logged_out
  ✅ [ASYNC] Logout successful!
  ✓ Local session cleared
```

**Before the fix**: You would NOT see the logout message above
**After the fix**: You WILL see the logout message within 1-2 seconds

### Step 3: Verify Session Was Logged Out
```
[Godot] Start game again, try to login with same account "ming"
[Expected Result]:
  ❌ Should be BLOCKED with message:
  "This account is already logged in from another device. Please logout first."
  
[Actually It SHOULD Work Now]:
  ✅ Should LOGIN SUCCESSFULLY because we properly logged out!
```

---

## What to Look For in Terminal A

### ✅ GOOD Signs (after fix)
```
2026/03/05 11:35:00 🚪 [ASYNC] Logging out and waiting for response...
2026/03/05 11:35:00 📝 [POST] /api/v1/auth/logout - Status: 200
2026/03/05 11:35:00 ✅ User [ID] logged out - marked 1 session(s) as logged_out
2026/03/05 11:35:00 ✅ [ASYNC] Logout successful!
2026/03/05 11:35:00 ✓ Local session cleared
```

### ❌ BAD Signs (indicates problem)
```
[Nothing appears when you click X]
[No logout message in Terminal A]
[Game closes without any logout request]
```

---

## Detailed Test: Multi-Device Simulation

### Full Scenario (10 minutes)

```
Device 1 (Your Computer - Primary)
├─ Login with: username="alice", password="pass123"
├─ Verify: "✅ Login successful"
└─ Keep game running

Device 2 (Simulate with PowerShell Test)
├─ Try to login with same account "alice"
├─ Expected: 409 BLOCKED
│  └─ Reason: "Already logged in from Device 1"
└─ Confirm: Backend logs show "⚠️ BLOCKED"

Back to Device 1
├─ Click X to close game
├─ Watch Terminal A for logout message
├─ Expected: "✅ User [ID] logged out"
└─ Wait 2 seconds for clean shutdown

Device 2 (Retry)
├─ Run PowerShell test again
├─ Try to login with same account "alice"
├─ Expected: 200 SUCCESS
│  └─ Reason: Session was properly logged out from Device 1
└─ Confirm: Backend logs show "✅ LOGIN SUCCESSFUL"
```

---

## PowerShell Quick Test (Simulate 2nd Device)

If you want to test multi-device without 2 Godot windows:

```powershell
# Test login attempt (will be blocked if Device 1 is logged in)
$loginBody = @{
    username = "ming"
    password = "password"
} | ConvertTo-Json

$response = Invoke-WebRequest -Uri "http://localhost:8080/api/v1/auth/login" `
  -Method POST `
  -Body $loginBody `
  -ContentType "application/json" `
  -SkipCertificateCheck

if ($response.StatusCode -eq 409) {
    Write-Host "✅ BLOCKED AS EXPECTED (User already logged in)"
} elseif ($response.StatusCode -eq 200) {
    Write-Host "✅ ALLOWED (User logged out properly!)"
}
```

---

## Files Changed

✏️ **Modified**:
- `scripts/systems/CloudAuthSystem.gd`
  - Added: `logout_user_async()` function (lines ~145-216)
  - Kept: Original `logout_user()` function unchanged

- `main_menu.gd`
  - Modified: `_notification()` to await logout (line ~23)
  - Modified: `_logout_on_exit()` to call async version (line ~30)

---

## How to Debug If It Doesn't Work

### Check 1: Is logout being called?
In Godot console, you should see:
```
🔐 Calling logout_user_async() and waiting...
```

If NOT seen:
- ❌ `_logout_on_exit()` is not being triggered
- Check: Is X button wired to `_notification()`?

### Check 2: Is HTTP request sent?
In Terminal A, you should see:
```
📝 [POST] /api/v1/auth/logout - Status: 200
```

If NOT seen:
- ❌ `logout_user_async()` failed to connect
- Check: Is backend running? (`docker ps`)
- Check: Is port 8080 correct?

### Check 3: Did backend mark session as logged_out?
In Terminal A, you should see:
```
✅ User [ID] logged out - marked 1 session(s) as logged_out
```

If NOT seen:
- ❌ Backend logout handler failed
- Check: Backend logs for errors

---

## Success Indicators ✅

After the fix, you should see:

**When closing game**:
```
Godot Console:
  🔐 Calling logout_user_async() and waiting...
  ✅ [ASYNC] Logout successful!
  ✓ Local session cleared

Backend Logs:
  📝 [POST] /api/v1/auth/logout - Status: 200
  ✅ User [ID] logged out - marked 1 session(s) as logged_out
```

**When trying to re-login**:
```
Should be able to login again immediately with same account
(Instead of being blocked for 24 hours)
```

---

## Timeline Expectations

| What | When | Expected Time |
|------|------|---|
| Click X button | T=0 | Instant |
| Logout message appears | T+0-2s | ~500ms |
| Local session cleared | T+0-2s | ~1s |
| Game window closes | T+0-3s | ~2-3s |

**If game closes BEFORE you see logout message**: Something went wrong

---

**Ready to test?** 🎉 Go ahead and close your game while watching Terminal A!
