package main

import (
	"database/sql"
	"log"
	"os"

	"github.com/gin-gonic/gin"
	_ "github.com/lib/pq"
	"github.com/neroki/perodua-qms/services/branch-service/internal/handler"
	"github.com/neroki/perodua-qms/services/branch-service/internal/repository"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8083"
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
	h := handler.NewHandler(store)

	r := gin.Default()
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "service": "branch-service"})
	})

	v1 := r.Group("/api/v1")
	branches := v1.Group("/branches")
	handler.RegisterRoutes(branches, h)
	carModels := v1.Group("/car-models")
	handler.RegisterCarModelRoutes(carModels, h)

	log.Printf("starting %s on :%s", "branch-service", port)
	if err := r.Run(":" + port); err != nil {
		log.Fatalf("server: %v", err)
	}
}
