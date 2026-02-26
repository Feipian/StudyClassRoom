package main

import (
	"fmt"
	"log"
	"os"
	"path/filepath"

	"github.com/feipian/learning-classroom-backend/internal/api"
	"github.com/feipian/learning-classroom-backend/internal/database"
	"github.com/feipian/learning-classroom-backend/pkg/middleware"
	"github.com/joho/godotenv"
	"github.com/labstack/echo/v4"
)

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

func main() {
	// Find the project root and load .env from there
	// Try multiple possible locations for .env
	envPaths := []string{
		".env",                                    // Current directory
		"../.env",                                 // Parent directory
		"../../.env",                              // Two levels up
	}

	// Get the directory of the current executable
	ex, err := os.Executable()
	if err == nil {
		exePath := filepath.Dir(ex)
		envPaths = append(envPaths, filepath.Join(exePath, ".env"))
		envPaths = append(envPaths, filepath.Join(filepath.Dir(exePath), ".env"))
	}

	// Try to load .env from any of the paths
	var envLoaded bool
	for _, envPath := range envPaths {
		if err := godotenv.Load(envPath); err == nil {
			log.Printf("✅ .env file loaded from: %s", envPath)
			envLoaded = true
			break
		}
	}

	if !envLoaded {
		log.Println("⚠️  Could not find .env file, relying on system environment variables")
	}

	// Debug: Check if JWT_SECRET is loaded
	jwtSecret := os.Getenv("JWT_SECRET")
	log.Printf("🔍 DEBUG: JWT_SECRET loaded = '%s' (length=%d)", jwtSecret, len(jwtSecret))

	if jwtSecret == "" {
		log.Println("❌ ERROR: JWT_SECRET is EMPTY!")
		log.Println("📋 Checking environment...")
		log.Printf("   PATH=%v\n", os.Getenv("PATH")[:50])
		log.Println("📋 Please set JWT_SECRET environment variable or ensure .env file is present")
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
