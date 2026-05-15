package handler

import (
	"errors"
	"net/http"

	"github.com/gin-gonic/gin"
	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/job-service/internal/model"
	"github.com/neroki/perodua-qms/services/job-service/internal/repository"
)

type JobHandler struct {
	store *repository.Store
}

func NewJobHandler(store *repository.Store) *JobHandler {
	return &JobHandler{store: store}
}

type createJobBody struct {
	BookingID      *string `json:"booking_id"`
	BranchID       string  `json:"branch_id" binding:"required"`
	CarPlate       string  `json:"car_plate" binding:"required"`
	ServiceType    string  `json:"service_type" binding:"required"`
	BayID          *string `json:"bay_id"`
	TechnicianID   *string `json:"technician_id"`
}

func (h *JobHandler) Create(c *gin.Context) {
	var body createJobBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	branchID, err := uuid.Parse(body.BranchID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid branch_id", "code": "bad_request"})
		return
	}
	var bookingID *uuid.UUID
	if body.BookingID != nil && *body.BookingID != "" {
		bid, perr := uuid.Parse(*body.BookingID)
		if perr != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid booking_id", "code": "bad_request"})
			return
		}
		bookingID = &bid
	}
	var bayID *uuid.UUID
	var techID *uuid.UUID
	if body.BayID != nil && *body.BayID != "" {
		b, perr := uuid.Parse(*body.BayID)
		if perr != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid bay_id", "code": "bad_request"})
			return
		}
		bayID = &b
	}
	if body.TechnicianID != nil && *body.TechnicianID != "" {
		t, perr := uuid.Parse(*body.TechnicianID)
		if perr != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid technician_id", "code": "bad_request"})
			return
		}
		techID = &t
	}
	if (bayID != nil) != (techID != nil) {
		c.JSON(http.StatusBadRequest, gin.H{"error": "bay_id and technician_id must both be set or both omitted", "code": "bad_request"})
		return
	}

	job, err := h.store.CreateJob(c.Request.Context(), branchID, bookingID, bayID, techID, body.CarPlate, body.ServiceType)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "booking not found for branch", "code": "not_found"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusCreated, gin.H{"job": job})
}

func (h *JobHandler) List(c *gin.Context) {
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
	var status *model.JobStatus
	if s := c.Query("status"); s != "" {
		st := model.JobStatus(s)
		status = &st
	}
	var techID *uuid.UUID
	if t := c.Query("technician_id"); t != "" {
		id, perr := uuid.Parse(t)
		if perr != nil {
			c.JSON(http.StatusBadRequest, gin.H{"error": "invalid technician_id", "code": "bad_request"})
			return
		}
		techID = &id
	}
	jobs, err := h.store.ListJobs(c.Request.Context(), branchID, status, techID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"jobs": jobs})
}

func (h *JobHandler) ListUnassigned(c *gin.Context) {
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
	jobs, err := h.store.ListUnassignedJobs(c.Request.Context(), branchID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"jobs": jobs})
}

func (h *JobHandler) MyJob(c *gin.Context) {
	techStr := c.Query("technician_id")
	if techStr == "" {
		c.JSON(http.StatusBadRequest, gin.H{"error": "technician_id required", "code": "bad_request"})
		return
	}
	techID, err := uuid.Parse(techStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid technician_id", "code": "bad_request"})
		return
	}
	job, err := h.store.GetActiveJobForTechnician(c.Request.Context(), techID)
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"job": job})
}

type assignBody struct {
	BayID          string `json:"bay_id" binding:"required"`
	TechnicianID   string `json:"technician_id" binding:"required"`
}

func (h *JobHandler) Assign(c *gin.Context) {
	idStr := c.Param("id")
	jobID, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id", "code": "bad_request"})
		return
	}
	var body assignBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	bayID, err := uuid.Parse(body.BayID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid bay_id", "code": "bad_request"})
		return
	}
	techID, err := uuid.Parse(body.TechnicianID)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid technician_id", "code": "bad_request"})
		return
	}
	job, err := h.store.AssignJob(c.Request.Context(), jobID, bayID, techID)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "job or technician/bay not found", "code": "not_found"})
		return
	}
	if errors.Is(err, repository.ErrConflict) {
		c.JSON(http.StatusConflict, gin.H{"error": "job not pending or bay busy", "code": "conflict"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"job": job})
}

type statusBody struct {
	Status string  `json:"status" binding:"required"`
	Notes  *string `json:"notes"`
}

func (h *JobHandler) UpdateStatus(c *gin.Context) {
	idStr := c.Param("id")
	jobID, err := uuid.Parse(idStr)
	if err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid id", "code": "bad_request"})
		return
	}
	var body statusBody
	if err := c.ShouldBindJSON(&body); err != nil {
		c.JSON(http.StatusBadRequest, gin.H{"error": err.Error(), "code": "bad_request"})
		return
	}
	next := model.JobStatus(body.Status)
	job, err := h.store.UpdateJobStatus(c.Request.Context(), jobID, next, body.Notes)
	if errors.Is(err, repository.ErrNotFound) {
		c.JSON(http.StatusNotFound, gin.H{"error": "job not found", "code": "not_found"})
		return
	}
	if errors.Is(err, repository.ErrInvalidTransition) {
		c.JSON(http.StatusBadRequest, gin.H{"error": "invalid status transition", "code": "bad_request"})
		return
	}
	if err != nil {
		c.JSON(http.StatusInternalServerError, gin.H{"error": err.Error(), "code": "internal"})
		return
	}
	c.JSON(http.StatusOK, gin.H{"job": job})
}
