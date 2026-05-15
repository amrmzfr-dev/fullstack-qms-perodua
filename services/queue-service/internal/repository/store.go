package repository

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/queue-service/internal/model"
)

var (
	ErrNotFound      = errors.New("not found")
	ErrCapacityFull  = errors.New("branch at capacity")
	ErrInvalidInput  = errors.New("invalid input")
)

type Store struct {
	db *sql.DB
}

func NewStore(db *sql.DB) *Store {
	return &Store{db: db}
}

func (s *Store) WalkInRegister(ctx context.Context, branchID uuid.UUID, svc model.ServiceType) (*model.QueueTicket, error) {
	if svc != model.ServiceTypeBasic && svc != model.ServiceTypeMajor {
		return nil, ErrInvalidInput
	}

	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return nil, fmt.Errorf("begin tx: %w", err)
	}
	defer func() { _ = tx.Rollback() }()

	cap, err := s.branchDailyCapacityTx(ctx, tx, branchID)
	if err != nil {
		return nil, err
	}
	n, err := s.countTodayTicketsTx(ctx, tx, branchID)
	if err != nil {
		return nil, err
	}
	if n >= cap {
		return nil, ErrCapacityFull
	}

	var last int
	err = tx.QueryRowContext(ctx, `
		INSERT INTO daily_counters (branch_id, service_type, date, last_number)
		VALUES ($1, $2::service_type, (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::date, 1)
		ON CONFLICT (branch_id, service_type, date)
		DO UPDATE SET last_number = daily_counters.last_number + 1
		RETURNING last_number`,
		branchID, string(svc),
	).Scan(&last)
	if err != nil {
		return nil, fmt.Errorf("increment counter: %w", err)
	}

	prefix := "B"
	if svc == model.ServiceTypeMajor {
		prefix = "M"
	}
	ticketNumber := fmt.Sprintf("%s-%03d", prefix, last)

	var t model.QueueTicket
	err = tx.QueryRowContext(ctx, `
		INSERT INTO queue_tickets (branch_id, ticket_number, status, service_type)
		VALUES ($1, $2, 'waiting', $3::service_type)
		RETURNING id, branch_id, bay_id, ticket_number, status::text, service_type::text, registered_at, called_at, completed_at, booking_id`,
		branchID, ticketNumber, string(svc),
	).Scan(
		&t.ID, &t.BranchID, &t.BayID, &t.TicketNumber, &t.Status, &t.ServiceType, &t.RegisteredAt, &t.CalledAt, &t.CompletedAt, &t.BookingID,
	)
	if err != nil {
		return nil, fmt.Errorf("insert ticket: %w", err)
	}

	if err := tx.Commit(); err != nil {
		return nil, fmt.Errorf("commit: %w", err)
	}
	return &t, nil
}

func (s *Store) branchDailyCapacityTx(ctx context.Context, tx *sql.Tx, branchID uuid.UUID) (int, error) {
	var cap int
	err := tx.QueryRowContext(ctx,
		`SELECT daily_capacity FROM branches WHERE id = $1 AND is_active = TRUE`,
		branchID,
	).Scan(&cap)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return 0, ErrNotFound
		}
		return 0, err
	}
	return cap, nil
}

func (s *Store) countTodayTicketsTx(ctx context.Context, tx *sql.Tx, branchID uuid.UUID) (int, error) {
	var n int
	err := tx.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM queue_tickets
		WHERE branch_id = $1
		  AND (registered_at AT TIME ZONE 'UTC')::date = (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::date
		  AND status <> 'cancelled'`,
		branchID,
	).Scan(&n)
	if err != nil {
		return 0, err
	}
	return n, nil
}

func (s *Store) CheckIn(ctx context.Context, bookingID uuid.UUID, deviceToken string) (*model.QueueTicket, error) {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return nil, fmt.Errorf("begin tx: %w", err)
	}
	defer func() { _ = tx.Rollback() }()

	var b model.Booking
	var scheduled time.Time
	err = tx.QueryRowContext(ctx, `
		SELECT id, branch_id, car_model_id, service_type::text, scheduled_date, status::text, ticket_id, device_token, created_at
		FROM bookings WHERE id = $1 FOR UPDATE`,
		bookingID,
	).Scan(&b.ID, &b.BranchID, &b.CarModelID, &b.ServiceType, &scheduled, &b.Status, &b.TicketID, &b.DeviceToken, &b.CreatedAt)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrNotFound
		}
		return nil, fmt.Errorf("booking: %w", err)
	}
	if b.DeviceToken != deviceToken {
		return nil, ErrInvalidInput
	}
	if b.Status != model.BookingStatusPending {
		return nil, ErrInvalidInput
	}
	now := time.Now().UTC()
	todayDate := time.Date(now.Year(), now.Month(), now.Day(), 0, 0, 0, 0, time.UTC)
	schedDate := time.Date(scheduled.Year(), scheduled.Month(), scheduled.Day(), 0, 0, 0, 0, time.UTC)
	if !schedDate.Equal(todayDate) {
		return nil, ErrInvalidInput
	}

	cap, err := s.branchDailyCapacityTx(ctx, tx, b.BranchID)
	if err != nil {
		return nil, err
	}
	n, err := s.countTodayTicketsTx(ctx, tx, b.BranchID)
	if err != nil {
		return nil, err
	}
	if n >= cap {
		return nil, ErrCapacityFull
	}

	var last int
	err = tx.QueryRowContext(ctx, `
		INSERT INTO daily_counters (branch_id, service_type, date, last_number)
		VALUES ($1, $2::service_type, (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::date, 1)
		ON CONFLICT (branch_id, service_type, date)
		DO UPDATE SET last_number = daily_counters.last_number + 1
		RETURNING last_number`,
		b.BranchID, string(b.ServiceType),
	).Scan(&last)
	if err != nil {
		return nil, fmt.Errorf("increment counter: %w", err)
	}

	prefix := "B"
	if b.ServiceType == model.ServiceTypeMajor {
		prefix = "M"
	}
	ticketNumber := fmt.Sprintf("%s-%03d", prefix, last)

	var t model.QueueTicket
	err = tx.QueryRowContext(ctx, `
		INSERT INTO queue_tickets (branch_id, booking_id, ticket_number, status, service_type)
		VALUES ($1, $2, $3, 'waiting', $4::service_type)
		RETURNING id, branch_id, bay_id, ticket_number, status::text, service_type::text, registered_at, called_at, completed_at, booking_id`,
		b.BranchID, bookingID, ticketNumber, string(b.ServiceType),
	).Scan(
		&t.ID, &t.BranchID, &t.BayID, &t.TicketNumber, &t.Status, &t.ServiceType, &t.RegisteredAt, &t.CalledAt, &t.CompletedAt, &t.BookingID,
	)
	if err != nil {
		return nil, fmt.Errorf("insert ticket: %w", err)
	}

	_, err = tx.ExecContext(ctx, `
		UPDATE bookings SET status = 'checked_in', ticket_id = $1 WHERE id = $2`,
		t.ID, bookingID,
	)
	if err != nil {
		return nil, fmt.Errorf("update booking: %w", err)
	}

	if err := tx.Commit(); err != nil {
		return nil, fmt.Errorf("commit: %w", err)
	}
	return &t, nil
}

func (s *Store) GetTicketWithPosition(ctx context.Context, ticketID uuid.UUID) (*model.QueueTicket, error) {
	var t model.QueueTicket
	err := s.db.QueryRowContext(ctx, `
		SELECT id, branch_id, bay_id, ticket_number, status::text, service_type::text, registered_at, called_at, completed_at, booking_id
		FROM queue_tickets WHERE id = $1`,
		ticketID,
	).Scan(
		&t.ID, &t.BranchID, &t.BayID, &t.TicketNumber, &t.Status, &t.ServiceType, &t.RegisteredAt, &t.CalledAt, &t.CompletedAt, &t.BookingID,
	)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrNotFound
		}
		return nil, fmt.Errorf("get ticket: %w", err)
	}

	var pos int
	if t.Status == model.TicketStatusWaiting {
		err = s.db.QueryRowContext(ctx, `
			SELECT COUNT(*) FROM queue_tickets q
			WHERE q.branch_id = $1 AND q.status = 'waiting'
			  AND (q.registered_at < $2 OR (q.registered_at = $2 AND q.id < $3))`,
			t.BranchID, t.RegisteredAt, t.ID,
		).Scan(&pos)
		if err != nil {
			return nil, fmt.Errorf("position: %w", err)
		}
	}
	t.Position = pos
	return &t, nil
}

func (s *Store) ListActiveByBranch(ctx context.Context, branchID uuid.UUID) ([]model.QueueTicket, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT id, branch_id, bay_id, ticket_number, status::text, service_type::text, registered_at, called_at, completed_at, booking_id
		FROM queue_tickets
		WHERE branch_id = $1 AND status IN ('waiting','serving')
		ORDER BY registered_at ASC`,
		branchID,
	)
	if err != nil {
		return nil, fmt.Errorf("list active: %w", err)
	}
	defer func() { _ = rows.Close() }()

	var out []model.QueueTicket
	for rows.Next() {
		var t model.QueueTicket
		if err := rows.Scan(&t.ID, &t.BranchID, &t.BayID, &t.TicketNumber, &t.Status, &t.ServiceType, &t.RegisteredAt, &t.CalledAt, &t.CompletedAt, &t.BookingID); err != nil {
			return nil, err
		}
		out = append(out, t)
	}
	return out, rows.Err()
}

func (s *Store) CallNext(ctx context.Context, branchID, bayID uuid.UUID) (*model.QueueTicket, error) {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return nil, err
	}
	defer func() { _ = tx.Rollback() }()

	var t model.QueueTicket
	err = tx.QueryRowContext(ctx, `
		SELECT id, branch_id, bay_id, ticket_number, status::text, service_type::text, registered_at, called_at, completed_at, booking_id
		FROM queue_tickets
		WHERE branch_id = $1 AND status = 'waiting'
		ORDER BY registered_at ASC, id ASC
		LIMIT 1 FOR UPDATE SKIP LOCKED`,
		branchID,
	).Scan(&t.ID, &t.BranchID, &t.BayID, &t.TicketNumber, &t.Status, &t.ServiceType, &t.RegisteredAt, &t.CalledAt, &t.CompletedAt, &t.BookingID)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}

	now := time.Now().UTC()
	_, err = tx.ExecContext(ctx, `
		UPDATE queue_tickets SET status = 'serving', bay_id = $1, called_at = $2 WHERE id = $3`,
		bayID, now, t.ID,
	)
	if err != nil {
		return nil, err
	}
	t.Status = model.TicketStatusServing
	t.BayID = &bayID
	t.CalledAt = &now

	if err := tx.Commit(); err != nil {
		return nil, err
	}
	return &t, nil
}

func (s *Store) CreateBooking(ctx context.Context, branchID, carModelID uuid.UUID, svc model.ServiceType, scheduledDate time.Time, deviceToken string) (*model.Booking, error) {
	var b model.Booking
	err := s.db.QueryRowContext(ctx, `
		INSERT INTO bookings (branch_id, car_model_id, service_type, scheduled_date, device_token)
		VALUES ($1, $2, $3::service_type, $4::date, $5)
		RETURNING id, branch_id, car_model_id, service_type::text, scheduled_date, status::text, ticket_id, device_token, created_at`,
		branchID, carModelID, string(svc), scheduledDate.Format("2006-01-02"), deviceToken,
	).Scan(&b.ID, &b.BranchID, &b.CarModelID, &b.ServiceType, &b.ScheduledDate, &b.Status, &b.TicketID, &b.DeviceToken, &b.CreatedAt)
	if err != nil {
		return nil, fmt.Errorf("create booking: %w", err)
	}
	return &b, nil
}

func (s *Store) GetTodayBooking(ctx context.Context, deviceToken string) (*model.Booking, error) {
	var b model.Booking
	err := s.db.QueryRowContext(ctx, `
		SELECT id, branch_id, car_model_id, service_type::text, scheduled_date, status::text, ticket_id, device_token, created_at
		FROM bookings
		WHERE device_token = $1
		  AND scheduled_date = (CURRENT_TIMESTAMP AT TIME ZONE 'UTC')::date
		  AND status = 'pending'
		ORDER BY created_at DESC
		LIMIT 1`,
		deviceToken,
	).Scan(&b.ID, &b.BranchID, &b.CarModelID, &b.ServiceType, &b.ScheduledDate, &b.Status, &b.TicketID, &b.DeviceToken, &b.CreatedAt)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrNotFound
		}
		return nil, err
	}
	return &b, nil
}

func (s *Store) CancelBooking(ctx context.Context, bookingID uuid.UUID, deviceToken string) error {
	res, err := s.db.ExecContext(ctx, `
		UPDATE bookings SET status = 'cancelled'
		WHERE id = $1 AND device_token = $2 AND status = 'pending'`,
		bookingID, deviceToken,
	)
	if err != nil {
		return err
	}
	n, _ := res.RowsAffected()
	if n == 0 {
		return ErrNotFound
	}
	return nil
}
