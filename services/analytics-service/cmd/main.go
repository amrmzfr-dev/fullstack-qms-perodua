package main

import (
	"log"
	"os"

	"github.com/gin-gonic/gin"
	"github.com/neroki/perodua-qms/services/analytics-service/internal/handler"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8084"
	}

	r := gin.Default()
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "service": "analytics-service"})
	})

	v1 := r.Group("/api/v1")
	analytics := v1.Group("/analytics")
	handler.RegisterRoutes(analytics)

	log.Printf("starting %s on :%s", "analytics-service", port)
	_ = r.Run(":" + port)
}
