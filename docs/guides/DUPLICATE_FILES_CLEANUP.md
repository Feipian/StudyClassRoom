# FriendsPanel Duplicate Files - Cleanup Guide

## Problem Found
You have **duplicate FriendsPanel implementations** in your project:

### Active (Currently Used) ✅
- `FriendsPanel.tscn` → Uses `res://FriendsPanel.gd`
- Location: `c:\Users\HongMingWang\Documents\learning_classroom\FriendsPanel.tscn`
- Script: **NEW** - Uses CloudAuthSystem with backend API
- Status: ✅ **CORRECT** - Properly configured for `/api/v1/` endpoints

### Duplicate/Old (NOT Used) ❌
- `scenes/friends/FriendsPanel.tscn` → Uses `res://scenes/friends/FriendsPanel.gd`
- Location: `c:\Users\HongMingWang\Documents\learning_classroom\scenes\friends\FriendsPanel.tscn`
- Script: **OLD** - Uses UserSystem with local file-based friends
- Status: ❌ **OUTDATED** - Should be deleted

## Files to Delete

### To Remove (Duplicate/Old)
```
scenes/friends/FriendsPanel.tscn        ❌ Delete
scenes/friends/FriendsPanel.gd          ❌ Delete
scenes/friends/FriendItem.tscn          ❌ Delete
scenes/friends/FriendItem.gd            ❌ Delete
```

### To Keep (Active/Current)
```
FriendsPanel.tscn                       ✅ Keep (uses correct script)
FriendsPanel.gd                         ✅ Keep (backend API version)
FriendItem.tscn                         ✅ Keep
FriendItem.gd                           ✅ Keep
```

## Why This Matters

The old `scenes/friends/FriendsPanel.gd` does this wrong:
```gdscript
var user_system: Node = null

func _ready() -> void:
	user_system = get_node_or_null("/root/UserSystem")  # ❌ Local file-based
	current_user = user_system.get_current_user()
	
func refresh_ui() -> void:
	user_system.load_all_users()  # ❌ Loads from local files
```

The new `FriendsPanel.gd` does it right:
```gdscript
var cloud_auth: Node = null

func _ready() -> void:
	cloud_auth = get_node_or_null("/root/CloudAuthSystem")  # ✅ Backend API
	current_user_id = cloud_auth.get_user_id()
	
func refresh_ui() -> void:
	_fetch_friends()      # ✅ Fetches from backend
	_fetch_all_users()    # ✅ Fetches from backend
	_fetch_friend_requests()  # ✅ Fetches from backend
```

## Cleanup Steps

### Option 1: Manual Deletion (Recommended)
```powershell
# Delete old scenes folder completely
Remove-Item "scenes/friends/FriendsPanel.tscn" -Force
Remove-Item "scenes/friends/FriendsPanel.gd" -Force
Remove-Item "scenes/friends/FriendItem.tscn" -Force
Remove-Item "scenes/friends/FriendItem.gd" -Force

# Verify deletion
Get-ChildItem "scenes/friends/" | Where-Object {$_.Name -like "Friends*"}
```

### Option 2: Via Git
```powershell
git rm scenes/friends/FriendsPanel.tscn
git rm scenes/friends/FriendsPanel.gd
git rm scenes/friends/FriendItem.tscn
git rm scenes/friends/FriendItem.gd
git commit -m "Remove duplicate old FriendsPanel files"
```

## Duplicate Files Also Found

Similarly, you have other duplicate files in `scenes/` folder:

### Login
- `LoginScreen.tscn` (root) ✅ **KEEP** - Uses CloudAuthSystem
- `scenes/login/LoginScreen.tscn` ❌ **REMOVE** - Old version

### Study Scene
- `StudyScene.tscn` (root/StudyScene/) ✅ **KEEP**
- `scenes/study/StudyScene.tscn` ❌ **REMOVE**

### Main Menu
- `main_menu.tscn` (root) ✅ **KEEP**
- `scenes/menu/main_menu.tscn` ❌ **REMOVE**

### Lobby
- `Lobby.tscn` (root) ✅ **KEEP** - References correct FriendsPanel.tscn
- `scenes/lobby/Lobby.tscn` ❌ **REMOVE**

## Verification

### Current Code Is Using Correct Files
In `Lobby.tscn` (root):
```
[ext_resource type="PackedScene" uid="uid://d0ifjp7q6ir61" path="res://FriendsPanel.tscn" id="2_friends"]
```
✅ Points to `res://FriendsPanel.tscn` (correct one)

## What Needs to Happen

### 1. Immediate
- [ ] Delete old scene files in `scenes/friends/`
- [ ] Delete old scene files in `scenes/login/`
- [ ] Delete old scene files in `scenes/study/`
- [ ] Delete old scene files in `scenes/menu/`
- [ ] Delete old scene files in `scenes/lobby/`

### 2. Verify
- [ ] Game still starts correctly
- [ ] Login still works
- [ ] FriendsPanel loads and fetches users from backend
- [ ] No "not found" errors in console

### 3. Optional
- [ ] Rename `scenes/friends/` → `scenes/old_friends/` (as backup)
- [ ] Or completely delete the `scenes/` folder if not needed

## Data Format Differences

### Old System (scenes/friends/FriendsPanel.gd)
```gdscript
# Loaded from UserSystem (local file)
friends_list = user_system.friends
all_users = user_system.users
```

### New System (FriendsPanel.gd)
```gdscript
# Fetched from backend API (/api/v1/)
friends_list = backend_response.get("data", [])
all_users = backend_response.get("data", [])
```

Both use the same structure, so no UI changes needed!

## Summary

✅ **Current Setup Is Correct**
- Lobby.tscn loads FriendsPanel.tscn (root) ✅
- FriendsPanel.tscn uses FriendsPanel.gd (backend API) ✅
- All URLs point to `/api/v1/` ✅

❌ **Remove These Old Files**
- scenes/friends/FriendsPanel.* (old)
- scenes/login/LoginScreen.* (old)
- scenes/study/StudyScene.* (old)
- scenes/menu/main_menu.* (old)
- scenes/lobby/Lobby.* (old)

After cleanup, you'll have a much cleaner project structure!

---

**Status: No changes needed to active code. Just clean up old files.**
