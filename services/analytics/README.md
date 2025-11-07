# Analytics Service

## Overview

Go-based analytics service for event ingestion, metrics collection, and data aggregation. Consumes events from RabbitMQ and provides analytics reporting capabilities.

## Technology Stack

- **Language**: Go 1.22
- **Framework**: Standard library + Gorilla Mux (or similar)
- **Database**: PostgreSQL 15
- **Message Queue**: RabbitMQ (Consumer)
- **Port**: 8082

## Features

- Event ingestion and storage
- Metrics collection
- Data aggregation
- RabbitMQ event consumption
- Real-time analytics
- RESTful API for analytics queries
- Historical data tracking

## Quick Start

### Using Docker (Recommended)

```bash
# Start the service
docker-compose --profile analytics up -d

# Check service health
curl http://localhost:8082/internal/health

# View logs
docker-compose logs -f analytics

# Stop the service
docker-compose --profile analytics down
```

### Local Development

```bash
cd services/analytics

# Install dependencies
go mod download

# Set environment variables
export DATABASE_HOST=localhost
export DATABASE_PORT=5432
export DATABASE_NAME=analyticsdb
export DATABASE_USER=analyticsuser
export DATABASE_PASSWORD=analyticspass
export AMQP_URL=amqp://guest:guest@localhost:5672/

# Run the service
go run cmd/server/main.go
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_HOST` | PostgreSQL host | `postgres-analytics-analytics` |
| `DATABASE_PORT` | PostgreSQL port | `5432` |
| `DATABASE_NAME` | Database name | `analyticsdb` |
| `DATABASE_USER` | Database user | `analyticsuser` |
| `DATABASE_PASSWORD` | Database password | `analyticspass` |
| `AMQP_URL` | RabbitMQ connection URL | Required |

## API Endpoints

### Create Event
```bash
POST /events
Content-Type: application/json

{
  "event_type": "order_created",
  "user_id": "1",
  "data": {
    "order_id": "abc123",
    "amount": 1299.99
  }
}
```

**Response (201 Created):**
```json
{
  "id": 1,
  "event_type": "order_created",
  "user_id": "1",
  "data": {...},
  "timestamp": "2024-01-15T10:40:00Z"
}
```

### List Events
```bash
GET /events?event_type=order_created&user_id=1&limit=10
```

### Create Metric
```bash
POST /metrics
Content-Type: application/json

{
  "metric_name": "order_count",
  "metric_value": 150.0,
  "tags": {
    "status": "completed",
    "region": "US"
  }
}
```

### Get Metrics
```bash
GET /metrics?metric_name=order_count&start_time=2024-01-01&end_time=2024-01-31
```

**Response:**
```json
{
  "metrics": [
    {
      "id": 1,
      "metric_name": "order_count",
      "metric_value": 150.0,
      "tags": {...},
      "timestamp": "2024-01-15T10:40:00Z"
    }
  ],
  "total": 30,
  "page": 1
}
```

### Health Check
```bash
GET /internal/health
```

## Events Consumed

The analytics service consumes all events from RabbitMQ for tracking:

### Order Events
- `order.created` - Track new orders
- `order.status_changed` - Track order lifecycle
- `order.cancelled` - Track cancellations

### Payment Events
- `payment.succeeded` - Track successful payments
- `payment.failed` - Track failed payments

### Audit Events
- `audit.*` - Track all audit events

## Database Schema

### Event Table
```sql
CREATE TABLE events (
    id SERIAL PRIMARY KEY,
    event_type VARCHAR(100) NOT NULL,
    user_id VARCHAR(100),
    data JSONB,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_event_type (event_type),
    INDEX idx_user_id (user_id),
    INDEX idx_timestamp (timestamp)
);
```

### Metric Table
```sql
CREATE TABLE metrics (
    id SERIAL PRIMARY KEY,
    metric_name VARCHAR(100) NOT NULL,
    metric_value DECIMAL(15,2),
    tags JSONB,
    timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_metric_name (metric_name),
    INDEX idx_timestamp (timestamp)
);
```

## Building

```bash
# Build binary
go build -o analytics ./cmd/server

# Build Docker image
docker build -t analytics-service .

# Run tests
go test ./...

# Run with coverage
go test -cover ./...

# Run benchmarks
go test -bench=. ./...
```

## Testing

```bash
# Unit tests
go test ./internal/...

# Integration tests
go test ./... -tags=integration

# Benchmark tests
go test -bench=. ./...

# Coverage report
go test -coverprofile=coverage.out ./...
go tool cover -html=coverage.out
```

## Analytics Queries

### Order Analytics
- Total orders by status
- Orders by time period
- Average order value
- Top products
- User purchase history

### Payment Analytics
- Payment success rate
- Revenue by time period
- Failed payment reasons
- Payment method distribution

### User Analytics
- Active users
- User engagement metrics
- User acquisition funnel
- Retention rates

## Troubleshooting

### Database connection errors
```bash
# Check PostgreSQL
docker-compose ps postgres-analytics-analytics
docker-compose logs postgres-analytics-analytics

# Test connection
docker-compose exec postgres-analytics-analytics psql -U analyticsuser -d analyticsdb
```

### RabbitMQ connection errors
```bash
# Check RabbitMQ
docker-compose ps rabbitmq-analytics
docker-compose logs rabbitmq-analytics

# Verify queues
docker-compose exec rabbitmq-analytics rabbitmqctl list_queues
```

### High memory usage
- Implement batch processing
- Add data retention policies
- Use time-series database for metrics
- Implement data aggregation

## Development Commands

```bash
# Format code
go fmt ./...

# Vet code
go vet ./...

# Lint code
golangci-lint run

# Generate mocks
go generate ./...

# Run with race detector
go run -race cmd/server/main.go
```

## Integration with Other Services

### Consumes Events From:
- **Order Service**: Order lifecycle events
- **Payment Service**: Payment events
- **All Services**: Audit events

### Called by:
- **Dashboard/Frontend**: For analytics queries
- **Admin Tools**: For reporting

## Service Dependencies

- PostgreSQL database
- RabbitMQ message broker

## Ports

- **Service**: 8082
- **Database**: 5432 (internal only)
- **RabbitMQ**: 5672 (internal)

## Health Check

```bash
curl http://localhost:8082/internal/health
```

Returns:
```json
{
  "status": "healthy",
  "database": "connected",
  "rabbitmq": "connected"
}
```

## Performance Optimization

- Database indexing on frequently queried fields
- Connection pooling
- Batch insertion for events
- Goroutine-based concurrent processing
- Efficient JSON handling with JSONB
- Time-series optimizations

## Monitoring

Expose metrics for:
- Events processed per second
- Message queue depth
- Database query performance
- API response times
- Error rates

## Data Retention

Implement data retention policies:
- Raw events: 90 days
- Aggregated metrics: 1 year
- Summary reports: 5 years

```sql
-- Example retention cleanup
DELETE FROM events WHERE timestamp < NOW() - INTERVAL '90 days';
```

## Security Notes

- Sanitize event data before storage
- Implement access control for analytics endpoints
- Validate input data
- Use prepared statements
- Secure database credentials
- Rate limiting on API endpoints

## Future Enhancements

- Real-time dashboards
- Machine learning insights
- Predictive analytics
- Custom report generation
- Data export (CSV, JSON)
- Advanced filtering and grouping
- Time-series optimization with TimescaleDB
- Data visualization API
- Scheduled reports
- Alerting based on metrics

