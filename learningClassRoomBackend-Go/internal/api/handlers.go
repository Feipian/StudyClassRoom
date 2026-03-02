package api

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"time"

	"github.com/feipian/learning-classroom-backend/internal/auth"
	"github.com/feipian/learning-classroom-backend/internal/models"
	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
	"gorm.io/gorm"
)

// RegisterUser handles user registration
func RegisterUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req models.UserRegisterRequest

		if err := c.Bind(&req); err != nil {
			log.Printf("❌ Invalid registration request: %v", err)
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Invalid request data"})
		}

		// Check if user already exists
		var existingUser models.User
		if result := db.Where("username = ? OR email = ?", req.Username, req.Email).First(&existingUser); result.Error == nil {
			log.Printf("⚠️  User already exists: %s or %s", req.Username, req.Email)
			return c.JSON(http.StatusConflict, map[string]string{"error": "Username or email already exists"})
		}

		// Hash password
		passwordHash, err := auth.HashPassword(req.Password)
		if err != nil {
			log.Printf("❌ Failed to hash password: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to process registration"})
		}

		// Create new user
		user := models.User{
			Username:     req.Username,
			Email:        req.Email,
			PasswordHash: passwordHash,
			Points:       0,
			Sessions:     0,
		}

		if result := db.Create(&user); result.Error != nil {
			log.Printf("❌ Failed to create user: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to create user"})
		}

		log.Printf("✅ User registered successfully: %s", user.Username)

		// Return user data (without password hash)
		return c.JSON(http.StatusCreated, map[string]interface{}{
			"message": "User registered successfully",
			"user": map[string]interface{}{
				"id":         user.ID,
				"username":   user.Username,
				"email":      user.Email,
				"created_at": user.CreatedAt,
			},
		})
	}
}

// LoginUser handles user login
func LoginUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req struct {
			Username string `json:"username"`
			Password string `json:"password"`
		}

		if err := c.Bind(&req); err != nil {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Invalid request"})
		}

		// Find user
		var user models.User
		if err := db.Where("username = ?", req.Username).First(&user).Error; err != nil {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Invalid username or password"})
		}

		// Verify password
		if !auth.VerifyPassword(req.Password, user.PasswordHash) {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Invalid username or password"})
		}

		// Check if user already has an active session
		var activeSession models.Session
		result := db.Where("user_id = ? AND expires_at > ?", user.ID, time.Now()).First(&activeSession)

		if result.Error == nil {
			// Active session exists - reject login
			log.Printf("❌ LOGIN REJECTED: User %s already logged in. Active session: %s (expires: %v)",
				user.Username, activeSession.Token[:20]+"...", activeSession.ExpiresAt)
			return c.JSON(http.StatusConflict, map[string]string{
				"error":   "User already logged in from another device",
				"message": "Please logout from your other device first",
			})
		}

		// Clear any expired sessions
		db.Where("user_id = ? AND expires_at <= ?", user.ID, time.Now()).Delete(&models.Session{})

		// Generate new token
		token := jwt.NewWithClaims(jwt.SigningMethodHS256, jwt.MapClaims{
			"user_id": user.ID,
			"exp":     time.Now().Add(24 * time.Hour).Unix(),
		})

		tokenString, err := token.SignedString([]byte(os.Getenv("JWT_SECRET")))
		if err != nil {
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Token generation failed"})
		}

		// Store session in database
		session := models.Session{
			UserID:    user.ID,
			Token:     tokenString,
			ExpiresAt: time.Now().Add(24 * time.Hour),
		}
		if err := db.Create(&session).Error; err != nil {
			log.Printf("❌ Failed to create session for user %s: %v", user.Username, err)
		} else {
			log.Printf("✅ LOGIN SUCCESSFUL: User %s (ID: %s) - Session created (expires: %v)",
				user.Username, user.ID, session.ExpiresAt)
		}

		return c.JSON(http.StatusOK, map[string]interface{}{
			"token": tokenString,
			"user": map[string]interface{}{
				"id":       user.ID,
				"username": user.Username,
				"email":    user.Email,
				"points":   user.Points,
			},
		})
	}
}

// GetUser retrieves a user by ID
func GetUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		userID := c.Param("id")

		var user models.User
		if result := db.First(&user, "id = ?", userID); result.Error != nil {
			log.Printf("⚠️  User not found: %s", userID)
			return c.JSON(http.StatusNotFound, map[string]string{"error": "User not found"})
		}

		return c.JSON(http.StatusOK, user)
	}
}

// UpdateUser updates user profile
func UpdateUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		userID := c.Param("id")
		var req models.UserUpdateRequest

		if err := c.Bind(&req); err != nil {
			log.Printf("❌ Invalid update request: %v", err)
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Invalid request data"})
		}

		var user models.User
		if result := db.First(&user, "id = ?", userID); result.Error != nil {
			log.Printf("⚠️  User not found: %s", userID)
			return c.JSON(http.StatusNotFound, map[string]string{"error": "User not found"})
		}

		// Update only provided fields
		updates := map[string]interface{}{}
		if req.Email != "" {
			updates["email"] = req.Email
		}
		if req.Points > 0 {
			updates["points"] = req.Points
		}
		if req.Sessions > 0 {
			updates["sessions"] = req.Sessions
		}

		if result := db.Model(&user).Updates(updates); result.Error != nil {
			log.Printf("❌ Failed to update user: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to update user"})
		}

		log.Printf("✅ User updated: %s", userID)

		return c.JSON(http.StatusOK, map[string]interface{}{
			"message": "User updated successfully",
			"user":    user,
		})
	}
}

// DeleteUser deletes a user account
func DeleteUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		userID := c.Param("id")

		var user models.User
		if result := db.First(&user, "id = ?", userID); result.Error != nil {
			log.Printf("⚠️  User not found: %s", userID)
			return c.JSON(http.StatusNotFound, map[string]string{"error": "User not found"})
		}

		if result := db.Delete(&user); result.Error != nil {
			log.Printf("❌ Failed to delete user: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to delete user"})
		}

		log.Printf("✅ User deleted: %s", userID)

		return c.JSON(http.StatusOK, map[string]string{"message": "User deleted successfully"})
	}
}

// GetLeaderboard retrieves the top players
func GetLeaderboard(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		limit := 10
		if l := c.QueryParam("limit"); l != "" {
			fmt.Sscanf(l, "%d", &limit)
		}

		var users []models.User
		if result := db.Order("points DESC").Limit(limit).Find(&users); result.Error != nil {
			log.Printf("❌ Failed to fetch leaderboard: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to fetch leaderboard"})
		}

		// Format leaderboard response
		leaderboard := make([]map[string]interface{}, 0)
		for i, user := range users {
			leaderboard = append(leaderboard, map[string]interface{}{
				"rank":     i + 1,
				"username": user.Username,
				"points":   user.Points,
				"sessions": user.Sessions,
			})
		}

		return c.JSON(http.StatusOK, map[string]interface{}{
			"leaderboard": leaderboard,
			"count":       len(leaderboard),
		})
	}
}

// UpdateUserStats updates user statistics
func UpdateUserStats(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		userID := c.Param("id")
		var req models.UserStatsRequest

		if err := c.Bind(&req); err != nil {
			log.Printf("❌ Invalid stats update request: %v", err)
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Invalid request data"})
		}

		var user models.User
		if result := db.First(&user, "id = ?", userID); result.Error != nil {
			log.Printf("⚠️  User not found: %s", userID)
			return c.JSON(http.StatusNotFound, map[string]string{"error": "User not found"})
		}

		// Update stats
		updates := map[string]interface{}{}
		if req.Points > 0 {
			updates["points"] = user.Points + req.Points // Accumulate points
		}
		if req.Sessions > 0 {
			updates["sessions"] = user.Sessions + req.Sessions // Accumulate sessions
		}
		if req.StudyStreak >= 0 {
			updates["study_streak"] = req.StudyStreak
		}
		if req.PerfectFocusSessions > 0 {
			updates["perfect_focus_sessions"] = user.PerfectFocusSessions + req.PerfectFocusSessions
		}

		if result := db.Model(&user).Updates(updates); result.Error != nil {
			log.Printf("❌ Failed to update stats: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to update stats"})
		}

		log.Printf("✅ Stats updated for user: %s", userID)

		return c.JSON(http.StatusOK, map[string]interface{}{
			"message": "Stats updated successfully",
			"user":    user,
		})
	}
}

// GetUserStats retrieves user statistics
func GetUserStats(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		userID := c.Param("id")

		var user models.User
		if result := db.First(&user, "id = ?", userID); result.Error != nil {
			log.Printf("⚠️  User not found: %s", userID)
			return c.JSON(http.StatusNotFound, map[string]string{"error": "User not found"})
		}

		return c.JSON(http.StatusOK, map[string]interface{}{
			"username":               user.Username,
			"points":                 user.Points,
			"sessions":               user.Sessions,
			"study_streak":           user.StudyStreak,
			"perfect_focus_sessions": user.PerfectFocusSessions,
			"joined_date":            user.JoinedDate,
			"last_played":            user.LastPlayed,
		})
	}
}

// GetAllUsers retrieves all users in the system
func GetAllUsers(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get pagination parameters
		limit := 100
		offset := 0
		if l := c.QueryParam("limit"); l != "" {
			fmt.Sscanf(l, "%d", &limit)
		}
		if o := c.QueryParam("offset"); o != "" {
			fmt.Sscanf(o, "%d", &offset)
		}

		var users []models.User
		if result := db.Limit(limit).Offset(offset).Find(&users); result.Error != nil {
			log.Printf("❌ Failed to fetch users: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to fetch users"})
		}

		log.Printf("✅ Retrieved %d users", len(users))

		// Return users as array
		return c.JSON(http.StatusOK, map[string]interface{}{
			"data":  users,
			"total": len(users),
		})
	}
}

// GetUserFriends retrieves the current user's friends list
func GetUserFriends(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT token (middleware should set this)
		userID := c.Get("user_id")
		if userID == nil {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		currentUserID := userID.(string)

		// For now, return empty array (friends system not fully implemented)
		// TODO: Implement friends table and relationship
		var friends []models.User

		log.Printf("✅ Retrieved friends for user: %s", currentUserID)

		return c.JSON(http.StatusOK, map[string]interface{}{
			"data": friends,
		})
	}
}

// GetFriendRequests retrieves pending friend requests for the current user
func GetFriendRequests(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT token
		userID := c.Get("user_id")
		if userID == nil {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		currentUserID := userID.(string)

		// For now, return empty array (friends system not fully implemented)
		// TODO: Implement friend_requests table
		var requests []map[string]interface{}

		log.Printf("✅ Retrieved friend requests for user: %s", currentUserID)

		return c.JSON(http.StatusOK, map[string]interface{}{
			"data": requests,
		})
	}
}

// SendFriendRequest sends a friend request from current user to recipient
func SendFriendRequest(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT token
		userID := c.Get("user_id")
		if userID == nil {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		currentUserID := userID.(string)

		var req map[string]string
		if err := c.Bind(&req); err != nil {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Invalid request"})
		}

		recipientID := req["recipient_id"]
		if recipientID == "" {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "recipient_id required"})
		}

		log.Printf("✅ Friend request sent from %s to %s", currentUserID, recipientID)

		// TODO: Implement friend_requests table and logic
		return c.JSON(http.StatusCreated, map[string]string{
			"message": "Friend request sent",
		})
	}
}

// AcceptFriendRequest accepts a friend request
func AcceptFriendRequest(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT token
		userID := c.Get("user_id")
		if userID == nil {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		requestID := c.Param("id")

		log.Printf("✅ Friend request %s accepted", requestID)

		// TODO: Implement friend request acceptance logic
		return c.JSON(http.StatusOK, map[string]string{
			"message": "Friend request accepted",
		})
	}
}

// DeclineFriendRequest declines a friend request
func DeclineFriendRequest(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT token
		userID := c.Get("user_id")
		if userID == nil {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		requestID := c.Param("id")

		log.Printf("✅ Friend request %s declined", requestID)

		// TODO: Implement friend request decline logic
		return c.JSON(http.StatusOK, map[string]string{
			"message": "Friend request declined",
		})
	}
}

// RemoveFriend removes a friend from the current user's friend list
func RemoveFriend(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT token
		userID := c.Get("user_id")
		if userID == nil {
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		friendID := c.Param("id")

		log.Printf("✅ Friend %s removed", friendID)

		// TODO: Implement friend removal logic
		return c.JSON(http.StatusOK, map[string]string{
			"message": "Friend removed",
		})
	}
}

// LogoutUser handles user logout
func LogoutUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get user from context (set by JWT middleware)
		user := c.Get("user").(*jwt.Token)
		claims := user.Claims.(jwt.MapClaims)
		userID := claims["user_id"].(string)

		// ✅ Delete session from database
		db.Where("user_id = ?", userID).Delete(&models.Session{})

		return c.JSON(http.StatusOK, map[string]string{"message": "Logged out successfully"})
	}
}
