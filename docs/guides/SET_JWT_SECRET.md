# ✅ SOLUTION: How to Set JWT_SECRET Environment Variable

## The Problem
The backend couldn't find `JWT_SECRET` from the `.env` file, causing login to fail with "Failed to generate token".

## The Solution
Set `JWT_SECRET` as a **Windows Environment Variable**. This is the most reliable method!

---

## How to Set It (Windows)

### Option 1: PowerShell (Permanent) ✅ BEST

Run this command in PowerShell as Administrator:

```powershell
[Environment]::SetEnvironmentVariable("JWT_SECRET", "your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars", "User")
```

This sets it **permanently** for your user account. You only need to do this ONCE!

After running it, **restart your terminal or PowerShell** for it to take effect.

### Option 2: Each Terminal Session

If you want to set it just for the current session, run:

```powershell
$env:JWT_SECRET = "your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars"
```

Then start the backend in the same terminal:

```powershell
cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
go run ./cmd/server/main.go
```

### Option 3: Windows Settings GUI

1. Press **Windows Key + X** → Select "System"
2. Click "Advanced system settings"
3. Click "Environment Variables..."
4. Click "New..." under "User variables"
5. Variable name: `JWT_SECRET`
6. Variable value: `your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars`
7. Click OK → OK → OK
8. **Restart your computer** OR restart PowerShell/Terminal

---

## Verify It's Set

Run this to check:

```powershell
$env:JWT_SECRET
# Should show: your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars
```

Or:

```powershell
echo $env:JWT_SECRET
```

---

## What This Does

Now when the Go backend starts, it will:

1. Read the `JWT_SECRET` environment variable
2. Use it to sign JWT tokens
3. Token generation succeeds
4. Login works! ✅

---

## Test It Now

1. **Set JWT_SECRET** using Option 1 above (permanently)
2. **Restart PowerShell**
3. **Start backend:**
   ```powershell
   cd c:\Users\HongMingWang\Documents\learning_classroom\learningClassRoomBackend-Go
   go run ./cmd/server/main.go
   ```
4. **Run Godot game**
5. **Try login:** Username: `ming`, Password: `pass123`
6. **Should work now!** ✅

---

## Why This Works

The backend startup code already checks for `JWT_SECRET`:

```go
jwtSecret := os.Getenv("JWT_SECRET")
log.Printf("🔍 DEBUG: JWT_SECRET loaded = '%s' (length=%d)", jwtSecret, len(jwtSecret))
```

When you set it as an environment variable, `os.Getenv()` finds it immediately, before the backend starts.

---

## Troubleshooting

### Still Seeing "Failed to generate token"?

1. **Verify JWT_SECRET is set:**
   ```powershell
   $env:JWT_SECRET
   ```
   Should show the full secret string, not blank!

2. **Restart PowerShell/Terminal** after setting the variable

3. **Restart your computer** if still not working (to apply system-wide env vars)

4. **Check backend console output** for:
   ```
   🔍 DEBUG: JWT_SECRET loaded = 'your-super-secret-jwt-key-change-this-in-production-to-at-least-32-chars' (length=72)
   ```
   If you see this, JWT_SECRET is loaded!

---

## Next Steps

1. ✅ Set `JWT_SECRET` environment variable (Option 1)
2. ✅ Restart PowerShell
3. ✅ Start backend with `go run ./cmd/server/main.go`
4. ✅ See "JWT_SECRET loaded" in console output
5. ✅ Run Godot and test login
6. ✅ Celebrate! 🎉

---

## Notes

- **ONE-TIME SETUP:** You only need to set the environment variable once (using Option 1)
- **PERMANENT:** It will persist even after restarts
- **GODOT DOESN'T NEED IT:** Only the Go backend needs JWT_SECRET
- **SECURITY:** In production, use a real secret key (at least 32 characters, random)

---

**After setting this, your login should work perfectly!** ✅
