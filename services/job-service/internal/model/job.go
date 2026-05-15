package model

import (
	"time"

	"github.com/google/uuid"
)

type JobStatus string

const (
	JobStatusPending       JobStatus = "pending"
	JobStatusAssigned      JobStatus = "assigned"
	JobStatusInProgress    JobStatus = "in_progress"
	JobStatusWaitingParts  JobStatus = "waiting_parts"
	JobStatusQC            JobStatus = "qc"
	JobStatusDone          JobStatus = "done"
	JobStatusCancelled     JobStatus = "cancelled"
)

type Technician struct {
	ID         uuid.UUID `json:"id"`
	BranchID   uuid.UUID `json:"branch_id"`
	Name       string    `json:"name"`
	EmployeeID string    `json:"employee_id"`
	IsActive   bool      `json:"is_active"`
}

type Bay struct {
	ID         uuid.UUID `json:"id"`
	BranchID   uuid.UUID `json:"branch_id"`
	BayNumber  int       `json:"bay_number"`
	Label      string    `json:"label"`
	IsActive   bool      `json:"is_active"`
	CurrentJob *Job      `json:"current_job,omitempty"`
}

type Job struct {
	ID             uuid.UUID  `json:"id"`
	BranchID       uuid.UUID  `json:"branch_id"`
	BookingID      *uuid.UUID `json:"booking_id,omitempty"`
	BayID          *uuid.UUID `json:"bay_id,omitempty"`
	TechnicianID   *uuid.UUID `json:"technician_id,omitempty"`
	CarPlate       string     `json:"car_plate"`
	ServiceType    string     `json:"service_type"`
	Status         JobStatus  `json:"status"`
	Notes          *string    `json:"notes,omitempty"`
	AssignedAt     *time.Time `json:"assigned_at,omitempty"`
	StartedAt      *time.Time `json:"started_at,omitempty"`
	CompletedAt    *time.Time `json:"completed_at,omitempty"`
	CreatedAt      time.Time  `json:"created_at"`
	UpdatedAt      time.Time  `json:"updated_at"`
	TechnicianName *string    `json:"technician_name,omitempty"`
	BayLabel       *string    `json:"bay_label,omitempty"`
	BayNumber      *int       `json:"bay_number,omitempty"`
}
