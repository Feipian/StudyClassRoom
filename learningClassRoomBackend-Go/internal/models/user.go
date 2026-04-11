package models

import (
	"time"

	"github.com/google/uuid"
	"gorm.io/gorm"
)

// User represents a user in the system
type User struct {
	ID                   string     `gorm:"primaryKey" json:"id"`
	Username             string     `gorm:"uniqueIndex" json:"username"`
	Email                string     `gorm:"uniqueIndex" json:"email"`
	PasswordHash         string     `json:"-"` // Never expose password hash in JSON
	Points               int        `json:"points" gorm:"default:0"`
	Sessions             int        `json:"sessions" gorm:"default:0"`
	StudyStreak          int        `json:"study_streak" gorm:"default:0"`
	PerfectFocusSessions int        `json:"perfect_focus_sessions" gorm:"default:0"`
	LastPlayed           *time.Time `json:"last_played"`
	JoinedDate           time.Time  `json:"joined_date"`
	CreatedAt            time.Time  `json:"created_at"`
	UpdatedAt            time.Time  `json:"updated_at"`
}

// BeforeCreate generates UUID for new users
func (u *User) BeforeCreate(tx *gorm.DB) error {
	if u.ID == "" {
		u.ID = uuid.New().String()
	}
	return nil
}

// UserRegisterRequest is the request body for user registration
type UserRegisterRequest struct {
	Username string `json:"username" binding:"required,min=3"`
	Email    string `json:"email" binding:"required,email"`
	Password string `json:"password" binding:"required,min=6"`
}

// UserLoginRequest is the request body for user login
type UserLoginRequest struct {
	Username string `json:"username" binding:"required"`
	Password string `json:"password" binding:"required"`
}

// UserLoginResponse is the response after successful login
type UserLoginResponse struct {
	Token string `json:"token"`
	User  *User  `json:"user"`
}

// UserUpdateRequest is the request body for updating user profile
type UserUpdateRequest struct {
	Email    string `json:"email" binding:"omitempty,email"`
	Points   int    `json:"points" binding:"omitempty,min=0"`
	Sessions int    `json:"sessions" binding:"omitempty,min=0"`
}

// UserStatsRequest is the request body for updating user stats
type UserStatsRequest struct {
	Points               int `json:"points" binding:"omitempty,min=0"`
	Sessions             int `json:"sessions" binding:"omitempty,min=0"`
	StudyStreak          int `json:"study_streak" binding:"omitempty,min=0"`
	PerfectFocusSessions int `json:"perfect_focus_sessions" binding:"omitempty,min=0"`
}

// Session represents an active user session
type Session struct {
	Token     string    `gorm:"primaryKey" json:"token"` // JWT token as primary key (already unique)
	UserID    string    `gorm:"index" json:"user_id"`
	Status    string    `gorm:"default:'active'" json:"status"` // active or logged_out
	ExpiresAt time.Time `json:"expires_at"`
	CreatedAt time.Time `json:"created_at"`
}

// BeforeCreate sets the creation time for new sessions
func (s *Session) BeforeCreate(tx *gorm.DB) error {
	if s.CreatedAt.IsZero() {
		s.CreatedAt = time.Now()
	}
	return nil
}

// Message represents a private message between two users
type Message struct {
	ID         string     `gorm:"primaryKey" json:"id"`
	FromUserID string     `gorm:"index" json:"from_user_id"`
	ToUserID   string     `gorm:"index" json:"to_user_id"`
	Content    string     `json:"content"`
	IsRead     bool       `gorm:"default:false" json:"is_read"`
	ReadAt     *time.Time `json:"read_at"`
	CreatedAt  time.Time  `json:"created_at"`
}

// BeforeCreate generates UUID for new messages
func (m *Message) BeforeCreate(tx *gorm.DB) error {
	if m.ID == "" {
		m.ID = uuid.New().String()
	}
	if m.CreatedAt.IsZero() {
		m.CreatedAt = time.Now()
	}
	return nil
}

type FriendRequest struct {
	ID           string    `gorm:"primaryKey" json:"id"`
	FromUserID   string    `gorm:"column:from_user_id;index" json:"from_user_id"`
	ToUserID     string    `gorm:"column:to_user_id;index" json:"to_user_id"`
	FromUserName string    `gorm:"column:from_user_name;type:varchar(255)" json:"from_user_name"` // ✅ Added type specification
	Status       string    `gorm:"default:pending" json:"status"`                                 // pending, accepted, declined
	CreatedAt    time.Time `json:"created_at"`
	UpdatedAt    time.Time `json:"updated_at"`
	FromUser     *User     `gorm:"foreignKey:FromUserID" json:"from_user"`                        // ✅ Relationship to User who sent request
}

// BeforeCreate generates UUID for new friend requests
func (fr *FriendRequest) BeforeCreate(tx *gorm.DB) error {
	if fr.ID == "" {
		fr.ID = uuid.New().String()
	}
	return nil
}

// Friendship represents an accepted friendship between two users
type Friendship struct {
	ID        string    `gorm:"primaryKey" json:"id"`
	UserID1   string    `gorm:"column:user_id_1;index:,composite:friend_pair" json:"user_id_1"`
	UserID2   string    `gorm:"column:user_id_2;index:,composite:friend_pair" json:"user_id_2"`
	CreatedAt time.Time `json:"created_at"`
}

// BeforeCreate generates UUID for new friendships
func (f *Friendship) BeforeCreate(tx *gorm.DB) error {
	if f.ID == "" {
		f.ID = uuid.New().String()
	}
	// Ensure consistent ordering for bidirectional friendship
	if f.UserID1 > f.UserID2 {
		f.UserID1, f.UserID2 = f.UserID2, f.UserID1
	}
	return nil
}
