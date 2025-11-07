package http

import (
    "strconv"
    "time"
    "github.com/gofiber/fiber/v2"
    "analytics/internal/domain"
    "analytics/internal/repo"
)

type AnalyticsHandler struct {
	repo *repo.AnalyticsRepository
}

func NewAnalyticsHandler(repo *repo.AnalyticsRepository) *AnalyticsHandler {
	return &AnalyticsHandler{repo: repo}
}

func (h *AnalyticsHandler) CreateEvent(c *fiber.Ctx) error {
	var req domain.EventRequest
	if err := c.BodyParser(&req); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid request body"})
	}
	
	event := &domain.Event{
		ID:        generateID(),
		Type:      req.Type,
		UserID:    req.UserID,
		Data:      req.Data,
		Timestamp: time.Now(),
	}
	
	err := h.repo.CreateEvent(c.Context(), event)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "Failed to create event"})
	}
	
	return c.Status(201).JSON(event)
}

func (h *AnalyticsHandler) GetEvents(c *fiber.Ctx) error {
	eventType := c.Query("type", "")
	limitStr := c.Query("limit", "10")
	offsetStr := c.Query("offset", "0")
	
	limit, err := strconv.Atoi(limitStr)
	if err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid limit parameter"})
	}
	
	offset, err := strconv.Atoi(offsetStr)
	if err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid offset parameter"})
	}
	
	events, err := h.repo.GetEvents(c.Context(), eventType, limit, offset)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "Failed to get events"})
	}
	
	return c.JSON(fiber.Map{"events": events})
}

func (h *AnalyticsHandler) GetMetrics(c *fiber.Ctx) error {
	metricName := c.Query("name", "")
	
	metrics, err := h.repo.GetMetrics(c.Context(), metricName)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "Failed to get metrics"})
	}
	
	return c.JSON(fiber.Map{"metrics": metrics, "total": len(metrics)})
}

func (h *AnalyticsHandler) CreateMetric(c *fiber.Ctx) error {
	var metric domain.Metric
	if err := c.BodyParser(&metric); err != nil {
		return c.Status(400).JSON(fiber.Map{"error": "Invalid request body"})
	}
	
	metric.Timestamp = time.Now()
	
	err := h.repo.CreateMetric(c.Context(), &metric)
	if err != nil {
		return c.Status(500).JSON(fiber.Map{"error": "Failed to create metric"})
	}
	
	return c.Status(201).JSON(metric)
}

func (h *AnalyticsHandler) Health(c *fiber.Ctx) error {
	return c.JSON(fiber.Map{"status": "ok", "timestamp": time.Now()})
}

func generateID() string {
	return strconv.FormatInt(time.Now().UnixNano(), 36)
}
