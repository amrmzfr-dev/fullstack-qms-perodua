package handler

import (
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/job-service/internal/repository"
)

type TechnicianHandler struct {
	store *repository.Store
}

func NewTechnicianHandler(store *repository.Store) *TechnicianHandler {
	return &TechnicianHandler{store: store}
}

func (h *TechnicianHandler) List(c *gin.Context) {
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
	techs, err := h.store.ListTechnicians(c.Request.Context(), branchID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"technicians": techs})
}
