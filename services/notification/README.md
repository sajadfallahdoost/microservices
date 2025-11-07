# Notification Service

## Overview

Node.js + TypeScript-based notification service consuming events from RabbitMQ to send email/SMS notifications for order and payment events.

## Technology Stack

- **Runtime**: Node.js 20
- **Language**: TypeScript
- **Message Queue**: RabbitMQ (Consumer)
- **Port**: 8070

## Features

- Event-driven architecture
- RabbitMQ message consumption
- Email notifications
- SMS notifications (future)
- Order event handling
- Payment event handling
- Notification history

## Quick Start

### Using Docker (Recommended)

```bash
# Start the service
docker-compose --profile notification up -d

# Check service health
curl http://localhost:8070/health

# View logs
docker-compose logs -f notification

# Stop the service
docker-compose --profile notification down
```

### Local Development

```bash
cd services/notification

# Install dependencies
npm install

# Build TypeScript
npm run build

# Set environment variables
export AMQP_URL=amqp://guest:guest@localhost:5672/
export SMTP_HOST=smtp.gmail.com
export SMTP_PORT=587
export FROM_EMAIL=noreply@example.com

# Run in development mode
npm run dev

# Run in production mode
npm start
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `AMQP_URL` | RabbitMQ connection URL | Required |
| `SMTP_HOST` | SMTP server host | `smtp.gmail.com` |
| `SMTP_PORT` | SMTP server port | `587` |
| `FROM_EMAIL` | Sender email address | Required |
| `SMTP_USER` | SMTP username | Optional |
| `SMTP_PASS` | SMTP password | Optional |

## Events Consumed

### order.created
Sends order confirmation email to customer.

**Event Payload:**
```json
{
  "order_id": "abc123",
  "user_id": "1",
  "user_email": "customer@example.com",
  "total_amount": 1299.99,
  "items": [...]
}
```

### order.status_changed
Sends order status update email.

**Event Payload:**
```json
{
  "order_id": "abc123",
  "user_id": "1",
  "user_email": "customer@example.com",
  "old_status": "pending",
  "new_status": "shipped"
}
```

### order.cancelled
Sends order cancellation notification.

**Event Payload:**
```json
{
  "order_id": "abc123",
  "user_id": "1",
  "user_email": "customer@example.com",
  "reason": "Customer request"
}
```

### payment.succeeded
Sends payment confirmation.

**Event Payload:**
```json
{
  "payment_id": "pay_123",
  "order_id": "abc123",
  "user_email": "customer@example.com",
  "amount": 1299.99
}
```

### payment.failed
Sends payment failure notification.

**Event Payload:**
```json
{
  "payment_id": "pay_123",
  "order_id": "abc123",
  "user_email": "customer@example.com",
  "reason": "Insufficient funds"
}
```

## API Endpoints

### Health Check
```bash
GET /health
```

**Response:**
```json
{
  "status": "healthy",
  "rabbitmq": "connected"
}
```

## Building

```bash
# Install dependencies
npm install

# Build TypeScript
npm run build

# Type check
npm run type-check

# Lint code
npm run lint

# Format code
npm run format

# Build Docker image
docker build -t notification-service .
```

## Testing

```bash
# Run tests
npm test

# Run with coverage
npm run test:coverage

# Watch mode
npm run test:watch
```

## Email Templates

The service uses customizable email templates for different notification types:

- Order confirmation
- Order status update
- Order cancellation
- Payment confirmation
- Payment failure

Templates are located in `src/templates/` (if implemented).

## Troubleshooting

### RabbitMQ connection errors
```bash
# Check RabbitMQ
docker-compose ps rabbitmq-notification
docker-compose logs rabbitmq-notification

# Verify connection
docker-compose exec rabbitmq-notification rabbitmq-diagnostics ping
```

### SMTP errors
- Verify SMTP credentials
- Check SMTP server allows connections
- For Gmail: Enable "Less secure app access" or use App Password
- Check firewall settings

### Messages not being consumed
- Verify queue bindings in RabbitMQ management UI
- Check exchange and routing key configuration
- Ensure service is connected to RabbitMQ
- Check service logs for errors

## Development Commands

```bash
# Install dependencies
npm install

# Development with hot reload
npm run dev

# Build TypeScript
npm run build

# Start production server
npm start

# Lint
npm run lint

# Format code
npm run format

# Type check
npm run type-check
```

## Configuration

### package.json scripts
```json
{
  "scripts": {
    "dev": "ts-node-dev --respawn src/index.ts",
    "build": "tsc",
    "start": "node dist/index.js",
    "test": "jest",
    "lint": "eslint src/**/*.ts",
    "format": "prettier --write src/**/*.ts"
  }
}
```

## Integration with Other Services

### Consumes Events From:
- **Order Service**: Order lifecycle events
- **Payment Service**: Payment status events

### Service Dependencies:
- RabbitMQ message broker
- SMTP server (for email)

## Ports

- **Service**: 8070
- **RabbitMQ**: 5672 (internal), 15672 (management)

## Health Check

```bash
curl http://localhost:8070/health
```

## Security Notes

- Store SMTP credentials securely
- Use environment variables for sensitive data
- Implement rate limiting for notifications
- Validate email addresses
- Sanitize notification content
- Use TLS for SMTP connections

## Performance

- Async message processing
- Connection pooling for SMTP
- Batch processing for high volume
- Error retry mechanism
- Dead letter queue for failed messages

## Monitoring

Metrics to track:
- Messages processed per second
- Email delivery success rate
- Average processing time
- Failed delivery count
- Queue depth

## Future Enhancements

- SMS notifications (Twilio, AWS SNS)
- Push notifications
- In-app notifications
- Notification preferences per user
- Template customization
- Multi-language support
- Notification scheduling
- Delivery tracking
- Notification history API

