# Learning Classroom - User Guide

## Overview

**Learning Classroom** is a multiplayer study game where friends can study together in a shared virtual environment. One person hosts a study session, and others can join to study collaboratively while seeing each other's characters in real-time.

---

## Getting Started

### System Requirements

- **Godot Engine:** v4.4.1 or later
- **Network:** Local network or internet connection for multiplayer
- **Screen Resolution:** Minimum 320x180 (game window stretches to your monitor size)

### Launching the Game

1. Open the project in Godot Engine
2. Click **Play** (or press `F5`)
3. The **Main Menu** will appear

---

## Main Menu

The main menu has four options:

| Option | Use Case | Who Can Use |
|--------|----------|------------|
| **Start** | Join an existing study session | Anyone (Clients) |
| **Options** | Customize game settings | Anyone |
| **Exit** | Quit the game | Anyone |
| **Launch Server** | Create and host a study session | Host |

### Navigation

- **Up/Down Arrow Keys** - Move selection up/down
- **Enter** - Select option

---

## Hosting a Study Session (Server)

### Step 1: Launch Server

1. From **Main Menu**, press Up/Down to select **"Launch Server"**
2. Press **Enter**
3. You'll see message: **"Server created! Host is now in the game lobby."**

### Step 2: Wait in Lobby

The **Lobby Screen** shows:
- Status: **"Hosting. Others can join anytime, then start."**
- **Start** button (green)
- Your server is now visible to other players

### Step 3: Start the Game

1. Wait for other players to join (you'll see them in the lobby)
2. When ready, click **"Start"** button
3. Everyone (including you) will be transported to the **Study Scene**
4. You'll see your character and other players' characters appear on screen

---

## Joining a Study Session (Client)

### Step 1: Join Game

1. From **Main Menu**, select **"Start"**
2. Press **Enter**
3. The **Lobby Screen** appears with available server IPs

### Step 2: Select Server

The lobby shows a list of available servers (currently: `127.0.0.1` and `localhost`)

- **Click a server IP** in the list to select it
- The selected IP will be highlighted
- Press **"Join Server"** button

### Step 3: Connect

- You'll see: **"Connected! Waiting for game..."**
- Wait for the host to click **"Start"**
- You'll be transported to the **Study Scene** with the host

### Step 4: See Your Character

- Your character appears on screen
- You can see other players' characters
- You can now study together!

---

## Study Scene

Once in the **Study Scene**, you can see:

- **Your Character** - The character you control (you'll have full control)
- **Other Players** - Study partners' characters appear in real-time
- **Timer** (top-left) - Shows remaining study time
- **Focus Label** - Shows "Focus (min)"
- **Study Time SpinBox** - Adjust study duration before starting
- **Stars/Reward** (top-right) - Your accumulated study points

### Controls in Study Scene

| Input | Action |
|-------|--------|
| **Mouse Click** | Move your character to clicked location |
| **Arrow Keys** | Alternative movement (if supported) |

### Study Duration

- **Default:** 25 minutes (Pomodoro technique)
- **Adjustable:** Use the **Study Time SpinBox** to change duration (1-180 minutes)
- Study time **CANNOT be changed** while studying is active

### Study Timer

- **Format:** MM:SS (Minutes:Seconds)
- **Display:** Top-left of screen
- When timer reaches **00:00**, you get a reward and the study session ends

### Earning Rewards

- Complete a study session to earn **Stars**
- **Points earned:** Session duration (minutes) ÷ 5
  - 25-minute session = 5 stars ✨
  - 50-minute session = 10 stars ✨
- Stars are saved automatically
- View total stars in **"Stars: X"** display (top-right)

---

## Character Control

### Moving Your Character

1. **Click anywhere on screen** with your mouse
2. Your character will walk to that location
3. Other players will see your movement in real-time

### Character Visibility

- You control **only your own character**
- Other characters move based on what other players do
- All movements are synchronized across all players

### Character Information

- Each character has a **unique ID** (peer ID)
- Your character responds only to **your input**
- Other players cannot move your character

---

## Network Architecture

### Server (Host)

- **Responsibility:** Control game state, spawn all players
- **Port:** 7000 (ENet protocol)
- **Broadcasting:** Server advertises presence to network during lobby phase
- Only one server can run per session

### Client (Player)

- **Responsibility:** Receive game updates, send input
- **Connection:** Connects to server's IP address and port 7000
- **Multiple clients:** Many players can connect to one server
- Must know the server's IP address to join

### Synchronization

- Server spawns all player characters
- Client movements are sent to server and broadcast to all peers
- All players see the same character positions in real-time

---

## Troubleshooting

### "Failed to connect to server"

**Problem:** Client cannot connect to the server
- **Solution 1:** Ensure server is running and has clicked "Launch Server"
- **Solution 2:** Check IP address is correct (127.0.0.1 for local testing)
- **Solution 3:** Verify both are on same network
- **Solution 4:** Check firewall isn't blocking port 7000

### "No characters appear in study scene"

**Problem:** Players spawn but are invisible
- **Solution 1:** Wait 1-2 seconds after loading (characters load with a slight delay)
- **Solution 2:** Check screen resolution (game is optimized for 320x180 viewport)
- **Solution 3:** Characters may be off-screen if spawned far away
  - Try clicking on visible area to move your character

### "Cannot control my character"

**Problem:** Mouse clicks don't move your character
- **Solution 1:** Ensure you're in the Study Scene (not in Lobby)
- **Solution 2:** Wait for scene to fully load
- **Solution 3:** You must be the authority for your own character
  - Server should have spawned you automatically

### "Joined the game but stuck in Lobby"

**Problem:** Lobby shows but game doesn't start
- **Solution 1:** Wait for host to click "Start" button
- **Solution 2:** Host must be in same lobby as you
- **Solution 3:** Check host didn't go back to main menu

### "Other players don't appear"

**Problem:** You see your character but not others
- **Solution 1:** Wait 2-3 seconds (characters load asynchronously)
- **Solution 2:** Other players may not have joined yet
- **Solution 3:** Server must have spawned all players
  - Check server console for "Player X added to scene tree" messages

---

## Game Features

### ✅ Implemented

- [x] Multiplayer synchronization (ENet protocol)
- [x] Character spawning for all players
- [x] Real-time movement synchronization
- [x] Server/client lobby system
- [x] Adjustable study duration (1-180 minutes)
- [x] Reward system (stars)
- [x] Settings persistence (saved to user home directory)
- [x] Sound effects (button clicks)
- [x] Optimized for 320x180 viewport (scales to any screen)

### 🔄 In Progress

- [ ] Finish reward animations
- [ ] Chat/messaging system between players
- [ ] Player customization (character skins)
- [ ] Server discovery (currently manual IP entry)

### 📋 Planned

- [ ] Game pause/resume functionality
- [ ] Break timer (Pomodoro break reminder)
- [ ] Leaderboard system
- [ ] Multiple study rooms
- [ ] Voice chat integration

---

## Tips for Best Experience

1. **Start with Local Testing**
   - Both server and client on same computer
   - Use `127.0.0.1` to connect
   - Great for testing before playing over network

2. **Network Play**
   - Both players must be on same network
   - Get server player's IP address (use `ipconfig` on Windows)
   - Enter IP in client's lobby to connect

3. **Optimal Study Duration**
   - 25 minutes is great for focus sessions
   - 50 minutes for longer work
   - Take breaks between sessions

4. **Earning Rewards**
   - Complete full study sessions to earn stars
   - Stars accumulate across sessions
   - Rewards are based on time spent studying

5. **Game Performance**
   - Game runs at 60 FPS on most systems
   - Network latency affects movement visibility (20-100ms typical)
   - Slight delay in seeing other players' movement is normal

---

## Keyboard Shortcuts

| Key | Action |
|-----|--------|
| **↑/↓** | Navigate menu |
| **Enter** | Select option |
| **Esc** (planned) | Return to main menu |
| **Mouse Click** | Move character |

---

## Settings & Data

### Settings Saved

- **Focus duration** (study time in minutes)
- **Total sessions completed**
- **Total stars earned**

### Save Location

- **Windows:** `C:\Users\[YourUsername]\AppData\Roaming\Godot\app_userdata\Learning_ClassRoom\`
- **macOS:** `~/Library/Application Support/Godot/app_userdata/Learning_ClassRoom/`
- **Linux:** `~/.local/share/godot/app_userdata/Learning_ClassRoom/`

### Clear Settings

Delete the `settings.cfg` file in the save location to reset all progress

---

## Frequently Asked Questions

**Q: Can I play solo (single-player)?**
- A: Not currently. This game is designed for multiplayer. You can create a server and test locally.

**Q: How many players can join?**
- A: Theoretically unlimited, but tested with 2 players. Performance may vary with many players.

**Q: What if host disconnects?**
- A: Game will disconnect all clients. Host must stay online during study sessions.

**Q: Can I change study time while studying?**
- A: No. Study time is locked once the session starts. Plan your session before starting.

**Q: Do my stars save?**
- A: Yes! Stars are saved automatically after each study session completes.

**Q: Can I play over the internet?**
- A: Yes, if you know the server's public IP address. Port forwarding may be needed.

**Q: Is there a single-player mode?**
- A: Not yet, but it's planned for future updates.

---

## Support & Feedback

For issues or feature requests:
1. Check the **Troubleshooting** section above
2. Review the **Tips for Best Experience**
3. Check console logs (Godot output) for error messages
4. Report issues with detailed reproduction steps

---

## Version Information

- **Game Version:** 1.0
- **Godot Engine:** 4.4.1 or later
- **Network Protocol:** ENet (Godot native)
- **Last Updated:** February 2026

---

## License

This project is provided as-is for educational and personal use.

---

**Happy studying! 📚✨**
