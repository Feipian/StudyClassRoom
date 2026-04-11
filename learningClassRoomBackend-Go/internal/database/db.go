package database

import (
	"fmt"
	"log"
	"os"

	"github.com/feipian/learning-classroom-backend/internal/models"
	"github.com/glebarez/sqlite"
	"gorm.io/gorm"
)

var DB *gorm.DB

// InitDB initializes the database connection and runs migrations
func InitDB() (*gorm.DB, error) {
	dbPath := os.Getenv("DB_PATH")
	if dbPath == "" {
		dbPath = "./cmd/server/classroom.db"
	}

	log.Printf("📂 Connecting to database at: %s", dbPath)

	// Connect to SQLite database
	db, err := gorm.Open(sqlite.Open(dbPath), &gorm.Config{})
	if err != nil {
		return nil, fmt.Errorf("failed to connect to database: %w", err)
	}

	// Auto migrate models
	log.Println("🔄 Running database migrations...")
	if err := db.AutoMigrate(&models.User{}, &models.Session{}, &models.FriendRequest{}, &models.Friendship{}, &models.Message{}); err != nil {
		return nil, fmt.Errorf("failed to run migrations: %w", err)
	}

	// ✅ Add from_user_name column if it doesn't exist (for SQLite compatibility)
	if !db.Migrator().HasColumn(&models.FriendRequest{}, "from_user_name") {
		log.Println("📝 Adding from_user_name column to friend_requests table...")
		if err := db.Migrator().AddColumn(&models.FriendRequest{}, "from_user_name"); err != nil {
			log.Printf("⚠️ Warning: Failed to add from_user_name column: %v", err)
		} else {
			log.Println("✅ from_user_name column added successfully")
		}
	} else {
		log.Println("✅ from_user_name column already exists")
	}

	log.Println("✅ Database initialized successfully")

	DB = db
	return db, nil
}

// GetDB returns the database instance
func GetDB() *gorm.DB {
	return DB
}
