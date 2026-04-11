package api

import (
	"net/http"

	"github.com/labstack/echo/v4"
	"gorm.io/gorm"
)

// GetDatabaseSchema returns the database schema info for all tables
func GetDatabaseSchema(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		schema := make(map[string]interface{})

		// Get all table names
		tables := make([]string, 0)
		result := db.Raw("SELECT name FROM sqlite_master WHERE type='table' ORDER BY name").Scan(&tables)
		if result.Error != nil {
			return c.JSON(http.StatusInternalServerError, map[string]string{"error": "Failed to query tables"})
		}

		schema["tables"] = tables

		// Get detailed column info for each table
		tableDetails := make(map[string]interface{})
		for _, table := range tables {
			var columns []map[string]interface{}
			result := db.Raw("PRAGMA table_info(" + table + ")").Scan(&columns)
			if result.Error == nil {
				tableDetails[table] = columns
			}
		}

		schema["table_details"] = tableDetails

		// Check specifically for friend_requests columns
		var friendRequestCols []map[string]interface{}
		db.Raw("PRAGMA table_info(friend_requests)").Scan(&friendRequestCols)
		schema["friend_requests_columns"] = friendRequestCols

		return c.JSON(http.StatusOK, map[string]interface{}{
			"status": "ok",
			"schema": schema,
		})
	}
}

// GetDatabaseStatus returns database initialization status
func GetDatabaseStatus(db *gorm.DB) echo.HandlerFunc {
	return func(c echo.Context) error {
		status := make(map[string]interface{})

		// Check if tables exist
		tables := []string{"users", "sessions", "messages", "friend_requests", "friendships"}
		tableStatus := make(map[string]bool)
		for _, table := range tables {
			exists := db.Migrator().HasTable(table)
			tableStatus[table] = exists
		}
		status["tables_exist"] = tableStatus

		// Check for from_user_name column
		hasFriendRequestTable := db.Migrator().HasTable("friend_requests")
		status["friend_requests_table_exists"] = hasFriendRequestTable

		if hasFriendRequestTable {
			hasFromUserNameCol := db.Migrator().HasColumn("friend_requests", "from_user_name")
			status["from_user_name_column_exists"] = hasFromUserNameCol

			// Get all columns for friend_requests
			var columnInfos []map[string]interface{}
			db.Raw("PRAGMA table_info(friend_requests)").Scan(&columnInfos)
			columnNames := make([]string, 0, len(columnInfos))
			for _, ci := range columnInfos {
				if name, ok := ci["name"].(string); ok {
					columnNames = append(columnNames, name)
				} else if name, ok := ci["Name"].(string); ok {
					columnNames = append(columnNames, name)
				}
			}
			status["friend_requests_columns"] = columnNames
		}

		return c.JSON(http.StatusOK, map[string]interface{}{
			"status": "ok",
			"data":   status,
		})
	}
}
