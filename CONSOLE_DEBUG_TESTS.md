# Quick Console Test - Paste into Godot Debugger Console

## Test 1: Verify user_system path and access

```gdscript
print("=== TEST 1: Getting user_system reference ===")
var ui = get_node_or_null("/root/ChatUI/FriendsUI")
if not ui:
	ui = get_node_or_null("/root/Control/FriendsUI")
if not ui:
	ui = get_node_or_null("ChatUI/FriendsUI") 
	
if ui:
	print("✅ Found FriendsUI")
	print("   Debug method: ui.debug_get_user_system()")
	var sys = ui.debug_get_user_system()
	print("   Result: ", sys)
else:
	print("❌ FriendsUI not found. Try finding it with:")
	print("   get_tree().root.find_child('FriendsUI', true, false)")
```

---

## Test 2: Send friend request directly

```gdscript
print("\n=== TEST 2: Send friend request ===")
var ui = get_tree().root.find_child("FriendsUI", true, false)
if ui:
	print("Current user: ", ui.debug_get_current_user())
	print("Sending request to 'testuser'...")
	ui.debug_send_request("testuser")
else:
	print("❌ FriendsUI not found")
```

---

## Test 3: List all friends

```gdscript
print("\n=== TEST 3: List friends ===")
var ui = get_tree().root.find_child("FriendsUI", true, false)
if ui:
	var friends = ui.debug_list_friends()
	print("Total friends: ", friends.size())
else:
	print("❌ FriendsUI not found")
```

---

## Test 4: List pending requests

```gdscript
print("\n=== TEST 4: List pending requests ===")
var ui = get_tree().root.find_child("FriendsUI", true, false)
if ui:
	var requests = ui.debug_list_requests()
	print("Total pending: ", requests.size())
else:
	print("❌ FriendsUI not found")
```

---

## Test 5: Direct user_system call (WHAT YOU WANTED!)

```gdscript
print("\n=== TEST 5: Direct user_system access ===")
var ui = get_tree().root.find_child("FriendsUI", true, false)
if ui and ui.user_system:
	print("✅ user_system accessible directly!")
	print("   Path: ", ui.user_system.get_path())
	print("   Can call methods like:")
	print("   - ui.user_system.get_friends_with_stats(username)")
	print("   - ui.user_system.send_friend_request(from, to)")
	print("   - ui.user_system.search_users(query)")
else:
	print("❌ Cannot access user_system")
```

**This is the key one!** Now you can do:
```gdscript
var ui = get_tree().root.find_child("FriendsUI", true, false)
ui.user_system.send_friend_request("alice", "bob")  # Direct call!
```

---

## Test 6: Search for a user

```gdscript
print("\n=== TEST 6: Search users ===")
var ui = get_tree().root.find_child("FriendsUI", true, false)
if ui:
	var results = ui.debug_search_users("test")
	print("Search results for 'test': ", results.size())
	for user in results:
		print("  - ", user.username, " (", user.points, " pts)")
else:
	print("❌ FriendsUI not found")
```

---

## Test 7: Accept a friend request

```gdscript
print("\n=== TEST 7: Accept request ===")
var ui = get_tree().root.find_child("FriendsUI", true, false)
if ui:
	print("Requests: ", ui.debug_list_requests())
	if ui.debug_list_requests().size() > 0:
		ui.debug_accept_request(ui.debug_list_requests()[0])
		print("Accepted!")
	else:
		print("No pending requests")
else:
	print("❌ FriendsUI not found")
```

---

## Quick Path Finder

```gdscript
print("\n=== QUICK PATH FINDER ===")
var found = get_tree().root.find_child("FriendsUI", true, false)
if found:
	print("FriendsUI found at: ", found.get_path())
	print("UserSystem found at: ", found.user_system.get_path())
else:
	print("FriendsUI not found in scene tree")
	print("\nSearching for UserSystem...")
	var sys = get_tree().root.find_child("UserSystem", true, false)
	if sys:
		print("UserSystem found at: ", sys.get_path())
	else:
		print("UserSystem not found either")
	print("\nAll root children:")
	for child in get_tree().root.get_children():
		print("  - ", child.name, " (", child.get_class(), ")")
```

---

## How to Use These Tests

1. **Open Godot Debugger** (F5 or Debug > Run)
2. **Open Debugger Console** at the bottom
3. **Copy-paste one of the test blocks above**
4. **Watch the output** to see what happens

The most important one for you is **Test 5** - that gives you direct access to `user_system`!
