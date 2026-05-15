package repository

import (
	"context"
	"database/sql"
	"errors"
	"fmt"
	"time"

	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/job-service/internal/model"
)

var ErrNotFound = errors.New("not found")

var ErrConflict = errors.New("conflict")

var ErrInvalidTransition = errors.New("invalid status transition")

type Store struct {
	db *sql.DB
}

func NewStore(db *sql.DB) *Store {
	return &Store{db: db}
}

func (s *Store) ListTechnicians(ctx context.Context, branchID uuid.UUID) ([]model.Technician, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT id, branch_id, name, employee_id, is_active
		FROM technicians
		WHERE branch_id = $1 AND is_active = TRUE
		ORDER BY name ASC`,
		branchID,
	)
	if err != nil {
		return nil, fmt.Errorf("list technicians: %w", err)
	}
	defer func() { _ = rows.Close() }()

	var out []model.Technician
	for rows.Next() {
		var t model.Technician
		if err := rows.Scan(&t.ID, &t.BranchID, &t.Name, &t.EmployeeID, &t.IsActive); err != nil {
			return nil, err
		}
		out = append(out, t)
	}
	return out, rows.Err()
}

func (s *Store) ListBaysWithCurrentJob(ctx context.Context, branchID uuid.UUID) ([]model.Bay, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT
			b.id, b.branch_id, b.bay_number, b.label, b.is_active,
			j.id, j.branch_id, j.booking_id, j.bay_id, j.technician_id,
			j.car_plate, j.service_type, j.status::text, j.notes,
			j.assigned_at, j.started_at, j.completed_at, j.created_at, j.updated_at,
			t.name
		FROM bays b
		LEFT JOIN LATERAL (
			SELECT j.*
			FROM jobs j
			WHERE j.bay_id = b.id
			  AND j.status NOT IN ('done', 'cancelled')
			ORDER BY j.updated_at DESC
			LIMIT 1
		) j ON TRUE
		LEFT JOIN technicians t ON t.id = j.technician_id
		WHERE b.branch_id = $1
		ORDER BY b.bay_number ASC`,
		branchID,
	)
	if err != nil {
		return nil, fmt.Errorf("list bays: %w", err)
	}
	defer func() { _ = rows.Close() }()

	var out []model.Bay
	for rows.Next() {
		var bay model.Bay
		var (
			jobID          sql.NullString
			jobBranch      sql.NullString
			bookingID      sql.NullString
			jobBayID       sql.NullString
			technicianID   sql.NullString
			carPlate       sql.NullString
			serviceType    sql.NullString
			status         sql.NullString
			notes          sql.NullString
			assignedAt     sql.NullTime
			startedAt      sql.NullTime
			completedAt    sql.NullTime
			createdAt      sql.NullTime
			updatedAt      sql.NullTime
			techName        sql.NullString
		)
		if err := rows.Scan(
			&bay.ID, &bay.BranchID, &bay.BayNumber, &bay.Label, &bay.IsActive,
			&jobID, &jobBranch, &bookingID, &jobBayID, &technicianID,
			&carPlate, &serviceType, &status, &notes,
			&assignedAt, &startedAt, &completedAt, &createdAt, &updatedAt,
			&techName,
		); err != nil {
			return nil, err
		}
		if jobID.Valid {
			jid, _ := uuid.Parse(jobID.String)
			jbr, _ := uuid.Parse(jobBranch.String)
			var bid *uuid.UUID
			if bookingID.Valid {
				x, _ := uuid.Parse(bookingID.String)
				bid = &x
			}
			var jbay *uuid.UUID
			if jobBayID.Valid {
				x, _ := uuid.Parse(jobBayID.String)
				jbay = &x
			}
			var tid *uuid.UUID
			if technicianID.Valid {
				x, _ := uuid.Parse(technicianID.String)
				tid = &x
			}
			var n *string
			if notes.Valid {
				n = &notes.String
			}
			var aa, sa, ca *time.Time
			if assignedAt.Valid {
				t := assignedAt.Time
				aa = &t
			}
			if startedAt.Valid {
				t := startedAt.Time
				sa = &t
			}
			if completedAt.Valid {
				t := completedAt.Time
				ca = &t
			}
			var tn *string
			if techName.Valid {
				tn = &techName.String
			}
			bay.CurrentJob = &model.Job{
				ID:             jid,
				BranchID:       jbr,
				BookingID:      bid,
				BayID:          jbay,
				TechnicianID:   tid,
				CarPlate:       carPlate.String,
				ServiceType:    serviceType.String,
				Status:         model.JobStatus(status.String),
				Notes:          n,
				AssignedAt:     aa,
				StartedAt:      sa,
				CompletedAt:    ca,
				CreatedAt:      createdAt.Time,
				UpdatedAt:      updatedAt.Time,
				TechnicianName: tn,
			}
			bn := bay.BayNumber
			lbl := bay.Label
			bay.CurrentJob.BayNumber = &bn
			bay.CurrentJob.BayLabel = &lbl
		}
		out = append(out, bay)
	}
	return out, rows.Err()
}

func (s *Store) ListJobs(ctx context.Context, branchID uuid.UUID, status *model.JobStatus, technicianID *uuid.UUID) ([]model.Job, error) {
	q := `
		SELECT j.id, j.branch_id, j.booking_id, j.bay_id, j.technician_id,
			j.car_plate, j.service_type, j.status::text, j.notes,
			j.assigned_at, j.started_at, j.completed_at, j.created_at, j.updated_at,
			t.name, bay.label, bay.bay_number
		FROM jobs j
		LEFT JOIN technicians t ON t.id = j.technician_id
		LEFT JOIN bays bay ON bay.id = j.bay_id
		WHERE j.branch_id = $1`
	args := []any{branchID}
	argPos := 2
	if status != nil {
		q += fmt.Sprintf(" AND j.status = $%d::text", argPos)
		args = append(args, string(*status))
		argPos++
	}
	if technicianID != nil {
		q += fmt.Sprintf(" AND j.technician_id = $%d", argPos)
		args = append(args, *technicianID)
		argPos++
	}
	q += ` ORDER BY j.created_at DESC`

	rows, err := s.db.QueryContext(ctx, q, args...)
	if err != nil {
		return nil, fmt.Errorf("list jobs: %w", err)
	}
	defer func() { _ = rows.Close() }()

	return scanJobs(rows)
}

func scanJobs(rows *sql.Rows) ([]model.Job, error) {
	var out []model.Job
	for rows.Next() {
		j, err := scanJobRow(rows)
		if err != nil {
			return nil, err
		}
		out = append(out, j)
	}
	return out, rows.Err()
}

func scanJobRow(scanner interface {
	Scan(dest ...any) error
}) (model.Job, error) {
	var j model.Job
	var bookingID, bayID, techID sql.NullString
	var notes sql.NullString
	var assignedAt, startedAt, completedAt sql.NullTime
	var techName, bayLabel sql.NullString
	var bayNumber sql.NullInt64

	err := scanner.Scan(
		&j.ID, &j.BranchID, &bookingID, &bayID, &techID,
		&j.CarPlate, &j.ServiceType, &j.Status, &notes,
		&assignedAt, &startedAt, &completedAt, &j.CreatedAt, &j.UpdatedAt,
		&techName, &bayLabel, &bayNumber,
	)
	if err != nil {
		return j, err
	}
	if bookingID.Valid {
		x, _ := uuid.Parse(bookingID.String)
		j.BookingID = &x
	}
	if bayID.Valid {
		x, _ := uuid.Parse(bayID.String)
		j.BayID = &x
	}
	if techID.Valid {
		x, _ := uuid.Parse(techID.String)
		j.TechnicianID = &x
	}
	if notes.Valid {
		j.Notes = &notes.String
	}
	if assignedAt.Valid {
		t := assignedAt.Time
		j.AssignedAt = &t
	}
	if startedAt.Valid {
		t := startedAt.Time
		j.StartedAt = &t
	}
	if completedAt.Valid {
		t := completedAt.Time
		j.CompletedAt = &t
	}
	if techName.Valid {
		j.TechnicianName = &techName.String
	}
	if bayLabel.Valid {
		j.BayLabel = &bayLabel.String
	}
	if bayNumber.Valid {
		n := int(bayNumber.Int64)
		j.BayNumber = &n
	}
	return j, nil
}

func (s *Store) ListUnassignedJobs(ctx context.Context, branchID uuid.UUID) ([]model.Job, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT j.id, j.branch_id, j.booking_id, j.bay_id, j.technician_id,
			j.car_plate, j.service_type, j.status::text, j.notes,
			j.assigned_at, j.started_at, j.completed_at, j.created_at, j.updated_at,
			t.name, bay.label, bay.bay_number
		FROM jobs j
		LEFT JOIN technicians t ON t.id = j.technician_id
		LEFT JOIN bays bay ON bay.id = j.bay_id
		WHERE j.branch_id = $1 AND j.status = 'pending'
		ORDER BY j.created_at ASC`,
		branchID,
	)
	if err != nil {
		return nil, fmt.Errorf("list unassigned: %w", err)
	}
	defer func() { _ = rows.Close() }()

	return scanJobs(rows)
}

func (s *Store) GetActiveJobForTechnician(ctx context.Context, technicianID uuid.UUID) (*model.Job, error) {
	row := s.db.QueryRowContext(ctx, `
		SELECT j.id, j.branch_id, j.booking_id, j.bay_id, j.technician_id,
			j.car_plate, j.service_type, j.status::text, j.notes,
			j.assigned_at, j.started_at, j.completed_at, j.created_at, j.updated_at,
			t.name, bay.label, bay.bay_number
		FROM jobs j
		LEFT JOIN technicians t ON t.id = j.technician_id
		LEFT JOIN bays bay ON bay.id = j.bay_id
		WHERE j.technician_id = $1 AND j.status NOT IN ('done', 'cancelled')
		ORDER BY j.updated_at DESC
		LIMIT 1`,
		technicianID,
	)
	j, err := scanJobRow(row)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, nil
		}
		return nil, err
	}
	return &j, nil
}

func (s *Store) GetJob(ctx context.Context, id uuid.UUID) (*model.Job, error) {
	row := s.db.QueryRowContext(ctx, `
		SELECT j.id, j.branch_id, j.booking_id, j.bay_id, j.technician_id,
			j.car_plate, j.service_type, j.status::text, j.notes,
			j.assigned_at, j.started_at, j.completed_at, j.created_at, j.updated_at,
			t.name, bay.label, bay.bay_number
		FROM jobs j
		LEFT JOIN technicians t ON t.id = j.technician_id
		LEFT JOIN bays bay ON bay.id = j.bay_id
		WHERE j.id = $1`,
		id,
	)
	j, err := scanJobRow(row)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrNotFound
		}
		return nil, err
	}
	return &j, nil
}

func (s *Store) bookingExistsForBranch(ctx context.Context, bookingID, branchID uuid.UUID) (bool, error) {
	var n int
	err := s.db.QueryRowContext(ctx, `
		SELECT 1 FROM bookings WHERE id = $1 AND branch_id = $2`,
		bookingID, branchID,
	).Scan(&n)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return false, nil
		}
		return false, err
	}
	return true, nil
}

func (s *Store) CreateJob(
	ctx context.Context,
	branchID uuid.UUID,
	bookingID *uuid.UUID,
	bayID *uuid.UUID,
	technicianID *uuid.UUID,
	carPlate, serviceType string,
) (*model.Job, error) {
	if bookingID != nil {
		ok, err := s.bookingExistsForBranch(ctx, *bookingID, branchID)
		if err != nil {
			return nil, err
		}
		if !ok {
			return nil, ErrNotFound
		}
	}

	status := model.JobStatusPending
	var assignedAt *time.Time
	if bayID != nil && technicianID != nil {
		status = model.JobStatusAssigned
		now := time.Now().UTC()
		assignedAt = &now
		var tb, bb int
		err := s.db.QueryRowContext(ctx, `SELECT COUNT(*) FROM technicians WHERE id = $1 AND branch_id = $2 AND is_active = TRUE`,
			*technicianID, branchID).Scan(&tb)
		if err != nil {
			return nil, err
		}
		if tb == 0 {
			return nil, ErrNotFound
		}
		err = s.db.QueryRowContext(ctx, `SELECT COUNT(*) FROM bays WHERE id = $1 AND branch_id = $2 AND is_active = TRUE`,
			*bayID, branchID).Scan(&bb)
		if err != nil {
			return nil, err
		}
		if bb == 0 {
			return nil, ErrNotFound
		}
	}

	var j model.Job
	var bid, bBay, bTech sql.NullString
	var notes sql.NullString
	var aa, sa, ca sql.NullTime

	err := s.db.QueryRowContext(ctx, `
		INSERT INTO jobs (branch_id, booking_id, bay_id, technician_id, car_plate, service_type, status, assigned_at)
		VALUES ($1, $2, $3, $4, $5, $6, $7::text, $8)
		RETURNING id, branch_id, booking_id, bay_id, technician_id,
			car_plate, service_type, status::text, notes,
			assigned_at, started_at, completed_at, created_at, updated_at`,
		branchID, nullableUUID(bookingID), nullableUUID(bayID), nullableUUID(technicianID),
		carPlate, serviceType, string(status), nullableTime(assignedAt),
	).Scan(
		&j.ID, &j.BranchID, &bid, &bBay, &bTech,
		&j.CarPlate, &j.ServiceType, &j.Status, &notes,
		&aa, &sa, &ca, &j.CreatedAt, &j.UpdatedAt,
	)
	if err != nil {
		return nil, fmt.Errorf("insert job: %w", err)
	}
	if bid.Valid {
		x, _ := uuid.Parse(bid.String)
		j.BookingID = &x
	}
	if bBay.Valid {
		x, _ := uuid.Parse(bBay.String)
		j.BayID = &x
	}
	if bTech.Valid {
		x, _ := uuid.Parse(bTech.String)
		j.TechnicianID = &x
	}
	if notes.Valid {
		j.Notes = &notes.String
	}
	if aa.Valid {
		t := aa.Time
		j.AssignedAt = &t
	}
	if sa.Valid {
		t := sa.Time
		j.StartedAt = &t
	}
	if ca.Valid {
		t := ca.Time
		j.CompletedAt = &t
	}
	return &j, nil
}

func (s *Store) AssignJob(ctx context.Context, jobID, bayID, technicianID uuid.UUID) (*model.Job, error) {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return nil, err
	}
	defer func() { _ = tx.Rollback() }()

	var branchID uuid.UUID
	var status string
	err = tx.QueryRowContext(ctx, `
		SELECT branch_id, status::text FROM jobs WHERE id = $1 FOR UPDATE`,
		jobID,
	).Scan(&branchID, &status)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrNotFound
		}
		return nil, err
	}
	if status != string(model.JobStatusPending) {
		return nil, ErrConflict
	}

	var n int
	err = tx.QueryRowContext(ctx, `
		SELECT COUNT(*) FROM jobs
		WHERE bay_id = $1 AND id <> $2 AND status NOT IN ('done', 'cancelled')`,
		bayID, jobID,
	).Scan(&n)
	if err != nil {
		return nil, err
	}
	if n > 0 {
		return nil, ErrConflict
	}

	var tb, bb int
	err = tx.QueryRowContext(ctx, `SELECT COUNT(*) FROM technicians WHERE id = $1 AND branch_id = $2 AND is_active = TRUE`,
		technicianID, branchID).Scan(&tb)
	if err != nil {
		return nil, err
	}
	if tb == 0 {
		return nil, ErrNotFound
	}
	err = tx.QueryRowContext(ctx, `SELECT COUNT(*) FROM bays WHERE id = $1 AND branch_id = $2 AND is_active`,
		bayID, branchID).Scan(&bb)
	if err != nil {
		return nil, err
	}
	if bb == 0 {
		return nil, ErrNotFound
	}

	now := time.Now().UTC()
	_, err = tx.ExecContext(ctx, `
		UPDATE jobs SET
			bay_id = $1,
			technician_id = $2,
			status = 'assigned',
			assigned_at = $3,
			updated_at = $3
		WHERE id = $4`,
		bayID, technicianID, now, jobID,
	)
	if err != nil {
		return nil, err
	}
	if err := tx.Commit(); err != nil {
		return nil, err
	}
	return s.GetJob(ctx, jobID)
}

func allowedNext(from model.JobStatus, to model.JobStatus) bool {
	switch from {
	case model.JobStatusPending:
		return to == model.JobStatusCancelled
	case model.JobStatusAssigned:
		return to == model.JobStatusInProgress || to == model.JobStatusCancelled
	case model.JobStatusInProgress:
		return to == model.JobStatusWaitingParts || to == model.JobStatusDone || to == model.JobStatusQC || to == model.JobStatusCancelled
	case model.JobStatusWaitingParts:
		return to == model.JobStatusInProgress || to == model.JobStatusCancelled
	case model.JobStatusQC:
		return to == model.JobStatusDone || to == model.JobStatusCancelled
	case model.JobStatusDone, model.JobStatusCancelled:
		return false
	default:
		return false
	}
}

func (s *Store) UpdateJobStatus(ctx context.Context, jobID uuid.UUID, next model.JobStatus, notes *string) (*model.Job, error) {
	tx, err := s.db.BeginTx(ctx, nil)
	if err != nil {
		return nil, err
	}
	defer func() { _ = tx.Rollback() }()

	var cur model.JobStatus
	err = tx.QueryRowContext(ctx, `SELECT status::text FROM jobs WHERE id = $1 FOR UPDATE`, jobID).Scan(&cur)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrNotFound
		}
		return nil, err
	}
	if !allowedNext(cur, next) {
		return nil, ErrInvalidTransition
	}

	now := time.Now().UTC()
	if notes != nil {
		_, err = tx.ExecContext(ctx, `
			UPDATE jobs SET
				status = $1::text,
				notes = COALESCE($2, notes),
				updated_at = $3,
				started_at = CASE WHEN $1::text = 'in_progress' AND started_at IS NULL THEN $3 ELSE started_at END,
				completed_at = CASE WHEN $1::text = 'done' THEN $3 ELSE completed_at END
			WHERE id = $4`,
			string(next), *notes, now, jobID,
		)
	} else {
		_, err = tx.ExecContext(ctx, `
			UPDATE jobs SET
				status = $1::text,
				updated_at = $2,
				started_at = CASE WHEN $1::text = 'in_progress' AND started_at IS NULL THEN $2 ELSE started_at END,
				completed_at = CASE WHEN $1::text = 'done' THEN $2 ELSE completed_at END
			WHERE id = $3`,
			string(next), now, jobID,
		)
	}
	if err != nil {
		return nil, err
	}

	if err := tx.Commit(); err != nil {
		return nil, err
	}
	return s.GetJob(ctx, jobID)
}

func nullableUUID(id *uuid.UUID) any {
	if id == nil {
		return nil
	}
	return *id
}

func nullableTime(t *time.Time) any {
	if t == nil {
		return nil
	}
	return *t
}
