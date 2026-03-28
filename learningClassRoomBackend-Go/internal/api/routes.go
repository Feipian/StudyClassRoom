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
		//check can connect to api
		v1.GET("/health", func(c echo.Context) error {
			return c.JSON(200, map[string]string{"status": "ok"})
		})
		// Authentication routes
		auth := v1.Group("/auth")
		{
			auth.POST("/register", RegisterUser(db))
			auth.POST("/login", LoginUser(db))
		}

		// Logout requires JWT token - create protected auth group
		authProtected := v1.Group("/auth")
		authProtected.Use(middleware.JWTMiddleware(db))
		{
			authProtected.POST("/logout", LogoutUser(db))
		}

		// User routes (requires JWT)
		users := v1.Group("/users")
		users.Use(middleware.JWTMiddleware(db))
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
		friends.Use(middleware.JWTMiddleware(db))
		{
			friends.GET("", GetUserFriends(db))                            // List current user's friends
			friends.GET("/requests", GetFriendRequests(db))                // List friend requests
			friends.POST("/request", SendFriendRequest(db))                // Send friend request
			friends.POST("/request/:id/accept", AcceptFriendRequest(db))   // Accept request
			friends.POST("/request/:id/decline", DeclineFriendRequest(db)) // Decline request
			friends.POST("/check", CheckFriendship(db))                 // Check if two users are friends
			friends.DELETE("/:id", RemoveFriend(db))                       // Remove friend
		}

		// Leaderboard routes
		leaderboard := v1.Group("/leaderboard")
		{
			leaderboard.GET("", GetLeaderboard(db))
		}

		// Chat/Message routes (requires JWT)
		chat := v1.Group("/chat")
		chat.Use(middleware.JWTMiddleware(db))
		{
			chat.POST("/send", SendMessage(db))                         // Send a message
			chat.GET("/messages/:user_id", GetMessages(db))             // Get chat history with user
			chat.GET("/conversations", GetConversations(db))            // Get list of conversations
			chat.PUT("/messages/:user_id/read", MarkMessagesAsRead(db)) // Mark messages as read
			chat.GET("/unread", GetUnreadCount(db))                     // Get unread message count
		}

		// Maintenance routes (no auth required - can be called manually)
		v1.POST("/maintenance/cleanup-sessions", CleanupExpiredSessions(db))
		v1.POST("/maintenance/force-cleanup", ForceCleanupAllSessions(db))

		// Debug routes (no auth required - for testing)
		debug := v1.Group("/debug")
		{
			debug.GET("/schema", GetDatabaseSchema(db)) // Get complete database schema
			debug.GET("/status", GetDatabaseStatus(db)) // Get database initialization status
		}
	}
}
