package model

import (
	"time"

	"github.com/google/uuid"
)

type Analytics struct {
	BranchID   uuid.UUID `json:"branch_id" db:"branch_id"`
	Date       time.Time `json:"date" db:"date"`
	Tickets    int       `json:"tickets" db:"tickets"`
	AvgWaitSec int       `json:"avg_wait_sec" db:"avg_wait_sec"`
}
