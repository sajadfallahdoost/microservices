# Product Catalog Service

## Overview

Go-based product catalog service providing CRUD operations for products, inventory management, and vendor product management using MongoDB for flexible document storage.

## Technology Stack

- **Language**: Go 1.22
- **Framework**: Fiber (high-performance web framework)
- **Database**: MongoDB 6
- **Port**: 8080

## Features

- Product CRUD operations
- Inventory management
- Vendor product associations
- Category management
- Fast product search and filtering
- RESTful API with Swagger documentation

## Quick Start

### Using Docker (Recommended)

```bash
# Start the service
docker-compose --profile product up -d

# Check service health
curl http://localhost:8080/internal/health

# View logs
docker-compose logs -f product

# Stop the service
docker-compose --profile product down
```

### Local Development

```bash
cd services/product

# Install dependencies
go mod download

# Set environment variables
export MONGO_HOST=localhost
export MONGO_PORT=27017
export MONGO_DB=productdb
export MONGO_USER=mongouser
export MONGO_PASSWORD=mongopass

# Run the service
go run cmd/server/main.go
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `MONGO_HOST` | MongoDB host | `mongo-product` |
| `MONGO_PORT` | MongoDB port | `27017` |
| `MONGO_DB` | Database name | `productdb` |
| `MONGO_USER` | MongoDB username | `mongouser` |
| `MONGO_PASSWORD` | MongoDB password | `mongopass` |

## API Endpoints

### Create Product
```bash
POST /products
Content-Type: application/json

{
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 1299.99,
  "category": "Electronics",
  "vendor_id": "vendor123",
  "inventory": 50
}
```

**Response (201 Created):**
```json
{
  "id": "65f1234567890abcdef12345",
  "name": "Laptop",
  "description": "High-performance laptop",
  "price": 1299.99,
  "category": "Electronics",
  "vendor_id": "vendor123",
  "inventory": 50,
  "created_at": "2024-01-15T10:30:00Z",
  "updated_at": "2024-01-15T10:30:00Z"
}
```

### List Products
```bash
GET /products
```

### Get Product by ID
```bash
GET /products/:id
```

### Update Product
```bash
PUT /products/:id
Content-Type: application/json

{
  "name": "Updated Laptop",
  "price": 1199.99,
  "inventory": 45
}
```

### Delete Product
```bash
DELETE /products/:id
```

### Health Check
```bash
GET /internal/health
```

## Database Schema

### Product Document
```json
{
  "_id": "ObjectId",
  "name": "string",
  "description": "string",
  "price": "float64",
  "category": "string",
  "vendor_id": "string",
  "inventory": "int",
  "created_at": "timestamp",
  "updated_at": "timestamp"
}
```

## Building

```bash
# Build binary
go build -o product ./cmd/server

# Build Docker image
docker build -t product-service .

# Run tests
go test ./...

# Run with coverage
go test -cover ./...
```

## API Documentation

- **Swagger UI**: http://localhost:8080/swagger
- **Swagger JSON**: http://localhost:8080/swagger/doc.json

## Admin Interface

The service includes a basic admin interface:
- **Admin UI**: http://localhost:8080/admin

## Performance

- Built with Go for high performance
- Multi-stage Docker build for minimal image size
- MongoDB for fast document retrieval
- Efficient connection pooling

## Testing

```bash
# Unit tests
go test ./internal/...

# Integration tests
go test ./... -tags=integration

# Benchmark tests
go test -bench=. ./...
```

## Troubleshooting

### MongoDB connection errors
```bash
# Check if MongoDB is running
docker-compose ps mongo-product

# Check logs
docker-compose logs mongo-product

# Test connection
docker-compose exec mongo-product mongosh -u mongouser -p mongopass
```

### Build errors
```bash
# Clean module cache
go clean -modcache

# Re-download dependencies
go mod download

# Rebuild
go build -o product ./cmd/server
```

## Development Commands

```bash
# Format code
go fmt ./...

# Lint code
golangci-lint run

# Generate swagger docs
swag init -g cmd/server/main.go

# Run with hot reload (using air)
air
```

## Integration with Other Services

This service is called by:
- **Invoice Service**: To get product details for invoices
- **Order Service**: To validate product IDs and prices
- **Frontend**: For product catalog display

## Service Dependencies

- MongoDB database
- None (standalone service)

## Ports

- **Service**: 8080
- **Database**: 27017 (internal only)

## Health Check

```bash
curl http://localhost:8080/internal/health
```

Returns:
```json
{
  "status": "healthy",
  "database": "connected"
}
```

## Security Notes

- Validate all input data
- Use environment variables for sensitive data
- Implement rate limiting in production
- Add authentication middleware for protected endpoints
- Regular dependency updates

## Monitoring

The service exposes metrics compatible with Prometheus:
- Request count and duration
- Database connection status
- Error rates

## Future Enhancements

- Product image upload
- Advanced search with filters
- Product reviews and ratings
- Inventory alerts
- Batch operations
- Caching layer (Redis)

