package main

import (
	"database/sql"
	"log"
	"os"

	"github.com/gin-gonic/gin"
	_ "github.com/lib/pq"
	"github.com/neroki/perodua-qms/services/queue-service/internal/handler"
	"github.com/neroki/perodua-qms/services/queue-service/internal/repository"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8081"
	}

	dbURL := os.Getenv("DATABASE_URL")
	if dbURL == "" {
		log.Fatal("DATABASE_URL is required")
	}
	db, err := sql.Open("postgres", dbURL)
	if err != nil {
		log.Fatalf("open db: %v", err)
	}
	if err := db.Ping(); err != nil {
		log.Fatalf("ping db: %v", err)
	}

	store := repository.NewStore(db)
	qh := handler.NewQueueHandler(store)
	bh := handler.NewBookingHandler(store)

	r := gin.Default()
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "service": "queue-service"})
	})

	v1 := r.Group("/api/v1")
	queue := v1.Group("/queue")
	handler.RegisterPublicQueueRoutes(queue, qh)
	handler.RegisterStaffQueueRoutes(queue, qh)

	bookings := v1.Group("/bookings")
	handler.RegisterBookingRoutes(bookings, bh)

	log.Printf("starting %s on :%s", "queue-service", port)
	if err := r.Run(":" + port); err != nil {
		log.Fatalf("server: %v", err)
	}
}
