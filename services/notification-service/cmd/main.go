package main

import (
	"log"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/neroki/perodua-qms/services/notification-service/internal/handler"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8082"
	}

	r := gin.Default()
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "service": "notification-service"})
	})

	v1 := r.Group("/api/v1")
	notifications := v1.Group("/notifications")
	handler.RegisterRoutes(notifications)

	log.Printf("starting %s on :%s", "notification-service", port)
	_ = r.Run(":" + port)
}
