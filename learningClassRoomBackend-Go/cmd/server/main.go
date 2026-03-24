package main

import (
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"context"

	"github.com/feipian/learning-classroom-backend/internal/api"
	"github.com/feipian/learning-classroom-backend/internal/database"
	"github.com/feipian/learning-classroom-backend/pkg/middleware"
	"github.com/joho/godotenv"
	"github.com/labstack/echo/v4"

	"github.com/go-redis/redis/v8"
	"github.com/gorilla/websocket"
)

func min(a, b int) int {
	if a < b {
		return a
	}
	return b
}

var (
	ctx      = context.Background()
	upgrader = websocket.Upgrader{CheckOrigin: func(r *http.Request) bool { return true }}
	rdb      *redis.Client
)


func handleConnections(w http.ResponseWriter, r *http.Request) {
	ws, err := upgrader.Upgrade(w, r, nil)
	if err != nil {
		log.Printf("❌ WebSocket upgrade error: %v", err)
		return
	}
	log.Printf("✅ New WebSocket connection established connected from %s", r.RemoteAddr)
	defer ws.Close()

	// Subscribe to a Redis channel called "private_chat"
	pubsub := rdb.Subscribe(ctx, "private_chat")
	ch := pubsub.Channel()

	// Listen from the Redis channel and send to users
	go func() {
		for msg := range ch {
			log.Printf("📩 Received message from Redis channel: %s", msg.Payload)
			if err := ws.WriteMessage(websocket.TextMessage, []byte(msg.Payload)); err != nil {
				log.Printf("❌ WebSocket error: %v", err)
				return
			}
		}
	}()

	// Listen from user messages and publish to Redis
	for {
		_, msg, err := ws.ReadMessage()
		if err != nil {
			log.Printf("❌ WebSocket read error: %v", err)
			break
		}
		log.Printf("📨 Received WebSocket message: %s", string(msg))
		// Publish the message to the Redis channel
		if err := rdb.Publish(ctx, "private_chat", string(msg)).Err(); err != nil {
			log.Printf("❌ Redis publish error: %v", err)
		}
	}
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

	// 1. Connect to Redis (Address comes from Docker environment)
	redisAddr := os.Getenv("REDIS_ADDR")
	if redisAddr == "" { redisAddr = "localhost:6379" }
	
	rdb = redis.NewClient(&redis.Options{Addr: redisAddr})

	// 2. Define the Chat Route
	// http.HandleFunc("/ws", handleConnections)

	// fmt.Println("Chat server started on :8080")
	// log.Fatal(http.ListenAndServe(":8080", nil))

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
	log.Printf("✅ Database initialized: %v", db != nil)
	if err != nil {
		log.Fatalf("❌ Failed to initialize database: %v", err)
	}

	// Setup Echo router
	e := echo.New()
	log.Printf("✅ Echo router initialized")
	// Add middleware
	e.Use(middleware.CORSMiddleware())
	e.Use(middleware.LoggingMiddleware())

	// connect to websocket
	e.GET("/ws", func(c echo.Context) error {
        handleConnections(c.Response().Writer, c.Request())
        return nil
    })
	// Health check
	e.GET("/health", func(c echo.Context) error {
		return c.JSON(200, map[string]string{"status": "ok"})
	})
	// Example in Gin - if this is missing, you get a 404
	e.POST("/", func(c echo.Context) error {
		return c.JSON(200, map[string]string{"message": "success"})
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
