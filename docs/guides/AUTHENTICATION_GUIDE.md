# Authentication System Guide

## Overview
The authentication system provides secure login/registration for users to access the Study ClassRoom. Each user has a unique username and password.

## Features

### 1. User Registration
- Create new account with username and password
- Username: minimum 3 characters
- Password: minimum 4 characters
- Passwords are hashed using SHA256 before storage

### 2. User Login
- Enter username and password
- Authentication verified against stored hash
- Secure password verification

### 3. Session Management
- Track currently logged-in user
- Session persists across scenes
- Logout when desired

### 4. Security
- Passwords never stored in plain text
- SHA256 hashing with salt
- Case-insensitive usernames for consistency

## Scene Setup

### Login Flow:
```
LoginScreen.tscn
    ↓ (after successful login)
Lobby.tscn
    ↓
StudyScene.tscn
```

## UI Components

### LoginScreen.tscn
- **Title**: "📚 Study ClassRoom"
- **Username Input**: Username field
- **Password Input**: Hidden password field
- **Login Button**: 🔓 Login to existing account
- **Register Button**: ✨ Create new account
- **Error Label**: Shows error messages

## How It Works

### Registration Flow:
```
1. User enters username and password
2. Click "✨ Create Account"
3. System validates input
4. Password hashed with salt
5. User account created
6. Automatically logged in
7. Navigate to Lobby
```

### Login Flow:
```
1. User enters username and password
2. Click "🔓 Login"
3. System finds user by username
4. Password verified against hash
5. User authenticated
6. Navigate to Lobby
```

## API Reference

### UserSystem Authentication Methods

#### register_user_with_password(username, password) → bool
Create new account with username and password
```gdscript
if UserSystem.register_user_with_password("alice", "password123"):
    print("Registration successful!")
else:
    print("Registration failed - username may exist")
```

#### login_user(username, password) → bool
Authenticate and login a user
```gdscript
if UserSystem.login_user("alice", "password123"):
    print("Login successful!")
else:
    print("Invalid credentials!")
```

#### get_current_user() → String
Get the username of logged-in user
```gdscript
var username = UserSystem.get_current_user()
print("Logged in as: ", username)
```

#### set_current_user(username) → void
Set the logged-in user (called after login)
```gdscript
UserSystem.set_current_user("alice")
```

#### logout_user() → void
Logout the current user
```gdscript
UserSystem.logout_user()
```

## Password Security

### Hashing Algorithm
- Uses SHA256 hash function
- Includes salt: "studyclassroom_salt_2026"
- Passwords stored as: SHA256(password + salt)

### Example:
```
Password: "mypassword"
Salt: "studyclassroom_salt_2026"
Hashed: SHA256("mypasswordstudyclassroom_salt_2026")
       = "a1b2c3d4e5f6..."
```

### Storage
In `user://users.cfg`:
```ini
[passwords]
user_alice_hash=a1b2c3d4e5f6...
user_bob_hash=f9e8d7c6b5a4...
```

## Validation Rules

### Username
- ✓ Minimum 3 characters
- ✓ Case-insensitive (stored as lowercase)
- ✓ Can contain letters, numbers, underscores
- ✗ Empty usernames not allowed
- ✗ Duplicate usernames not allowed

### Password
- ✓ Minimum 4 characters
- ✓ Any characters allowed
- ✓ Case-sensitive
- ✗ Empty passwords not allowed

## Error Handling

### Registration Errors
| Error | Cause |
|-------|-------|
| "Username already exists!" | Username taken |
| "Username must be at least 3 characters" | Username too short |
| "Password must be at least 4 characters" | Password too short |
| "Please enter a username" | Username field empty |
| "Please enter a password" | Password field empty |

### Login Errors
| Error | Cause |
|-------|-------|
| "Invalid username or password!" | Wrong credentials |
| "User 'X' not found!" | Username doesn't exist |

## Integration with StudyLogic

After login, the username is automatically:
1. Passed to study sessions
2. Used for point tracking
3. Saved to UserSystem
4. Persisted across restarts

## Setup Instructions

1. **Add LoginScreen as Startup Scene**
   - Project → Project Settings → General → Run
   - Set Main Scene: `res://LoginScreen.tscn`

2. **Ensure UserSystem is AutoLoad**
   - Project → Project Settings → Autoload
   - Add `UserSystem.gd` as `UserSystem`

3. **Update Lobby.tscn**
   - Make sure it loads after LoginScreen
   - Can retrieve username via: `UserSystem.get_current_user()`

## User Data Storage

User accounts include:
- Username
- Password hash
- Points earned
- Sessions completed
- Perfect focus sessions
- Join date
- Last played date

## Best Practices

1. **Always verify login** before allowing scene changes
2. **Store current user** in UserSystem for later access
3. **Clear password fields** after login attempt
4. **Show meaningful errors** to users
5. **Use HTTPS** if implementing online features

## Example Flow

```gdscript
# In LoginScreen.gd
func _on_login_pressed():
    var username = username_input.text
    var password = password_input.text
    
    if UserSystem.login_user(username, password):
        UserSystem.set_current_user(username)
        get_tree().change_scene_to_file("res://Lobby.tscn")
    else:
        show_error("Invalid credentials!")
        password_input.text = ""

# In Lobby.gd
func _ready():
    var current_user = UserSystem.get_current_user()
    print("Welcome, ", current_user, "!")
```

## Future Enhancements

- Email verification
- Password recovery
- Account deletion
- Profile customization
- Social features
- OAuth integration
