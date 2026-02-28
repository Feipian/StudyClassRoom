package api

import (
	"github.com/feipian/learning-classroom-backend/pkg/middleware"
	"github.com/labstack/echo/v4"
	"gorm.io/gorm"
)

// SetupRoutes configures all API routes
func SetupRoutes(e *echo.Echo, db *gorm.DB) {
	// API v1 routes
	v1 := e.Group("/api/v1")
	{
		// Authentication routes (no auth required)
		auth := v1.Group("/auth")
		{
			auth.POST("/register", RegisterUser(db))
			auth.POST("/login", LoginUser(db))
		}

		// User routes (requires JWT)
		users := v1.Group("/users")
		users.Use(middleware.JWTMiddleware())
		{
			users.GET("", GetAllUsers(db))                // List all users
			users.GET("/:id", GetUser(db))                // Get specific user
			users.PUT("/:id", UpdateUser(db))             // Update user
			users.DELETE("/:id", DeleteUser(db))          // Delete user
			users.POST("/:id/stats", UpdateUserStats(db)) // Update stats
			users.GET("/:id/stats", GetUserStats(db))     // Get stats
		}

		// Friend routes (requires JWT)
		friends := v1.Group("/friends")
		friends.Use(middleware.JWTMiddleware())
		{
			friends.GET("", GetUserFriends(db))                            // List current user's friends
			friends.GET("/requests", GetFriendRequests(db))                // List friend requests
			friends.POST("/request", SendFriendRequest(db))                // Send friend request
			friends.POST("/request/:id/accept", AcceptFriendRequest(db))   // Accept request
			friends.POST("/request/:id/decline", DeclineFriendRequest(db)) // Decline request
			friends.DELETE("/:id", RemoveFriend(db))                       // Remove friend
		}

		// Leaderboard routes
		leaderboard := v1.Group("/leaderboard")
		{
			leaderboard.GET("", GetLeaderboard(db))
		}
	}
}
