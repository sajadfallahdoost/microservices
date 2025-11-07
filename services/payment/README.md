# Payment Service

## Overview

C# ASP.NET Core-based payment service providing payment processing with a mock gateway, refund handling, and transaction logging using Oracle Database for enterprise-grade data management.

## Technology Stack

- **Framework**: ASP.NET Core 8.0
- **Language**: C# 12
- **Database**: Oracle Database XE
- **Port**: 8083 (external), 8080 (internal)

## Features

- Payment processing with mock gateway
- Payment capture and authorization
- Refund handling
- Transaction logging
- Payment status tracking
- RESTful API

## Quick Start

### Using Docker (Recommended)

```bash
# Start the service
docker-compose --profile payment up -d

# Check service health (wait ~60s for Oracle to initialize)
curl http://localhost:8083/health

# View logs
docker-compose logs -f payment

# Stop the service
docker-compose --profile payment down
```

### Local Development

```bash
cd services/payment

# Restore dependencies
dotnet restore

# Set environment variables
export ORACLE_CONN="User Id=oracleuser;Password=oraclepass;Data Source=localhost:1521/XEPDB1;"

# Run the service
dotnet run --project Payment.Api

# Or with hot reload
dotnet watch run --project Payment.Api
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `ORACLE_CONN` | Oracle connection string | Required |

**Connection String Format:**
```
User Id=<user>;Password=<pass>;Data Source=<host>:<port>/<service>;
```

## API Endpoints

### Create Payment
```bash
POST /api/v1/payments
Content-Type: application/json

{
  "order_id": "abc123-def456-ghi789",
  "user_id": "1",
  "amount": 1299.99,
  "currency": "USD",
  "payment_method": "credit_card"
}
```

**Response (201 Created):**
```json
{
  "id": "pay_123456",
  "order_id": "abc123-def456-ghi789",
  "user_id": "1",
  "amount": 1299.99,
  "currency": "USD",
  "status": "pending",
  "payment_method": "credit_card",
  "created_at": "2024-01-15T10:40:00Z"
}
```

### Get Payment Details
```bash
GET /api/v1/payments/:id
```

### Capture Payment
```bash
POST /api/v1/payments/:id/capture
Content-Type: application/json

{
  "amount": 1299.99
}
```

**Response (200 OK):**
```json
{
  "id": "pay_123456",
  "status": "captured",
  "captured_amount": 1299.99,
  "captured_at": "2024-01-15T10:45:00Z"
}
```

### Refund Payment
```bash
POST /api/v1/payments/:id/refund
Content-Type: application/json

{
  "amount": 1299.99,
  "reason": "Customer request"
}
```

**Response (200 OK):**
```json
{
  "id": "refund_789012",
  "payment_id": "pay_123456",
  "amount": 1299.99,
  "status": "refunded",
  "reason": "Customer request",
  "refunded_at": "2024-01-15T11:00:00Z"
}
```

### Health Check
```bash
GET /health
```

## Database Schema

### Payment Table
- `Id` (Primary Key, UUID)
- `OrderId` (String, Indexed)
- `UserId` (String, Indexed)
- `Amount` (Decimal)
- `Currency` (String)
- `Status` (String: pending, authorized, captured, failed, refunded)
- `PaymentMethod` (String)
- `TransactionId` (String, Unique)
- `CreatedAt` (Timestamp)
- `UpdatedAt` (Timestamp)

### Refund Table
- `Id` (Primary Key, UUID)
- `PaymentId` (Foreign Key → Payment)
- `Amount` (Decimal)
- `Reason` (String)
- `Status` (String)
- `CreatedAt` (Timestamp)

## Payment States

```
pending → authorized → captured
         ↓
       failed
         
captured → refunded
```

## Building

```bash
# Build solution
dotnet build

# Build for production
dotnet publish -c Release -o ./publish

# Run tests
dotnet test

# Build Docker image
docker build -t payment-service .
```

## Testing

```bash
# Run all tests
dotnet test

# With coverage
dotnet test /p:CollectCoverage=true /p:CoverageReporter=html

# Run specific test project
dotnet test Payment.Tests
```

## API Documentation

- **Swagger UI**: http://localhost:8083/swagger (when available)
- **OpenAPI spec**: http://localhost:8083/swagger/v1/swagger.json

## Troubleshooting

### Oracle connection errors
```bash
# Check if Oracle is running (takes ~60s to initialize)
docker-compose ps oracle-payment

# Check logs
docker-compose logs oracle-payment

# Wait for Oracle to be ready
docker-compose exec oracle-payment healthcheck.sh
```

### Connection string issues
- Ensure service name is correct (usually XEPDB1 for XE edition)
- Verify user has been created
- Check network connectivity

### Slow startup
- Oracle Database takes 30-60 seconds to fully initialize
- The entrypoint script waits for Oracle to be ready
- Be patient on first startup

## Development Commands

```bash
# Add package
dotnet add package <PackageName>

# Update packages
dotnet restore

# Format code
dotnet format

# Database migrations (Entity Framework)
dotnet ef migrations add InitialCreate
dotnet ef database update

# Clean build artifacts
dotnet clean
```

## Integration with Other Services

### Called by Other Services:
- **Order Service**: To process payments for orders
- **Frontend**: For payment processing

### Publishes Events to:
- **Notification Service**: Payment confirmations and failures
- **Analytics Service**: Payment metrics

## Service Dependencies

- Oracle Database (transaction data)
- RabbitMQ (future - for event publishing)

## Ports

- **Service**: 8083 (external), 8080 (internal container)
- **Database**: 1521 (internal only)

## Health Check

```bash
curl http://localhost:8083/health
```

Returns:
```json
{
  "status": "healthy",
  "database": "connected"
}
```

## Security Notes

- Never log sensitive payment data
- Use PCI-DSS compliant practices
- Implement encryption for sensitive data
- Use HTTPS in production
- Secure API keys and secrets
- Regular security audits
- Implement rate limiting
- Use strong authentication

## Mock Payment Gateway

This service uses a mock payment gateway for development/testing:
- All payments automatically succeed after a short delay
- No real payment processing occurs
- Useful for testing the complete flow

In production, integrate with real payment gateways:
- Stripe
- PayPal
- Square
- Braintree

## Performance

- Connection pooling for Oracle Database
- Async/await patterns throughout
- Efficient data access with Oracle
- Transaction isolation levels configured appropriately

## Monitoring

Metrics to track:
- Payment success rate
- Payment processing time
- Refund rate
- Failed payment reasons
- Transaction volume

## Future Enhancements

- Real payment gateway integration
- Multiple payment methods (PayPal, Apple Pay, etc.)
- Recurring payments
- Split payments
- Payment webhooks
- Fraud detection
- 3D Secure support
- Multi-currency support

