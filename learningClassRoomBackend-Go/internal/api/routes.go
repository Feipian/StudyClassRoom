package api

import (
	"github.com/labstack/echo/v4"
	"gorm.io/gorm"
)

// SetupRoutes configures all API routes
func SetupRoutes(e *echo.Echo, db *gorm.DB) {
	// API v1 routes
	api := e.Group("/api")
	{
		// Authentication routes (no auth required)
		auth := api.Group("/auth")
		{
			auth.POST("/register", RegisterUser(db))
			auth.POST("/login", LoginUser(db))
		}

		// User routes
		users := api.Group("/users")
		{
			users.GET("/:id", GetUser(db))
			users.PUT("/:id", UpdateUser(db))
			users.DELETE("/:id", DeleteUser(db))
			users.POST("/:id/stats", UpdateUserStats(db))
			users.GET("/:id/stats", GetUserStats(db))
		}

		// Leaderboard routes
		leaderboard := api.Group("/leaderboard")
		{
			leaderboard.GET("", GetLeaderboard(db))
		}
	}
}
