package main

import (
	"context"
	"encoding/json"
	"fmt"
	"log"
	"net/http"
	"os"
	"path/filepath"
	"sort"
	"sync"

	"github.com/feipian/learning-classroom-backend/internal/api"
	"github.com/feipian/learning-classroom-backend/internal/database"
	"github.com/feipian/learning-classroom-backend/internal/models"
	"github.com/feipian/learning-classroom-backend/pkg/middleware"
	"github.com/joho/godotenv"
	"github.com/labstack/echo/v4"

	"github.com/go-redis/redis/v8"
	"github.com/gorilla/websocket"
	"gorm.io/gorm"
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

	// Track all active WebSocket connections and their subscriptions
	userConnections   = make(map[string][]*websocket.Conn) // userID -> list of connections
	connectionMutex   = &sync.Mutex{}
	subscriptionMutex = &sync.Mutex{}
)

func handleConnections(db *gorm.DB) func(w http.ResponseWriter, r *http.Request) {
	return func(w http.ResponseWriter, r *http.Request) {
		ws, err := upgrader.Upgrade(w, r, nil)
		if err != nil {
			log.Printf("❌ WebSocket upgrade error: %v", err)
			return
		}
		log.Printf("✅ New WebSocket connection established connected from %s", r.RemoteAddr)
		defer ws.Close()

		// Track active subscriptions for this connection
		activeSubscriptions := make(map[string]*redis.PubSub)
		subscriptionMutex := &sync.Mutex{}

		// Listen from user messages and handle subscriptions/publications
		for {
			_, msg, err := ws.ReadMessage()
			if err != nil {
				log.Printf("❌ WebSocket read error: %v", err)
				break
			}
			log.Printf("📨 Received WebSocket message: %s", string(msg))

			// Parse the message
			var payload map[string]interface{}
			if err := json.Unmarshal(msg, &payload); err != nil {
				log.Printf("❌ Failed to parse WebSocket message: %v", err)
				continue
			}

			// Handle different message types
			action, ok := payload["action"].(string)
			if !ok {
				log.Printf("❌ Invalid message format: missing action")
				continue
			}
			log.Printf("🔍 WebSocket action: %s", action)

			switch action {
			case "subscribe":
				friendID, ok := payload["friend_id"].(string)
				if !ok {
					log.Printf("❌ Invalid subscribe payload: missing friend_id")
					continue
				}

				// We need to know the current user ID for this connection
				// For now, we'll require it to be sent, but ideally this should come from authentication
				currentUserID, ok := payload["current_user_id"].(string)
				if !ok {
					log.Printf("❌ Invalid subscribe payload: missing current_user_id")
					continue
				}
				connectionMutex.Lock()
				userConnections[currentUserID] = append(userConnections[currentUserID], ws)
				log.Printf("🔍 Subscription request from user %s to friend %s", currentUserID, friendID)
				connectionMutex.Unlock()

				userEventChannel := fmt.Sprintf("user_events_%s", currentUserID)
				subscriptionMutex.Lock()
				if _, exists := activeSubscriptions[userEventChannel]; !exists {
					log.Printf("🔔 Redis Subscribing to user event channel: %s", userEventChannel)
					userEventPubSub := rdb.Subscribe(ctx, userEventChannel)
					activeSubscriptions[userEventChannel] = userEventPubSub
					go func(ch string, ps *redis.PubSub, ws *websocket.Conn) {
						defer ps.Close()
						channel := ps.Channel()
						for msg := range channel {
							if err := ws.WriteMessage(websocket.TextMessage, []byte(msg.Payload)); err != nil {
								log.Printf("❌ WebSocket error sending user event channel %s: %v", ch, err)
								return
							}
						}
						log.Printf("🧹 User event channel listener closed for %s", ch)
					}(userEventChannel, userEventPubSub, ws)
				}
				subscriptionMutex.Unlock()

				// Create channel name (consistent ordering)
				users := []string{currentUserID, friendID}
				sort.Strings(users)
				channel := fmt.Sprintf("private_chat_%s_%s", users[0], users[1])

				subscriptionMutex.Lock()
				// Check if already subscribed
				if _, exists := activeSubscriptions[channel]; exists {
					log.Printf("⚠️ Already subscribed to channel: %s", channel)
					subscriptionMutex.Unlock()
					continue
				}

				// Subscribe to the channel
				log.Printf("🔔 Redis Subscribing to channel: %s", channel)
				pubsub := rdb.Subscribe(ctx, channel)
				log.Printf("✅ Subscribed to Redis channel: %s", channel)
				activeSubscriptions[channel] = pubsub
				subscriptionMutex.Unlock()

				// Start listening to this channel
				go func(ch string, ps *redis.PubSub, ws *websocket.Conn) {
					defer ps.Close()
					channel := ps.Channel()
					for msg := range channel {
						log.Printf("📩 Received message from channel %s: %s", ch, msg.Payload)
						if err := ws.WriteMessage(websocket.TextMessage, []byte(msg.Payload)); err != nil {
							log.Printf("❌ WebSocket error sending to channel %s: %v", ch, err)
							return
						}
					}
					log.Printf("🧹 Channel listener closed for %s", ch)
				}(channel, pubsub, ws)

				log.Printf("✅ Subscribed to channel: %s (users: %s <-> %s)", channel, currentUserID, friendID)

			case "unsubscribe":
				friendID, ok := payload["friend_id"].(string)
				if !ok {
					log.Printf("❌ Invalid unsubscribe payload: missing friend_id")
					continue
				}

				currentUserID, ok := payload["current_user_id"].(string)
				if !ok {
					log.Printf("❌ Invalid unsubscribe payload: missing current_user_id")
					continue
				}

				// Create channel name (consistent ordering)
				users := []string{currentUserID, friendID}
				sort.Strings(users)
				channel := fmt.Sprintf("private_chat_%s_%s", users[0], users[1])

				subscriptionMutex.Lock()
				if pubsub, exists := activeSubscriptions[channel]; exists {
					pubsub.Close()
					delete(activeSubscriptions, channel)
					log.Printf("✅ Unsubscribed from channel: %s", channel)
				} else {
					log.Printf("⚠️ Not subscribed to channel: %s", channel)
				}
				subscriptionMutex.Unlock()

			case "send_message":
				// Extract message data
				toUserID, ok1 := payload["to_user_id"].(string)
				content, ok2 := payload["content"].(string)
				fromUserID, ok3 := payload["from_user_id"].(string)

				if !ok1 || !ok2 || !ok3 {
					log.Printf("❌ Invalid send_message payload")
					continue
				}

				// Create message in database
				message := models.Message{
					FromUserID: fromUserID,
					ToUserID:   toUserID,
					Content:    content,
					IsRead:     false,
				}

				if result := db.Create(&message); result.Error != nil {
					log.Printf("❌ Failed to save WebSocket message: %v", result.Error)
					continue
				}

				log.Printf("💬 WebSocket message sent from %s to %s (ID: %s)", fromUserID, toUserID, message.ID)

				// Create channel name
				users := []string{fromUserID, toUserID}
				sort.Strings(users)
				channelName := fmt.Sprintf("private_chat_%s_%s", users[0], users[1])

				// Ensure sender is subscribed to their own conversation
				subscriptionMutex.Lock()
				if _, exists := activeSubscriptions[channelName]; !exists {
					log.Printf("🔔 Auto-subscribing sender to channel: %s", channelName)
					pubsub := rdb.Subscribe(ctx, channelName)
					activeSubscriptions[channelName] = pubsub

					go func(ch string, ps *redis.PubSub) {
						defer ps.Close()
						channel := ps.Channel()
						for msg := range channel {
							log.Printf("📩 Received message from channel %s: %s", ch, msg.Payload)
							if err := ws.WriteMessage(websocket.TextMessage, []byte(msg.Payload)); err != nil {
								log.Printf("❌ WebSocket error: %v", err)
								return
							}
						}
					}(channelName, pubsub)
				}
				subscriptionMutex.Unlock()

				// Publish the message
				messageJSON, _ := json.Marshal(map[string]interface{}{
					"type": "new_message",
					"message": map[string]interface{}{
						"id":           message.ID,
						"from_user_id": message.FromUserID,
						"to_user_id":   message.ToUserID,
						"content":      message.Content,
						"is_read":      message.IsRead,
						"created_at":   message.CreatedAt,
					},
				})
				if err := rdb.Publish(ctx, channelName, string(messageJSON)).Err(); err != nil {
					log.Printf("❌ Redis publish error: %v", err)
				}
				log.Printf("✅ Published message to channel: %s", channelName)

			default:
				log.Printf("⚠️ Unknown action: %s", action)
			}
		}

		// Clean up subscriptions when connection closes
		subscriptionMutex.Lock()
		for channel, pubsub := range activeSubscriptions {
			pubsub.Close()
			log.Printf("🧹 Cleaned up subscription for channel: %s", channel)
		}
		subscriptionMutex.Unlock()
	}
}

func main() {
	// Find the project root and load .env from there
	// Try multiple possible locations for .env
	envPaths := []string{
		".env",       // Current directory
		"../.env",    // Parent directory
		"../../.env", // Two levels up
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
	if redisAddr == "" {
		redisAddr = "localhost:6379"
	}

	rdb = redis.NewClient(&redis.Options{Addr: redisAddr})

	// Verify Redis connection
	if err := rdb.Ping(ctx).Err(); err != nil {
		log.Fatalf("❌ Failed to connect to Redis at %s: %v", redisAddr, err)
	}
	log.Printf("✅ Connected to Redis at %s", redisAddr)

	api.SetUserEventPublisher(func(userID string, payload map[string]interface{}) error {
		channelName := fmt.Sprintf("user_events_%s", userID)
		payloadBytes, err := json.Marshal(payload)
		if err != nil {
			return err
		}
		return rdb.Publish(ctx, channelName, string(payloadBytes)).Err()
	})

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
	wsHandler := handleConnections(db)
	e.GET("/ws", func(c echo.Context) error {
		wsHandler(c.Response().Writer, c.Request())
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
