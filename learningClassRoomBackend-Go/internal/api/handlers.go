package api

import (
	"fmt"
	"log"
	"net/http"

	"github.com/feipian/learning-classroom-backend/internal/auth"
	"github.com/feipian/learning-classroom-backend/internal/models"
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
				"id":       user.ID,
				"username": user.Username,
				"email":    user.Email,
				"created_at": user.CreatedAt,
			},
		})
	}
}

// LoginUser handles user login
func LoginUser(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		var req models.UserLoginRequest

		if err := c.Bind(&req); err != nil {
			log.Printf("❌ Invalid login request: %v", err)
			return c.JSON(http.StatusBadRequest, map[string]string{"error": "Invalid request data"})
		}

		// Find user
		var user models.User
		if result := db.Where("username = ?", req.Username).First(&user); result.Error != nil {
			log.Printf("⚠️  User not found: %s", req.Username)
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Invalid username or password"})
		}

		// Verify password
		if !auth.VerifyPassword(req.Password, user.PasswordHash) {
			log.Printf("⚠️  Invalid password for user: %s", req.Username)
			return c.JSON(http.StatusUnauthorized, map[string]string{"error": "Invalid username or password"})
		}

		// Generate JWT token
		token, err := auth.GenerateToken(user.ID, user.Username, user.Email)
		if err != nil {
			log.Printf("❌ Failed to generate token: %v", err)
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to generate token"})
		}

		log.Printf("✅ User logged in successfully: %s", user.Username)

		// Return token and user data
		return c.JSON(http.StatusOK, map[string]interface{}{
			"token": token,
			"user": map[string]interface{}{
				"id":       user.ID,
				"username": user.Username,
				"email":    user.Email,
				"points":   user.Points,
				"sessions": user.Sessions,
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
			"username":              user.Username,
			"points":                user.Points,
			"sessions":              user.Sessions,
			"study_streak":          user.StudyStreak,
			"perfect_focus_sessions": user.PerfectFocusSessions,
			"joined_date":           user.JoinedDate,
			"last_played":           user.LastPlayed,
		})
	}
}
