package middleware

import (
	"log"
	"time"

	"github.com/labstack/echo/v4"
	"github.com/labstack/echo/v4/middleware"
)

// CORSMiddleware enables CORS
func CORSMiddleware() echo.MiddlewareFunc {
	return middleware.CORSWithConfig(middleware.CORSConfig{
		AllowOrigins: []string{"*"},
		AllowMethods: []string{echo.GET, echo.POST, echo.PUT, echo.DELETE, echo.OPTIONS, echo.PATCH},
		AllowHeaders: []string{echo.HeaderContentType, echo.HeaderAuthorization},
	})
}

// LoggingMiddleware logs HTTP requests
func LoggingMiddleware() echo.MiddlewareFunc {
	return func(next echo.HsandlerFunc) echo.HandlerFunc {
		return func(c echo.Context) error {
			start := time.Now()
			err := next(c)
			duration := time.Since(start)

			log.Printf("📝 [%s] %s - Status: %d - Duration: %v",
				c.Request().Method,
				c.Request().URL.Path,
				c.Response().Status,
				duration,
			)

			return err
		}
	}
}
