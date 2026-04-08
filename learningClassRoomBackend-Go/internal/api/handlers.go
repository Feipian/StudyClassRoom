package api

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"time"
	// "unicode"

	"github.com/feipian/learning-classroom-backend/internal/auth"
	"github.com/feipian/learning-classroom-backend/internal/models"
	"github.com/golang-jwt/jwt/v5"
	"github.com/labstack/echo/v4"
	"gorm.io/gorm"

	"crypto/rand"
	"encoding/hex"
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

		// ✅ CHECK: Prevent simultaneous login from multiple devices
		// Only allow one ACTIVE session per user at a time
		var existingSession models.Session
		result := db.Where("user_id = ? AND status = ?", user.ID, "active").First(&existingSession)
		if result.Error == nil {
			// Check if session has expired
			if time.Now().Before(existingSession.ExpiresAt) {
				// Session still valid
				log.Printf("⚠️ BLOCKED: User %s already logged in from another device (Session ID: %s)", user.Username, existingSession.UserID)
				return c.JSON(http.StatusConflict, map[string]string{"error": "This account is already logged in from another device. Please logout first."})
			} else {
				// Session has expired, mark it as logged_out and allow new login
				log.Printf("⚠️ Old session expired for %s, marking as logged_out", user.Username)
				db.Model(&existingSession).Update("status", "logged_out")
			}
		} else if result.Error != gorm.ErrRecordNotFound {
			// Database error
			log.Printf("❌ Database error checking sessions: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Server error"})
		}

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

func generateSecureToken() (string, error) {
	b := make([]byte, 32) // 32 bytes = 256 bits
	if _, err := rand.Read(b); err != nil {
		return "", err
	}
	return hex.EncodeToString(b), nil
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

		// Get all friendships where current user is one of the participants
		var friendships []models.Friendship
		if err := db.Where("user_id_1 = ? OR user_id_2 = ?", currentUserID, currentUserID).Find(&friendships).Error; err != nil {
			log.Printf("❌ Error fetching friendships: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to fetch friends"})
		}

		// Extract friend IDs
		var friendIDs []string
		for _, friendship := range friendships {
			if friendship.UserID1 == currentUserID {
				friendIDs = append(friendIDs, friendship.UserID2)
			} else {
				friendIDs = append(friendIDs, friendship.UserID1)
			}
		}

		// Fetch friend details
		var friends []models.User
		if len(friendIDs) > 0 {
			if err := db.Where("id IN ?", friendIDs).Find(&friends).Error; err != nil {
				log.Printf("❌ Error fetching friend details: %v", err)
				return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to fetch friend details"})
			}
		}

		log.Printf("✅ Retrieved %d friends for user: %s", len(friends), currentUserID)

		// Return friends with their details
		type FriendResponse struct {
			ID       string `json:"id"`
			Username string `json:"username"`
			Email    string `json:"email"`
			Points   int    `json:"points"`
			Sessions int    `json:"sessions"`
		}

		var response []FriendResponse
		for _, friend := range friends {
			response = append(response, FriendResponse{
				ID:       friend.ID,
				Username: friend.Username,
				Email:    friend.Email,
				Points:   friend.Points,
				Sessions: friend.Sessions,
			})
		}

		return c.JSON(http.StatusOK, map[string]interface{}{
			"data": response,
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

		// Get all pending requests TO current user (requests they received)
		var requests []models.FriendRequest
		if err := db.Preload("FromUser").Where("to_user_id = ? AND status = ?", currentUserID, "pending").Find(&requests).Error; err != nil {
			log.Printf("❌ Error fetching friend requests: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to fetch requests"})
		}

		log.Printf("✅ Retrieved %d friend requests for user: %s", len(requests), currentUserID)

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

		// get the userName who is sending the request
		userNameFrom := req["from_user_name"] // ✅ CORRECT - matches the model
		if userNameFrom == "" {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "user_Name_from required"})
		}

		recipientID := req["recipient_id"]
		if recipientID == "" {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "recipient_id required"})
		}

		// Validate recipient exists
		var recipient models.User
		if err := db.First(&recipient, "id = ?", recipientID).Error; err != nil {
			return c.JSON(http.StatusNotFound, map[string]string{"error": "Recipient not found"})
		}

		// Check if already friends
		var friendship models.Friendship
		userID1, userID2 := currentUserID, recipientID
		if userID1 > userID2 {
			userID1, userID2 = userID2, userID1
		}
		if err := db.Where("user_id_1 = ? AND user_id_2 = ?", userID1, userID2).First(&friendship).Error; err == nil {
			return c.JSON(http.StatusConflict, map[string]string{"error": "Already friends"})
		}

		// Check if request already pending
		var existingRequest models.FriendRequest
		if err := db.Where("from_user_id = ? AND to_user_id = ? AND status = ?", currentUserID, recipientID, "pending").First(&existingRequest).Error; err == nil {
			return c.JSON(http.StatusConflict, map[string]string{"error": "Request already pending"})
		}

		// Create new friend request
		friendRequest := models.FriendRequest{
			FromUserName: userNameFrom,
			FromUserID:   currentUserID,
			ToUserID:     recipientID,
			Status:       "pending",
		}

		if err := db.Create(&friendRequest).Error; err != nil {
			log.Printf("❌ Failed to create friend request: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to send request"})
		}

		log.Printf("✅ Friend request sent from %s to %s (Request ID: %s)", currentUserID, recipientID, friendRequest.ID)

		return c.JSON(http.StatusCreated, map[string]interface{}{
			"message": "Friend request sent",
			"request": friendRequest,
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

		currentUserID := userID.(string)
		requestID := c.Param("id")

		// Get the friend request
		var friendRequest models.FriendRequest
		if err := db.First(&friendRequest, "id = ?", requestID).Error; err != nil {
			return c.JSON(http.StatusNotFound, map[string]string{"error": "Request not found"})
		}

		// Verify current user is the recipient
		if friendRequest.ToUserID != currentUserID {
			return c.JSON(http.StatusForbidden, map[string]string{"error": "Cannot accept other users' requests"})
		}

		// Check if already pending
		if friendRequest.Status != "pending" {
			return c.JSON(http.StatusConflict, map[string]string{"error": "Request is no longer pending"})
		}

		// Start transaction
		tx := db.Begin()

		// Update request status
		if err := tx.Model(&friendRequest).Update("status", "accepted").Error; err != nil {
			tx.Rollback()
			log.Printf("❌ Failed to update friend request: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to accept request"})
		}

		// Create friendship record
		userID1, userID2 := friendRequest.FromUserID, friendRequest.ToUserID
		if userID1 > userID2 {
			userID1, userID2 = userID2, userID1
		}

		friendship := models.Friendship{
			UserID1: userID1,
			UserID2: userID2,
		}

		if err := tx.Create(&friendship).Error; err != nil {
			tx.Rollback()
			log.Printf("❌ Failed to create friendship: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to create friendship"})
		}

		// Commit transaction
		if err := tx.Commit().Error; err != nil {
			log.Printf("❌ Transaction failed: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to process request"})
		}

		log.Printf("✅ Friend request %s accepted. Friendship created between %s and %s", requestID, friendRequest.FromUserID, friendRequest.ToUserID)

		fromPayload := map[string]interface{}{
			"type":              "friendship_updated",
			"event":             "accepted",
			"friend_user_id":    friendRequest.ToUserID,
			"friend_request_id": requestID,
			"at":                time.Now().UTC().Format(time.RFC3339),
		}
		if err := PublishUserEvent(friendRequest.FromUserID, fromPayload); err != nil {
			log.Printf("⚠️ Failed to publish friendship update to user %s: %v", friendRequest.FromUserID, err)
		}

		toPayload := map[string]interface{}{
			"type":              "friendship_updated",
			"event":             "accepted",
			"friend_user_id":    friendRequest.FromUserID,
			"friend_request_id": requestID,
			"at":                time.Now().UTC().Format(time.RFC3339),
		}
		// check publish
		if err := PublishUserEvent(friendRequest.ToUserID, toPayload); err != nil {
			log.Printf("⚠️ Failed to publish friendship update to user %s: %v", friendRequest.ToUserID, err)
		}

		return c.JSON(http.StatusOK, map[string]interface{}{
			"message":    "Friend request accepted",
			"friendship": friendship,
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

		currentUserID := userID.(string)
		requestID := c.Param("id")

		// Get the friend request
		var friendRequest models.FriendRequest
		if err := db.First(&friendRequest, "id = ?", requestID).Error; err != nil {
			return c.JSON(http.StatusNotFound, map[string]string{"error": "Request not found"})
		}

		// Verify current user is the recipient
		if friendRequest.ToUserID != currentUserID {
			return c.JSON(http.StatusForbidden, map[string]string{"error": "Cannot decline other users' requests"})
		}

		// Check if already pending
		if friendRequest.Status != "pending" {
			return c.JSON(http.StatusConflict, map[string]string{"error": "Request is no longer pending"})
		}

		// Update request status to declined
		if err := db.Model(&friendRequest).Update("status", "declined").Error; err != nil {
			log.Printf("❌ Failed to decline friend request: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to decline request"})
		}

		log.Printf("✅ Friend request %s declined", requestID)

		return c.JSON(http.StatusOK, map[string]interface{}{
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

		currentUserID := userID.(string)
		friendID := c.Param("id")

		// Find the friendship record
		var friendship models.Friendship
		userID1, userID2 := currentUserID, friendID
		if userID1 > userID2 {
			userID1, userID2 = userID2, userID1
		}

		result := db.Where("user_id_1 = ? AND user_id_2 = ?", userID1, userID2).First(&friendship)
		if result.Error != nil {
			return c.JSON(http.StatusNotFound, map[string]string{"error": "Friendship not found"})
		}

		// Delete the friendship
		if err := db.Delete(&friendship).Error; err != nil {
			log.Printf("❌ Failed to remove friend: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to remove friend"})
		}

		log.Printf("✅ Friend %s removed from user %s", friendID, currentUserID)

		return c.JSON(http.StatusOK, map[string]interface{}{
			"message": "Friend removed",
		})
	}
}

// LogoutUser handles user logout
func LogoutUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get user_id from context (set by JWT middleware)
		userID, ok := c.Get("user_id").(string)
		if !ok || userID == "" {
			log.Println("❌ Could not extract user_id from context")
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Invalid user context"})
		}

		username, _ := c.Get("username").(string)

		log.Printf("🚪 LOGOUT REQUEST received for user: %s (%s)", username, userID)
		log.Printf("   📤 Request headers: %v", c.Request().Header.Get("Authorization")[:20])

		// ✅ Mark session as logged_out (don't delete, just mark status)
		result := db.Model(&models.Session{}).Where("user_id = ?", userID).Update("status", "logged_out")

		if result.Error != nil {
			log.Printf("❌ Failed to logout user %s (%s): %v", username, userID, result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Logout failed"})
		}

		log.Printf("✅ LOGOUT SUCCESSFUL - User %s (%s) - marked %d session(s) as logged_out", username, userID, result.RowsAffected)
		log.Printf("   📝 Sessions marked as logged_out: %d", result.RowsAffected)
		return c.JSON(http.StatusOK, map[string]string{"message": "Logged out successfully"})
	}
}

// CleanupExpiredSessions removes all expired sessions from the database
func CleanupExpiredSessions(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Delete all expired sessions
		now := time.Now()
		result := db.Where("expires_at < ?", now).Delete(&models.Session{})

		if result.Error != nil {
			log.Printf("❌ Failed to cleanup expired sessions: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Cleanup failed"})
		}

		log.Printf("✅ Cleaned up %d expired sessions", result.RowsAffected)
		return c.JSON(http.StatusOK, map[string]interface{}{
			"message": "Cleanup completed",
			"deleted": result.RowsAffected,
		})
	}
}

// ForceCleanupAllSessions removes ALL sessions from the database (for testing/maintenance)
func ForceCleanupAllSessions(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Delete ALL sessions
		result := db.Delete(&models.Session{})

		if result.Error != nil {
			log.Printf("❌ Failed to force cleanup sessions: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Cleanup failed"})
		}

		log.Printf("⚠️  FORCE CLEANUP: Deleted ALL %d sessions from database", result.RowsAffected)
		return c.JSON(http.StatusOK, map[string]interface{}{
			"message": "All sessions deleted",
			"deleted": result.RowsAffected,
		})
	}
}

// ============ CHAT/MESSAGE HANDLERS ============

// SendMessage sends a private message to another user
func SendMessage(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get sender ID from JWT context
		senderID, ok := c.Get("user_id").(string)
		if !ok || senderID == "" {
			log.Println("❌ Could not extract user_id from context")
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		// Parse request body
		var req struct {
			ToUserID string `json:"to_user_id" binding:"required"`
			Content  string `json:"content" binding:"required,max=1000"`
		}

		if err := c.Bind(&req); err != nil {
			log.Printf("❌ Invalid message request: %v", err)
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Invalid request data"})
		}

		// Validate recipient exists
		var recipient models.User
		if result := db.Where("id = ?", req.ToUserID).First(&recipient); result.Error != nil {
			log.Printf("❌ Recipient not found: %s", req.ToUserID)
			return c.JSON(http.StatusNotFound, map[string]string{"error": "Recipient not found"})
		}

		// Prevent sending message to self
		if senderID == req.ToUserID {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Cannot send message to yourself"})
		}

		// Create message
		message := models.Message{
			FromUserID: senderID,
			ToUserID:   req.ToUserID,
			Content:    req.Content,
			IsRead:     false,
		}

		if result := db.Create(&message); result.Error != nil {
			log.Printf("❌ Failed to save message: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to send message"})
		}

		log.Printf("💬 Message sent from %s to %s (ID: %s)", senderID, req.ToUserID, message.ID)
		return c.JSON(http.StatusCreated, map[string]interface{}{
			"message": "Message sent successfully",
			"data":    message,
		})
	}
}

// GetMessages retrieves chat history with a specific user
func GetMessages(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT
		userID, ok := c.Get("user_id").(string)
		if !ok || userID == "" {
			log.Println("❌ Could not extract user_id from context")
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		// Get other user ID from URL parameter
		otherUserID := c.Param("user_id")
		if otherUserID == "" {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "user_id parameter required"})
		}

		// Get limit and offset from query parameters
		limit := 50
		offset := 0
		if l := c.QueryParam("limit"); l != "" {
			fmt.Sscanf(l, "%d", &limit)
		}
		if o := c.QueryParam("offset"); o != "" {
			fmt.Sscanf(o, "%d", &offset)
		}

		// Retrieve messages (both directions)
		var messages []models.Message
		result := db.Where(
			"(from_user_id = ? AND to_user_id = ?) OR (from_user_id = ? AND to_user_id = ?)",
			userID, otherUserID, otherUserID, userID,
		).
			Order("created_at DESC").
			Limit(limit).
			Offset(offset).
			Find(&messages)

		if result.Error != nil {
			log.Printf("❌ Failed to retrieve messages: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to retrieve messages"})
		}

		// Reverse to get chronological order
		for i, j := 0, len(messages)-1; i < j; i, j = i+1, j-1 {
			messages[i], messages[j] = messages[j], messages[i]
		}

		// Enrich messages with sender usernames
		type EnrichedMessage struct {
			ID           string      `json:"id"`
			FromUserID   string      `json:"from_user_id"`
			FromUsername string      `json:"from_username"`
			ToUserID     string      `json:"to_user_id"`
			Content      string      `json:"content"`
			IsRead       bool        `json:"is_read"`
			ReadAt       *time.Time  `json:"read_at"`
			CreatedAt    time.Time   `json:"created_at"`
		}

		var enrichedMessages []EnrichedMessage
		for _, msg := range messages {
			// Get sender's username
			var sender models.User
			if result := db.Where("id = ?", msg.FromUserID).First(&sender); result.Error == nil {
				enrichedMessages = append(enrichedMessages, EnrichedMessage{
					ID:           msg.ID,
					FromUserID:   msg.FromUserID,
					FromUsername: sender.Username,
					ToUserID:     msg.ToUserID,
					Content:      msg.Content,
					IsRead:       msg.IsRead,
					ReadAt:       msg.ReadAt,
					CreatedAt:    msg.CreatedAt,
				})
			} else {
				// Fallback if user not found
				enrichedMessages = append(enrichedMessages, EnrichedMessage{
					ID:           msg.ID,
					FromUserID:   msg.FromUserID,
					FromUsername: "Unknown",
					ToUserID:     msg.ToUserID,
					Content:      msg.Content,
					IsRead:       msg.IsRead,
					ReadAt:       msg.ReadAt,
					CreatedAt:    msg.CreatedAt,
				})
			}
		}

		log.Printf("📧 Retrieved %d messages between %s and %s", len(enrichedMessages), userID, otherUserID)
		return c.JSON(http.StatusOK, map[string]interface{}{
			"data":  enrichedMessages,
			"count": len(enrichedMessages),
		})
	}
}

// GetConversations retrieves list of users you have conversations with
func GetConversations(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT
		userID, ok := c.Get("user_id").(string)
		if !ok || userID == "" {
			log.Println("❌ Could not extract user_id from context")
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		// Find all unique users we've messaged with
		var conversations []struct {
			OtherUserID string
			Username    string
			LastMessage string
			LastTime    time.Time
			UnreadCount int
		}

		// Get distinct users from messages (both as sender and recipient)
		result := db.Raw(`
			SELECT DISTINCT 
				CASE WHEN from_user_id = ? THEN to_user_id ELSE from_user_id END as other_user_id
			FROM messages 
			WHERE from_user_id = ? OR to_user_id = ?
		`, userID, userID, userID).Scan(&conversations)

		if result.Error != nil && result.Error != gorm.ErrRecordNotFound {
			log.Printf("❌ Failed to retrieve conversations: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to retrieve conversations"})
		}

		// Get details for each conversation
		type ConversationDetail struct {
			OtherUserID string    `json:"other_user_id"`
			Username    string    `json:"username"`
			LastMessage string    `json:"last_message"`
			LastTime    time.Time `json:"last_time"`
			UnreadCount int       `json:"unread_count"`
		}

		var details []ConversationDetail
		for _, conv := range conversations {
			var user models.User
			db.Where("id = ?", conv.OtherUserID).First(&user)

			var lastMsg models.Message
			db.Where(
				"(from_user_id = ? AND to_user_id = ?) OR (from_user_id = ? AND to_user_id = ?)",
				userID, conv.OtherUserID, conv.OtherUserID, userID,
			).Order("created_at DESC").First(&lastMsg)

			var unreadCount int64
			db.Model(&models.Message{}).
				Where("from_user_id = ? AND to_user_id = ? AND is_read = false", conv.OtherUserID, userID).
				Count(&unreadCount)

			details = append(details, ConversationDetail{
				OtherUserID: conv.OtherUserID,
				Username:    user.Username,
				LastMessage: lastMsg.Content,
				LastTime:    lastMsg.CreatedAt,
				UnreadCount: int(unreadCount),
			})
		}

		log.Printf("📋 Retrieved %d conversations for user %s", len(details), userID)
		return c.JSON(http.StatusOK, map[string]interface{}{
			"data":  details,
			"count": len(details),
		})
	}
}

// MarkMessagesAsRead marks messages as read
func MarkMessagesAsRead(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT
		userID, ok := c.Get("user_id").(string)
		if !ok || userID == "" {
			log.Println("❌ Could not extract user_id from context")
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		// Get sender ID from URL parameter
		senderID := c.Param("user_id")
		if senderID == "" {
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "user_id parameter required"})
		}

		// Mark messages as read
		now := time.Now()
		result := db.Model(&models.Message{}).
			Where("from_user_id = ? AND to_user_id = ? AND is_read = false", senderID, userID).
			Updates(map[string]interface{}{
				"is_read": true,
				"read_at": &now,
			})

		if result.Error != nil {
			log.Printf("❌ Failed to mark messages as read: %v", result.Error)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to mark messages as read"})
		}

		log.Printf("✅ Marked %d messages as read for user %s", result.RowsAffected, userID)
		return c.JSON(http.StatusOK, map[string]interface{}{
			"message": "Messages marked as read",
			"updated": result.RowsAffected,
		})
	}
}

// GetUnreadCount returns count of unread messages
func GetUnreadCount(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		// Get current user ID from JWT
		userID, ok := c.Get("user_id").(string)
		if !ok || userID == "" {
			log.Println("❌ Could not extract user_id from context")
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Unauthorized"})
		}

		// Count unread messages
		var unreadCount int64
		db.Model(&models.Message{}).
			Where("to_user_id = ? AND is_read = false", userID).
			Count(&unreadCount)

		log.Printf("📬 User %s has %d unread messages", userID, unreadCount)
		return c.JSON(http.StatusOK, map[string]interface{}{
			"unread_count": unreadCount,
		})
	}
}

// Add this endpoint

func CheckFriendship(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req struct {
			UserID   string `json:"user_id"`
			FriendID string `json:"friend_id"`
		}
		log.Printf("🔍 CHECK FRIENDSHIP REQUEST: %v", req)
		if err := c.Bind(&req); err != nil {
			return c.JSON(http.StatusBadRequest, map[string]string{
				"error": "Invalid request",
			})
		}
		
		userId1, userId2 := req.UserID, req.FriendID
		if userId1 > userId2 {
			userId1, userId2 = userId2, userId1
		}

        var friendship models.Friendship
    err := db.Where("user_id_1 = ? AND user_id_2 = ?", userId1, userId2).First(&friendship).Error
    isFriend := err == nil

        return c.JSON(http.StatusOK, map[string]bool{
            "is_friend": isFriend,
        })
    }
}
