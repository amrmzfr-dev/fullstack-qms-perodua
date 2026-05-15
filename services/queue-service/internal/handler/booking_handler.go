package handler

import (
	"errors"
	"net/http"
	"time"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/queue-service/internal/model"
	"github.com/neroki/perodua-qms/services/queue-service/internal/repository"
)

type BookingHandler struct {
	store *repository.Store
}

func NewBookingHandler(store *repository.Store) *BookingHandler {
	return &BookingHandler{store: store}
}

type createBookingBody struct {
	BranchID       string `json:"branch_id"`
	CarModelID     string `json:"car_model_id"`
	ServiceType    string `json:"service_type"`
	ScheduledDate  string `json:"scheduled_date"`
	DeviceToken    string `json:"device_token"`
}

type cancelBookingBody struct {
	DeviceToken string `json:"device_token"`
}

func (h *BookingHandler) Create(c *gin.Context) {
	var body createBookingBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	branchID, err := uuid.Parse(body.BranchID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid branch_id", "code": "bad_request"})
		return
	}
	carID, err := uuid.Parse(body.CarModelID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid car_model_id", "code": "bad_request"})
		return
	}
	sched, err := time.Parse("2006-01-02", body.ScheduledDate)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid scheduled_date", "code": "bad_request"})
		return
	}
	svc := model.ServiceType(body.ServiceType)
	b, err := h.store.CreateBooking(c.Request.Context(), branchID, carID, svc, sched, body.DeviceToken)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusCreated, gin.H{"booking": b})
}

func (h *BookingHandler) Today(c *gin.Context) {
	token := c.Query("device_token")
	if token == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "device_token required", "code": "bad_request"})
		return
	}
	b, err := h.store.GetTodayBooking(c.Request.Context(), token)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "no booking today", "code": "not_found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"booking": b})
}

func (h *BookingHandler) Cancel(c *gin.Context) {
	idStr := c.Param("id")
	bid, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id", "code": "bad_request"})
		return
	}
	var body cancelBookingBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	err = h.store.CancelBooking(c.Request.Context(), bid, body.DeviceToken)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "booking not found", "code": "not_found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.Status(http.StatusNoContent)
}

func RegisterBookingRoutes(rg *gin.RouterGroup, h *BookingHandler) {
	rg.POST("", h.Create)
	rg.GET("/today", h.Today)
	rg.DELETE("/:id", h.Cancel)
}
