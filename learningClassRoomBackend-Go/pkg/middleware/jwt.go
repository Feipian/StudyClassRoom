package middleware

import (
	"log"
	"strings"

	"github.com/feipian/learning-classroom-backend/internal/auth"
	"github.com/feipian/learning-classroom-backend/internal/models"
	"github.com/labstack/echo/v4"
	"gorm.io/gorm"
)

// JWTMiddleware validates JWT tokens and checks if session still exists in database
func JWTMiddleware(db ...*gorm.DB) echo.MiddlewareFunc {
	return func(next echo.HandlerFunc) echo.HandlerFunc {
		return func(c echo.Context) error {
			authHeader := c.Request().Header.Get("Authorization")
			if authHeader == "" {
				log.Println("⚠️  No authorization header provided")
				return c.JSON(401, map[string]string{"error": "Unauthorized"})
			}

			// Extract token from "Bearer <token>"
			parts := strings.Split(authHeader, " ")
			if len(parts) != 2 || parts[0] != "Bearer" {
				log.Println("⚠️  Invalid authorization header format")
				return c.JSON(401, map[string]string{"error": "Invalid authorization header"})
			}

			token := parts[1]

			// Validate token (checks signature and expiration)
			claims, err := auth.ValidateToken(token)
			if err != nil {
				log.Printf("❌ Token validation failed: %v", err)
				return c.JSON(401, map[string]string{"error": "Invalid token"})
			}

			// ✅ NEW: Check if token still exists in database and is ACTIVE
			// This ensures logged-out tokens become invalid immediately
			if len(db) > 0 && db[0] != nil {
				var session models.Session
				result := db[0].Where("token = ?", token).First(&session)
				
				if result.Error != nil {
					// Token not found in database
					log.Printf("❌ Token not found in database: %s", claims.UserID)
					return c.JSON(401, map[string]string{"error": "Token has been invalidated"})
				}
				
				// Token found, verify it still belongs to the user
				if session.UserID != claims.UserID {
					log.Printf("❌ Token user mismatch: token claims %s but session belongs to %s", claims.UserID, session.UserID)
					return c.JSON(401, map[string]string{"error": "Invalid token"})
				}
				
				// Check if session is still ACTIVE (not logged out)
				if session.Status != "active" {
					log.Printf("❌ Session not active (status: %s): %s", session.Status, claims.UserID)
					return c.JSON(401, map[string]string{"error": "Session has been logged out"})
				}
			}

			// Store claims in context for use in handlers
			c.Set("user_id", claims.UserID)
			c.Set("username", claims.Username)
			c.Set("email", claims.Email)

			return next(c)
		}
	}
}
