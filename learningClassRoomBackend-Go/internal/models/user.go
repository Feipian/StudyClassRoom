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
	ID        string    `gorm:"primaryKey" json:"id"`
	UserID    string    `gorm:"index" json:"user_id"`
	Token     string    `gorm:"uniqueIndex" json:"token"`
	ExpiresAt time.Time `json:"expires_at"`
	CreatedAt time.Time `json:"created_at"`
}

// BeforeCreate generates UUID for new sessions
func (s *Session) BeforeCreate(tx *gorm.DB) error {
	if s.ID == "" {
		s.ID = uuid.New().String()
	}
	if s.CreatedAt.IsZero() {
		s.CreatedAt = time.Now()
	}
	return nil
}
