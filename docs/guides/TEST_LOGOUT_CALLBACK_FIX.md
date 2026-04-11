# Quick Test: Verify Godot Logout Callback Now Works

After applying the HTTPRequest garbage collection fix, test the logout flow:

## Quick Test Steps

### 1. Start Godot Game
```
- Run the Godot game
- Login with account "ming" or any test account
- Wait for login to complete
```

### 2. Close the Game
```
- Click the X button to close
- Watch the Godot console output
```

### 3. Expected Console Output (WITH FIX)
```
🚪 Game closing - logging out user...
🔐 Calling logout_user_async() and waiting...
🚪 [ASYNC] Logging out and waiting for response...
   🔑 Token: eyJhbGciOiJIUzI1NiIs...
   👤 User ID: fc5cf09d-f26c-45c0-adc0-3c407fb648ba
   📝 Username: ming
📤 Sending logout with user data:
   User ID: fc5cf09d-f26c-45c0-adc0-3c407fb648ba
   Username: ming
   Auth Header: Bearer eyJhbGciOiJIUzI1NiIs...
🔗 [HTTPRequest Created] URL: http://localhost:8080/api/v1/auth/logout Callback: _on_logout_complete
   📊 Active requests: 1
📡 Request sent to: http://localhost:8080/api/v1/auth/logout
   📤 Sending body: {"user_id":"fc5cf09d-f26c-45c0-adc0-3c407fb648ba","username":"ming"}
📡 Logout request sent to backend, waiting for response...

   ✅ Callback handler triggered for: _on_logout_complete  ← NEW! THIS SHOULD APPEAR!
   📞 Logout callback triggered!
      📊 HTTP Result: 0
      🔢 Response Code: 200
      📄 Response Body: {"message":"Logged out successfully"}
   ✅ Logout successful! Logged out successfully
   🧹 Cleaned up request, remaining: 0
✓ Logout finalized
✓ Local session cleared
```

### 4. What's Different?
**BEFORE (Broken):**
```
📡 Logout request sent to backend, waiting for response...
⏳ Still waiting... 1.0 seconds elapsed
⏳ Still waiting... 2.0 seconds elapsed
✓ Logout finalized  ← No callback!
```

**AFTER (Fixed):**
```
📡 Logout request sent to backend, waiting for response...
   ✅ Callback handler triggered for: _on_logout_complete  ← NEW!
   📞 Logout callback triggered!
      🔢 Response Code: 200
   ✅ Logout successful!  ← NEW!
   🧹 Cleaned up request, remaining: 0  ← NEW!
✓ Logout finalized
```

### 5. Multi-Device Test (Verify Full Flow)

After confirming callback fires:

**Terminal 1:** Check backend logs
```powershell
docker logs learning-classroom-backend -f
```

**Terminal 2:** Run Godot games

1. **Device A:**
   - Login as "alice"
   - Note the login message in backend logs
   
2. **Device B:**
   - Try to login as "alice"
   - Should be BLOCKED (409 Conflict)
   - Backend logs: `⚠️ BLOCKED: User alice already logged in`
   
3. **Device A:**
   - Close the game (click X)
   - Watch console - should see callback firing
   - Backend logs: `[POST] /api/v1/auth/logout - Status: 200`
   
4. **Device B:**
   - Close and reopen the game
   - Try to login as "alice" again
   - Should now SUCCEED (200 OK)
   - Backend logs: `✅ LOGIN SUCCESSFUL: User alice`

### 6. Verification Checklist

✅ Godot console shows "Callback handler triggered"
✅ Response code is 200
✅ "Logout successful" message appears
✅ Backend logs show `[POST] /api/v1/auth/logout - Status: 200`
✅ Device 2 can login after Device 1 closes

If all 5 checkpoints pass, the fix is working! 🎉

---

## Troubleshooting

**If callback still doesn't fire:**
1. Check CloudAuthSystem.gd was properly saved with new code
2. Verify `active_requests: Array = []` is in class variables
3. Reload Godot to clear any cached scripts
4. Check that the lambda function in `request_completed.connect()` is correct

**If you see errors about "active_requests":**
1. Make sure the variable is declared at class level (not inside _ready())
2. Check indentation matches the class variables section
3. Verify the file was saved
