package handler

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/branch-service/internal/repository"
)

type Handler struct {
	store *repository.Store
}

func NewHandler(store *repository.Store) *Handler {
	return &Handler{store: store}
}

func (h *Handler) List(c *gin.Context) {
	branches, err := h.store.ListBranches(c.Request.Context())
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"branches": branches})
}

func (h *Handler) GetByID(c *gin.Context) {
	idStr := c.Param("id")
	id, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id", "code": "bad_request"})
		return
	}
	b, err := h.store.GetBranch(c.Request.Context(), id)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "branch not found", "code": "not_found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"branch": b})
}

func (h *Handler) ListCarModels(c *gin.Context) {
	models, err := h.store.ListCarModels(c.Request.Context())
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"car_models": models})
}

func RegisterRoutes(rg *gin.RouterGroup, h *Handler) {
	rg.GET("/", h.List)
	rg.GET("/:id", h.GetByID)
}

func RegisterCarModelRoutes(rg *gin.RouterGroup, h *Handler) {
	rg.GET("/", h.ListCarModels)
}
