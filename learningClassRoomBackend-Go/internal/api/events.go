package api

import "fmt"

var userEventPublisher func(userID string, payload map[string]interface{}) error

// SetUserEventPublisher configures how user-scoped events are published (e.g., via Redis Pub/Sub).
func SetUserEventPublisher(publisher func(userID string, payload map[string]interface{}) error) {
	userEventPublisher = publisher
}

// PublishUserEvent publishes an event to a single user's event stream.
func PublishUserEvent(userID string, payload map[string]interface{}) error {
	if userEventPublisher == nil {
		return nil
	}
	if userID == "" {
		return fmt.Errorf("userID is required")
	}
	return userEventPublisher(userID, payload)
}
