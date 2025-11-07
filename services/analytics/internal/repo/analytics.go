package repo

import (
	"analytics/internal/domain"
	"context"
	"database/sql"

	_ "github.com/lib/pq"
)

type AnalyticsRepository struct {
	db *sql.DB
}

func NewAnalyticsRepository(db *sql.DB) *AnalyticsRepository {
	return &AnalyticsRepository{db: db}
}

func (r *AnalyticsRepository) CreateEvent(ctx context.Context, event *domain.Event) error {
	query := `
		INSERT INTO events (id, type, user_id, data, timestamp)
		VALUES ($1, $2, $3, $4, $5)
	`

	dataJSON := `{}` // In a real implementation, you'd serialize the map to JSON
	if event.Data != nil {
		// Convert map to JSON string
		dataJSON = `{"placeholder": "data"}` // Simplified for now
	}

	_, err := r.db.ExecContext(ctx, query, event.ID, event.Type, event.UserID, dataJSON, event.Timestamp)
	return err
}

func (r *AnalyticsRepository) GetEvents(ctx context.Context, eventType string, limit, offset int) ([]*domain.Event, error) {
	query := `
		SELECT id, type, user_id, data, timestamp
		FROM events
		WHERE type = $1
		ORDER BY timestamp DESC
		LIMIT $2 OFFSET $3
	`

	rows, err := r.db.QueryContext(ctx, query, eventType, limit, offset)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var events []*domain.Event
	for rows.Next() {
		event := &domain.Event{}
		var dataJSON string

		err := rows.Scan(&event.ID, &event.Type, &event.UserID, &dataJSON, &event.Timestamp)
		if err != nil {
			return nil, err
		}

		event.Data = map[string]interface{}{"raw": dataJSON} // Simplified
		events = append(events, event)
	}

	return events, nil
}

func (r *AnalyticsRepository) GetMetrics(ctx context.Context, metricName string) ([]*domain.Metric, error) {
	query := `
		SELECT name, value, labels, timestamp
		FROM metrics
		WHERE name = $1
		ORDER BY timestamp DESC
		LIMIT 100
	`

	rows, err := r.db.QueryContext(ctx, query, metricName)
	if err != nil {
		return nil, err
	}
	defer rows.Close()

	var metrics []*domain.Metric
	for rows.Next() {
		metric := &domain.Metric{}
		var labelsJSON string

		err := rows.Scan(&metric.Name, &metric.Value, &labelsJSON, &metric.Timestamp)
		if err != nil {
			return nil, err
		}

		metric.Labels = map[string]string{"raw": labelsJSON} // Simplified
		metrics = append(metrics, metric)
	}

	return metrics, nil
}

func (r *AnalyticsRepository) CreateMetric(ctx context.Context, metric *domain.Metric) error {
	query := `
		INSERT INTO metrics (name, value, labels, timestamp)
		VALUES ($1, $2, $3, $4)
	`

	labelsJSON := `{}` // Simplified
	if metric.Labels != nil {
		labelsJSON = `{"placeholder": "labels"}`
	}

	_, err := r.db.ExecContext(ctx, query, metric.Name, metric.Value, labelsJSON, metric.Timestamp)
	return err
}
