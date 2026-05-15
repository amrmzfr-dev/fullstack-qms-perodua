package model

import (
	"time"

	"github.com/google/uuid"
)

type Notification struct {
	ID             uuid.UUID `json:"id" db:"id"`
	ExternalUserID string    `json:"external_user_id" db:"external_user_id"`
	TicketID       uuid.UUID `json:"ticket_id" db:"ticket_id"`
	Type           string    `json:"type" db:"type"`
	Message        string    `json:"message" db:"message"`
	SentAt         time.Time `json:"sent_at" db:"sent_at"`
}
