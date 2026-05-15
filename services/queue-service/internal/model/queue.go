package model

import (
	"time"

	"github.com/google/uuid"
)

type TicketStatus string

const (
	TicketStatusWaiting   TicketStatus = "waiting"
	TicketStatusServing   TicketStatus = "serving"
	TicketStatusCompleted TicketStatus = "completed"
	TicketStatusCancelled TicketStatus = "cancelled"
)

type BookingStatus string

const (
	BookingStatusPending   BookingStatus = "pending"
	BookingStatusCheckedIn BookingStatus = "checked_in"
	BookingStatusCancelled BookingStatus = "cancelled"
)

type ServiceType string

const (
	ServiceTypeBasic ServiceType = "basic"
	ServiceTypeMajor ServiceType = "major"
)

type QueueTicket struct {
	ID            uuid.UUID    `json:"id" db:"id"`
	BranchID      uuid.UUID    `json:"branch_id" db:"branch_id"`
	BookingID     *uuid.UUID   `json:"booking_id,omitempty" db:"booking_id"`
	BayID         *uuid.UUID   `json:"bay_id,omitempty" db:"bay_id"`
	TicketNumber  string       `json:"ticket_number" db:"ticket_number"`
	Status        TicketStatus `json:"status" db:"status"`
	ServiceType   ServiceType  `json:"service_type" db:"service_type"`
	RegisteredAt  time.Time    `json:"registered_at" db:"registered_at"`
	CalledAt      *time.Time   `json:"called_at,omitempty" db:"called_at"`
	CompletedAt   *time.Time   `json:"completed_at,omitempty" db:"completed_at"`
	Position      int          `json:"position,omitempty" db:"-"`
}

type DailyCounter struct {
	BranchID   uuid.UUID   `json:"branch_id" db:"branch_id"`
	ServiceType ServiceType `json:"service_type" db:"service_type"`
	Date        time.Time   `json:"date" db:"date"`
	LastNumber  int         `json:"last_number" db:"last_number"`
}

type Booking struct {
	ID             uuid.UUID     `json:"id" db:"id"`
	BranchID       uuid.UUID     `json:"branch_id" db:"branch_id"`
	CarModelID     uuid.UUID     `json:"car_model_id" db:"car_model_id"`
	ServiceType    ServiceType   `json:"service_type" db:"service_type"`
	ScheduledDate  time.Time     `json:"scheduled_date" db:"scheduled_date"`
	Status         BookingStatus `json:"status" db:"status"`
	TicketID       *uuid.UUID    `json:"ticket_id,omitempty" db:"ticket_id"`
	DeviceToken    string        `json:"device_token" db:"device_token"`
	CreatedAt      time.Time     `json:"created_at" db:"created_at"`
}
