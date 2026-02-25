package main

import (
	"fmt"
	"log"
	"os"

	"github.com/feipian/learning-classroom-backend/internal/api"
	"github.com/feipian/learning-classroom-backend/internal/database"
	"github.com/feipian/learning-classroom-backend/pkg/middleware"
	"github.com/joho/godotenv"
	"github.com/labstack/echo/v4"
)

func main() {
	// Load environment variables
	if err := godotenv.Load(); err != nil {
		log.Println("⚠️  No .env file found, using environment variables")
	}

	// Initialize database
	db, err := database.InitDB()
	if err != nil {
		log.Fatalf("❌ Failed to initialize database: %v", err)
	}

	// Setup Echo router
	e := echo.New()

	// Add middleware
	e.Use(middleware.CORSMiddleware())
	e.Use(middleware.LoggingMiddleware())

	// Health check
	e.GET("/health", func(c echo.Context) error {
		return c.JSON(200, map[string]string{"status": "ok"})
	})

	// Initialize API routes
	api.SetupRoutes(e, db)

	// Start server
	port := os.Getenv("PORT")
	if port == "" {
		port = "8080"
	}

	fmt.Printf("🚀 Starting Learning Classroom Backend on port %s\n", port)
	if err := e.Start(":" + port); err != nil {
		log.Fatalf("❌ Failed to start server: %v", err)
	}
}
