package main

import (
	"database/sql"
	"log"
	"os"

	"github.com/gin-gonic/gin"
	_ "github.com/lib/pq"
	"github.com/neroki/perodua-qms/services/job-service/internal/handler"
	"github.com/neroki/perodua-qms/services/job-service/internal/repository"
)

func main() {
	port := os.Getenv("PORT")
	if port == "" {
		port = "8085"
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
	jh := handler.NewJobHandler(store)
	bh := handler.NewBayHandler(store)
	th := handler.NewTechnicianHandler(store)

	r := gin.Default()
	r.GET("/health", func(c *gin.Context) {
		c.JSON(200, gin.H{"status": "ok", "service": "job-service"})
	})

	v1 := r.Group("/api/v1")

	bays := v1.Group("/bays")
	bays.Use(handler.ValidatePCircleToken)
	bays.GET("", bh.List)

	technicians := v1.Group("/technicians")
	technicians.Use(handler.ValidatePCircleToken)
	technicians.GET("", th.List)

	jobs := v1.Group("/jobs")
	jobs.Use(handler.ValidatePCircleToken)
	jobs.GET("/unassigned", jh.ListUnassigned)
	jobs.GET("/my", jh.MyJob)
	jobs.POST("", jh.Create)
	jobs.GET("", jh.List)
	jobs.PUT("/:id/assign", jh.Assign)
	jobs.PUT("/:id/status", jh.UpdateStatus)

	log.Printf("starting job-service on :%s", port)
	if err := r.Run(":" + port); err != nil {
		log.Fatalf("server: %v", err)
	}
}
