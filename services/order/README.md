# Order Management Service

## Overview

FastAPI-based order management service providing shopping cart management (Redis), order creation and tracking (PostgreSQL), and event publishing to RabbitMQ for asynchronous communication with other services.

## Technology Stack

- **Framework**: Python FastAPI
- **Databases**: PostgreSQL (orders) + Redis (cart)
- **Message Queue**: RabbitMQ
- **Port**: 8001

## Features

- Shopping cart management with Redis
- Order creation and tracking
- Order status updates
- RabbitMQ event publishing
- Order history and filtering
- Real-time order processing
- Admin interface for order management

## Quick Start

### Using Docker (Recommended)

```bash
# Start the service
docker-compose --profile order up -d

# Check service health
curl http://localhost:8001/api/v1/internal/health

# View logs
docker-compose logs -f order

# Stop the service
docker-compose --profile order down
```

### Local Development

```bash
cd services/order

# Install dependencies
pip install -r requirements.txt

# Set environment variables
export DATABASE_HOST=localhost
export DATABASE_PORT=5432
export DATABASE_NAME=orderdb
export DATABASE_USER=orderuser
export DATABASE_PASSWORD=orderpass
export REDIS_HOST=localhost
export REDIS_PORT=6379
export AMQP_URL=amqp://guest:guest@localhost:5672/

# Run the service
python -m app.main
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_HOST` | PostgreSQL host | `postgres-order-order` |
| `DATABASE_PORT` | PostgreSQL port | `5432` |
| `DATABASE_NAME` | Database name | `orderdb` |
| `DATABASE_USER` | Database user | `orderuser` |
| `DATABASE_PASSWORD` | Database password | `orderpass` |
| `REDIS_HOST` | Redis host | `redis-order` |
| `REDIS_PORT` | Redis port | `6379` |
| `AMQP_URL` | RabbitMQ connection URL | Required |

## API Endpoints

### Cart Management

#### Add Item to Cart
```bash
POST /api/v1/carts/:user_id/items
Content-Type: application/json

{
  "product_id": "65f1234567890abcdef12345",
  "product_name": "Laptop",
  "quantity": 1,
  "unit_price": 1299.99
}
```

#### Get Cart
```bash
GET /api/v1/carts/:user_id
```

#### Remove Item from Cart
```bash
DELETE /api/v1/carts/:user_id/items/:product_id
```

#### Clear Cart
```bash
DELETE /api/v1/carts/:user_id
```

### Order Management

#### Create Order
```bash
POST /api/v1/orders
Content-Type: application/json

{
  "user_id": "1",
  "items": [
    {
      "product_id": "65f1234567890abcdef12345",
      "product_name": "Laptop",
      "quantity": 1,
      "unit_price": 1299.99
    }
  ]
}
```

**Response (201 Created):**
```json
{
  "id": "abc123-def456-ghi789",
  "user_id": "1",
  "status": "pending",
  "total_amount": 1299.99,
  "items": [
    {
      "id": 1,
      "product_id": "65f1234567890abcdef12345",
      "product_name": "Laptop",
      "quantity": 1,
      "unit_price": 1299.99
    }
  ],
  "created_at": "2024-01-15T10:35:00Z",
  "updated_at": "2024-01-15T10:35:00Z"
}
```

#### List Orders
```bash
GET /api/v1/orders?user_id=1
```

#### Get Order by ID
```bash
GET /api/v1/orders/:id
```

#### Update Order Status
```bash
PATCH /api/v1/orders/:id
Content-Type: application/json

{
  "status": "delivered"
}
```

**Status Options**: `pending`, `confirmed`, `shipped`, `delivered`, `cancelled`

#### Cancel Order
```bash
DELETE /api/v1/orders/:id
```

### Health Check
```bash
GET /api/v1/internal/health
```

## Database Schema

### Order Table
- `id` (UUID, Primary Key)
- `user_id` (String, Indexed)
- `status` (String: pending, confirmed, shipped, delivered, cancelled)
- `total_amount` (Decimal)
- `created_at` (Timestamp)
- `updated_at` (Timestamp)

### OrderItem Table
- `id` (Primary Key)
- `order_id` (Foreign Key → Order)
- `product_id` (String)
- `product_name` (String)
- `quantity` (Integer)
- `unit_price` (Decimal)

## RabbitMQ Events

### Events Published

#### order.created
```json
{
  "order_id": "abc123-def456-ghi789",
  "user_id": "1",
  "total_amount": 1299.99,
  "items": [...]
}
```

#### order.status_changed
```json
{
  "order_id": "abc123-def456-ghi789",
  "user_id": "1",
  "old_status": "pending",
  "new_status": "confirmed"
}
```

#### order.cancelled
```json
{
  "order_id": "abc123-def456-ghi789",
  "user_id": "1",
  "reason": "User requested cancellation"
}
```

## Admin Interface

Access the admin interface at: `http://localhost:8001/admin`

Features:
- View all orders
- Filter by status, user, date
- Update order status
- View order details and items

## API Documentation

- **Swagger UI**: http://localhost:8001/docs
- **ReDoc**: http://localhost:8001/redoc
- **OpenAPI JSON**: http://localhost:8001/openapi.json

## Testing

```bash
# Run tests
pytest

# With coverage
pytest --cov=app --cov-report=html

# Run specific test file
pytest tests/test_orders.py
```

## Troubleshooting

### Database connection errors
```bash
# Check PostgreSQL
docker-compose ps postgres-order-order
docker-compose logs postgres-order-order
```

### Redis connection errors
```bash
# Check Redis
docker-compose ps redis-order
docker-compose logs redis-order

# Test Redis connection
docker-compose exec redis-order redis-cli ping
```

### RabbitMQ connection errors
```bash
# Check RabbitMQ
docker-compose ps rabbitmq-order
docker-compose logs rabbitmq-order

# Access management UI
open http://localhost:15672
```

## Development Commands

```bash
# Install dev dependencies
pip install -r requirements-dev.txt

# Format code
black app/

# Lint code
flake8 app/
pylint app/

# Type checking
mypy app/
```

## Integration with Other Services

### Calls to Other Services:
- None currently (standalone)

### Called by Other Services:
- **Invoice Service**: To get order details for invoice generation
- **Frontend**: For order management

### Publishes Events to:
- **Notification Service**: Order confirmations and status updates
- **Analytics Service**: Order metrics and tracking

## Service Dependencies

- PostgreSQL database (order data)
- Redis (cart storage)
- RabbitMQ (event publishing)

## Ports

- **Service**: 8001
- **Database**: 5432 (internal only)
- **Redis**: 6379 (internal only)
- **RabbitMQ**: 5672 (internal), 15672 (management UI)

## Health Check

```bash
curl http://localhost:8001/api/v1/internal/health
```

Returns:
```json
{
  "status": "healthy",
  "database": "connected",
  "redis": "connected",
  "rabbitmq": "connected"
}
```

## Security Notes

- Validate user_id for cart and order operations
- Implement authentication middleware
- Sanitize all input data
- Use parameterized queries
- Rate limiting on cart operations

## Performance Optimization

- Redis for fast cart operations
- Database indexing on user_id and status
- Connection pooling for PostgreSQL
- Async operations with FastAPI
- Event-driven architecture with RabbitMQ

## Monitoring

Metrics exposed:
- Order creation rate
- Order status distribution
- Average order value
- Cart abandonment rate
- API response times

