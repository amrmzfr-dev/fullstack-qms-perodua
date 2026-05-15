package model

import (
	"time"

	"github.com/google/uuid"
)

type Branch struct {
	ID               uuid.UUID `json:"id" db:"id"`
	Name             string    `json:"name" db:"name"`
	Address          string    `json:"address" db:"address"`
	State            string    `json:"state" db:"state"`
	IsActive         bool      `json:"is_active" db:"is_active"`
	DailyCapacity    int       `json:"daily_capacity" db:"daily_capacity"`
	CreatedAt        time.Time `json:"created_at" db:"created_at"`
	ActiveBaysCount  int       `json:"active_bays_count" db:"active_bays_count"`
}

type ServiceBay struct {
	ID        uuid.UUID `json:"id" db:"id"`
	BranchID  uuid.UUID `json:"branch_id" db:"branch_id"`
	BayNumber int       `json:"bay_number" db:"bay_number"`
	IsActive  bool      `json:"is_active" db:"is_active"`
}

type CarModel struct {
	ID   uuid.UUID `json:"id" db:"id"`
	Name string    `json:"name" db:"name"`
}
