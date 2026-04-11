# 🔧 GODOT HTTPRequest CALLBACK FIX - ROOT CAUSE & SOLUTION

## 🎯 The Problem

**Symptom:**
```
📡 Logout request sent to backend, waiting for response...
(No callback received)
```

Backend confirms receiving the request and responding with 200 OK, but **Godot's HTTPRequest callback is never triggered**.

---

## 🔍 Root Cause Analysis

### The Bug
In the original `_make_request()` function:

```gdscript
func _make_request(...) -> void:
    var http = HTTPRequest.new()
    add_child(http)
    http.request_completed.connect(Callable(self, callback))
    # ... send request ...
    # Function returns, http variable goes out of scope
```

**What happens:**
1. HTTPRequest node created as **local variable**
2. Callback signal connected ✅
3. Request sent to backend ✅
4. Function returns → local variable `http` goes out of scope
5. Godot's garbage collector **deletes the HTTPRequest node**
6. Backend response arrives → node is already deleted
7. Signal has nowhere to fire → **callback never triggered** ❌

This is a classic **garbage collection timing issue** in Godot!

---

## ✅ The Solution

### Fix #1: Keep HTTPRequest Nodes Alive
Add a class variable to hold references:

```gdscript
# In _ready():
var active_requests: Array = []  # Keep HTTPRequest nodes alive!
```

### Fix #2: Store Node in active_requests
```gdscript
func _make_request(...) -> void:
    var http = HTTPRequest.new()
    add_child(http)
    
    # ⭐ CRITICAL: Keep reference to prevent garbage collection!
    active_requests.append(http)
    
    http.request_completed.connect(func(...):
        # Callback code...
        active_requests.erase(http)  # Remove when done
        http.queue_free()
    )
```

### Why This Works
- `active_requests` array keeps a strong reference to the HTTPRequest node
- Garbage collector cannot delete node while it's in the array
- Callback can fire safely when response arrives
- We manually remove the reference after the callback completes
- Node is properly cleaned up with `queue_free()`

---

## 📝 Changes Made

### File: `scripts/systems/CloudAuthSystem.gd`

#### Change 1: Add active_requests array
```gdscript
# ============ PRIVATE VARIABLES ============
var is_ready: bool = false
var active_requests: Array = []  # ← NEW: Keep HTTPRequest nodes alive!
```

#### Change 2: Update _make_request() function

**Before:**
```gdscript
func _make_request(...) -> void:
    var http = HTTPRequest.new()
    add_child(http)
    http.request_completed.connect(Callable(self, callback))
    # ...
    # Function ends, http gets garbage collected ❌
```

**After:**
```gdscript
func _make_request(...) -> void:
    var http = HTTPRequest.new()
    add_child(http)
    
    # Keep reference to prevent GC
    active_requests.append(http)
    
    # Wrap callback to handle cleanup
    http.request_completed.connect(func(...):
        call(callback, ...)  # Call actual callback
        active_requests.erase(http)  # Remove reference
        http.queue_free()  # Clean up node
    )
    # ...
```

---

## 🧪 Expected Behavior After Fix

When closing the game, you should now see:

```
🚪 [ASYNC] Logging out and waiting for response...
📡 Logout request sent to backend, waiting for response...
   ✅ Callback handler triggered for: _on_logout_complete  ← NEW!
   📞 Logout callback triggered!
      🔢 Response Code: 200
   ✅ Logout successful!  ← NEW!
   🧹 Cleaned up request, remaining: 0  ← NEW!
✓ Logout finalized
```

---

## 🎯 Key Points

1. **HTTPRequest nodes must be kept alive** until the callback fires
2. Signal connections don't prevent garbage collection of local variables
3. Use a class-level array/variable to hold strong references
4. Clean up references after callbacks complete to avoid memory leaks
5. This pattern works for all async HTTPRequest calls

---

## Testing Checklist

- [ ] Close Godot game
- [ ] See logout request sent message
- [ ] See callback triggered message (NEW!)
- [ ] See logout successful message (NEW!)
- [ ] See cleanup message (NEW!)
- [ ] Check backend logs show `[POST] /api/v1/auth/logout - Status: 200`
- [ ] Try to login with same account on another device → should succeed

---

## Common HTTPRequest Issues & Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| Callback never fires | Node garbage collected | Keep strong reference in class variable |
| Callback fires multiple times | Signal connected multiple times | Check connection count |
| Memory leaks | Nodes not cleaned up | Call `queue_free()` after use |
| Timeout on first request | Node not added to scene tree | Use `add_child()` before `request()` |

---

## Similar Issues to Watch For

If you see similar callback issues with other HTTPRequest calls:
1. Verify the node isn't being garbage collected
2. Keep references in a class-level array
3. Clean up after callbacks complete
4. This applies to any async Godot nodes (Timer, Tween, etc.)
