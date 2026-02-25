package middleware

import (
	"log"
	"strings"

	"github.com/feipian/learning-classroom-backend/internal/auth"
	"github.com/labstack/echo/v4"
)

// JWTMiddleware validates JWT tokens
func JWTMiddleware() echo.MiddlewareFunc {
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

			// Validate token
			claims, err := auth.ValidateToken(token)
			if err != nil {
				log.Printf("❌ Token validation failed: %v", err)
				return c.JSON(401, map[string]string{"error": "Invalid token"})
			}

			// Store claims in context for use in handlers
			c.Set("user_id", claims.UserID)
			c.Set("username", claims.Username)
			c.Set("email", claims.Email)

			return next(c)
		}
	}
}
