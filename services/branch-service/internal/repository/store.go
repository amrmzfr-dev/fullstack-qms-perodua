package repository

import (
	"context"
	"database/sql"
	"errors"
	"fmt"

	"github.com/google/uuid"
	"github.com/neroki/perodua-qms/services/branch-service/internal/model"
)

var ErrNotFound = errors.New("not found")

type Store struct {
	db *sql.DB
}

func NewStore(db *sql.DB) *Store {
	return &Store{db: db}
}

func (s *Store) ListBranches(ctx context.Context) ([]model.Branch, error) {
	rows, err := s.db.QueryContext(ctx, `
		SELECT b.id, b.name, b.address, b.state, b.is_active, b.daily_capacity, b.created_at,
			COALESCE((
				SELECT COUNT(*)::int FROM service_bays sb
				WHERE sb.branch_id = b.id AND sb.is_active = TRUE
			), 0) AS active_bays_count
		FROM branches b
		WHERE b.is_active = TRUE
		ORDER BY b.name`)
	if err != nil {
		return nil, fmt.Errorf("list branches: %w", err)
	}
	defer func() { _ = rows.Close() }()

	var out []model.Branch
	for rows.Next() {
		var b model.Branch
		if err := rows.Scan(&b.ID, &b.Name, &b.Address, &b.State, &b.IsActive, &b.DailyCapacity, &b.CreatedAt, &b.ActiveBaysCount); err != nil {
			return nil, err
		}
		out = append(out, b)
	}
	return out, rows.Err()
}

func (s *Store) GetBranch(ctx context.Context, id uuid.UUID) (*model.Branch, error) {
	var b model.Branch
	err := s.db.QueryRowContext(ctx, `
		SELECT b.id, b.name, b.address, b.state, b.is_active, b.daily_capacity, b.created_at,
			COALESCE((
				SELECT COUNT(*)::int FROM service_bays sb
				WHERE sb.branch_id = b.id AND sb.is_active = TRUE
			), 0) AS active_bays_count
		FROM branches b
		WHERE b.id = $1 AND b.is_active = TRUE`,
		id,
	).Scan(&b.ID, &b.Name, &b.Address, &b.State, &b.IsActive, &b.DailyCapacity, &b.CreatedAt, &b.ActiveBaysCount)
	if err != nil {
		if errors.Is(err, sql.ErrNoRows) {
			return nil, ErrNotFound
		}
		return nil, err
	}
	return &b, nil
}

func (s *Store) ListCarModels(ctx context.Context) ([]model.CarModel, error) {
	rows, err := s.db.QueryContext(ctx, `SELECT id, name FROM car_models ORDER BY name`)
	if err != nil {
		return nil, fmt.Errorf("list car models: %w", err)
	}
	defer func() { _ = rows.Close() }()

	var out []model.CarModel
	for rows.Next() {
		var m model.CarModel
		if err := rows.Scan(&m.ID, &m.Name); err != nil {
			return nil, err
		}
		out = append(out, m)
	}
	return out, rows.Err()
}
