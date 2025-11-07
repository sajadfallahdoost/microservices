package domain

import (
	"time"
)

type Event struct {
	ID        string    `json:"id"`
	Type      string    `json:"type"`
	UserID    string    `json:"user_id"`
	Data      map[string]interface{} `json:"data"`
	Timestamp time.Time `json:"timestamp"`
}

type Metric struct {
	Name      string                 `json:"name"`
	Value     float64                `json:"value"`
	Labels    map[string]string      `json:"labels"`
	Timestamp time.Time              `json:"timestamp"`
}

type EventRequest struct {
	Type   string                 `json:"type" validate:"required"`
	UserID string                 `json:"user_id" validate:"required"`
	Data   map[string]interface{} `json:"data"`
}

type MetricsResponse struct {
	Metrics []Metric `json:"metrics"`
	Total   int      `json:"total"`
}
