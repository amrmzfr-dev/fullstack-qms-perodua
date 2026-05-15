package handler

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/queue-service/internal/model"
	"github.com/neroki/perodua-qms/services/queue-service/internal/repository"
)

type QueueHandler struct {
	store *repository.Store
}

func NewQueueHandler(store *repository.Store) *QueueHandler {
	return &QueueHandler{store: store}
}

// ValidatePCircleToken is a placeholder middleware for staff-only routes.
func ValidatePCircleToken(c *gin.Context) {
	auth := c.GetHeader("Authorization")
	if auth == "" {
		c.AbortWithStatusJSON(http.StatusUnauthorized, gin.H{"error": "missing bearer token", "code": "unauthorized"})
		return
	}
	c.Next()
}

type walkInBody struct {
	BranchID    string `json:"branch_id"`
	ServiceType string `json:"service_type"`
}

type checkInBody struct {
	BookingID   string `json:"booking_id"`
	DeviceToken string `json:"device_token"`
}

type callNextBody struct {
	BranchID string `json:"branch_id"`
	BayID    string `json:"bay_id"`
}

func (h *QueueHandler) WalkInRegister(c *gin.Context) {
	var body walkInBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	branchID, err := uuid.Parse(body.BranchID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid branch_id", "code": "bad_request"})
		return
	}
	svc := model.ServiceType(body.ServiceType)
	ticket, err := h.store.WalkInRegister(c.Request.Context(), branchID, svc)
	if errors.Is(err, repository.ErrCapacityFull) {
		c.JSON(http.StatusConflict, gin.H{"error": "branch at capacity", "code": "capacity_full"})
		return
	}
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "branch not found", "code": "not_found"})
		return
	}
	if errors.Is(err, repository.ErrInvalidInput) {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid service_type", "code": "bad_request"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusCreated, gin.H{"ticket": ticket})
}

func (h *QueueHandler) CheckIn(c *gin.Context) {
	var body checkInBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	bid, err := uuid.Parse(body.BookingID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid booking_id", "code": "bad_request"})
		return
	}
	ticket, err := h.store.CheckIn(c.Request.Context(), bid, body.DeviceToken)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "booking not found", "code": "not_found"})
		return
	}
	if errors.Is(err, repository.ErrInvalidInput) {
		c.JSON(http.StatusBadRequest, gin.H{"error": "cannot check in", "code": "bad_request"})
		return
	}
	if errors.Is(err, repository.ErrCapacityFull) {
		c.JSON(http.StatusConflict, gin.H{"error": "branch at capacity", "code": "capacity_full"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"ticket": ticket})
}

func (h *QueueHandler) GetStatus(c *gin.Context) {
	idStr := c.Param("ticket_id")
	tid, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid ticket id", "code": "bad_request"})
		return
	}
	ticket, err := h.store.GetTicketWithPosition(c.Request.Context(), tid)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "ticket not found", "code": "not_found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"ticket": ticket})
}

func (h *QueueHandler) ListActive(c *gin.Context) {
	branchStr := c.Query("branch_id")
	if branchStr == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "branch_id required", "code": "bad_request"})
		return
	}
	branchID, err := uuid.Parse(branchStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid branch_id", "code": "bad_request"})
		return
	}
	tickets, err := h.store.ListActiveByBranch(c.Request.Context(), branchID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"tickets": tickets})
}

func (h *QueueHandler) CallNext(c *gin.Context) {
	var body callNextBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	branchID, err := uuid.Parse(body.BranchID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid branch_id", "code": "bad_request"})
		return
	}
	bayID, err := uuid.Parse(body.BayID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid bay_id", "code": "bad_request"})
		return
	}
	ticket, err := h.store.CallNext(c.Request.Context(), branchID, bayID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	if ticket == nil {
		c.Status(http.StatusNoContent)
		return
	}
	c.JSON(http.StatusOK, gin.H{"ticket": ticket})
}

func RegisterPublicQueueRoutes(rg *gin.RouterGroup, h *QueueHandler) {
	rg.POST("/register", h.WalkInRegister)
	rg.POST("/checkin", h.CheckIn)
	rg.GET("/status/:ticket_id", h.GetStatus)
}

func RegisterStaffQueueRoutes(rg *gin.RouterGroup, h *QueueHandler) {
	rg.Use(ValidatePCircleToken)
	rg.GET("/active", h.ListActive)
	rg.POST("/call-next", h.CallNext)
}
