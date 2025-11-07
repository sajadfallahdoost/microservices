# Invoice Service

## Overview

Django-based microservice for generating invoices/factors for delivered orders. Aggregates data from Order, Product, and Auth services to create comprehensive tax-calculated invoices.

## Technology Stack

- **Framework**: Django 4.2 + Django REST Framework
- **Database**: PostgreSQL 15
- **Server**: Gunicorn with 4 workers
- **API Docs**: drf-yasg (Swagger/OpenAPI)
- **Port**: 8085

## Features

- ✅ Generate invoices for delivered orders only
- ✅ Automatic invoice number generation (INV-YYYYMMDDHHMMSS-orderid)
- ✅ Tax calculation (10%)
- ✅ Duplicate invoice prevention
- ✅ Service orchestration (calls Order, Product, Auth services)
- ✅ Comprehensive error handling
- ✅ Admin interface
- ✅ REST API with Swagger documentation
- ✅ PostgreSQL database with transaction support

## Quick Start

### Using Docker (Recommended)

```bash
# Start the invoice service with its dependencies
docker-compose --profile invoice up -d

# Check service health
curl http://localhost:8085/api/health/

# View logs
docker-compose logs -f invoice

# Stop the service
docker-compose --profile invoice down
```

### Local Development

```bash
cd services/invoice

# Install dependencies
pip install -r requirements.txt

# Set environment variables
export DATABASE_HOST=localhost
export DATABASE_PORT=5432
export DATABASE_NAME=invoicedb
export DATABASE_USER=invoiceuser
export DATABASE_PASSWORD=invoicepass
export AUTH_SERVICE_URL=http://localhost:8000
export ORDER_SERVICE_URL=http://localhost:8001
export PRODUCT_SERVICE_URL=http://localhost:8080

# Run migrations
python manage.py makemigrations
python manage.py migrate

# Create superuser (optional)
python manage.py createsuperuser

# Run development server
python manage.py runserver 8085
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_HOST` | PostgreSQL host | `postgres-invoice-invoice` |
| `DATABASE_PORT` | PostgreSQL port | `5432` |
| `DATABASE_NAME` | Database name | `invoicedb` |
| `DATABASE_USER` | Database user | `invoiceuser` |
| `DATABASE_PASSWORD` | Database password | `invoicepass` |
| `AUTH_SERVICE_URL` | Auth service URL | `http://auth:8000` |
| `ORDER_SERVICE_URL` | Order service URL | `http://order:8001` |
| `PRODUCT_SERVICE_URL` | Product service URL | `http://product:8080` |
| `DJANGO_SUPERUSER_USERNAME` | Auto-create superuser username | Optional |
| `DJANGO_SUPERUSER_EMAIL` | Auto-create superuser email | Optional |
| `DJANGO_SUPERUSER_PASSWORD` | Auto-create superuser password | Optional |

## API Endpoints

### Generate Invoice
```bash
GET /api/invoices/generate/?order_id=<order_id>
```

Generates an invoice for a delivered order by calling:
1. **Order Service** - verify order status is "delivered"
2. **Product Service** - get detailed product information  
3. **Auth Service** - get customer/user details

**Example:**
```bash
curl "http://localhost:8085/api/invoices/generate/?order_id=abc-123"
```

**Response (201 Created):**
```json
{
  "id": 1,
  "invoice_number": "INV-20250103120000-abc123",
  "order_id": "abc-123",
  "user_name": "john_doe",
  "subtotal": "1299.99",
  "tax": "130.00",
  "total_amount": "1429.99",
  "status": "issued",
  "items": [...]
}
```

### List Invoices
```bash
GET /api/invoices/
```

Optional filters: `?user_id=1` or `?order_id=abc-123`

### Get Invoice by Number
```bash
GET /api/invoices/<invoice_number>/
```

### Health Check
```bash
GET /api/health/
```

## Service Architecture

The Invoice Service acts as an orchestrator/aggregator:

```
Client
  ↓
Invoice Service
  ├→ Order Service (get order + verify "delivered")
  ├→ Product Service (get product details)
  └→ Auth Service (get user info)
  ↓
Generate Invoice
  ↓
Save to PostgreSQL
  ↓
Return Invoice
```

**Important:** Invoices can only be generated for orders with status = `delivered`

## Database Schema

### Invoice Model
- `invoice_number` - Unique identifier (e.g., INV-20250103120000-abc123)
- `order_id` - Reference to order (indexed)
- `user_id`, `user_name`, `user_email` - Cached user info
- `order_status`, `order_date` - Cached order info
- `subtotal`, `tax`, `total_amount` - Calculated financials
- `status` - Invoice status (draft/issued/paid/cancelled)
- `created_at`, `updated_at` - Timestamps

### InvoiceItem Model
- `invoice` - Foreign key to Invoice
- `product_id`, `product_name`, `product_description` - Cached product info
- `quantity`, `unit_price`, `line_total` - Line item details

## Tax Calculation

- **Subtotal** = Sum of (quantity × unit_price) for all items
- **Tax** = Subtotal × 10%
- **Total** = Subtotal + Tax

All amounts rounded to 2 decimal places.

## API Documentation

- **Swagger UI**: http://localhost:8085/swagger/
- **ReDoc**: http://localhost:8085/redoc/
- **Admin Interface**: http://localhost:8085/admin/

## Admin Interface

Access Django admin at: `http://localhost:8085/admin/`

To create a superuser:
```bash
docker-compose exec invoice python manage.py createsuperuser
```

Or set environment variables for automatic creation:
```bash
DJANGO_SUPERUSER_USERNAME=admin
DJANGO_SUPERUSER_EMAIL=admin@example.com
DJANGO_SUPERUSER_PASSWORD=admin123
```

## Testing

### Automated Test Script
```bash
# Linux/Mac
bash scripts/test_invoice_flow.sh

# Windows PowerShell
powershell -ExecutionPolicy Bypass -File scripts/test_invoice_flow.ps1
```

The script performs:
1. Create test user
2. Create test product
3. Create order
4. Try to generate invoice (fails - not delivered)
5. Update order to "delivered"
6. Generate invoice successfully
7. Retrieve invoice
8. Test duplicate prevention

### Manual Testing
```bash
# Health check
curl http://localhost:8085/api/health/

# Generate invoice
curl "http://localhost:8085/api/invoices/generate/?order_id=YOUR_ORDER_ID"
```

## Troubleshooting

### "Order not found" error
```bash
# Verify order exists
curl http://localhost:8001/api/v1/orders/YOUR_ORDER_ID
```

### "Order status must be 'delivered'" error
```bash
# Update order status
curl -X PATCH http://localhost:8001/api/v1/orders/YOUR_ORDER_ID \
  -H "Content-Type: application/json" \
  -d '{"status": "delivered"}'
```

### Service communication errors
```bash
# Check if all services are running
docker-compose ps

# Check service logs
docker-compose logs invoice
docker-compose logs order
docker-compose logs product
docker-compose logs auth
```

### Database connection issues
```bash
# Check PostgreSQL
docker-compose ps postgres-invoice-invoice
docker-compose logs postgres-invoice-invoice
```

## Development Commands

```bash
# Create migrations
docker-compose exec invoice python manage.py makemigrations

# Apply migrations
docker-compose exec invoice python manage.py migrate

# Create superuser
docker-compose exec invoice python manage.py createsuperuser

# Django shell
docker-compose exec invoice python manage.py shell

# Collect static files
docker-compose exec invoice python manage.py collectstatic

# Run tests
docker-compose exec invoice python manage.py test
```

## Integration with Other Services

### Calls to Other Services:
- **Order Service** (Port 8001): Get order details and verify status
- **Product Service** (Port 8080): Get product information
- **Auth Service** (Port 8000): Get user/customer details

### Called by:
- **Frontend/API Gateway**: For invoice generation
- **Admin Tools**: For invoice management

## Service Dependencies

- PostgreSQL database
- Order Service (for order data)
- Product Service (for product data)
- Auth Service (for user data)

## Ports

- **Service**: 8085
- **Database**: 5432 (internal only)

## Health Check

```bash
curl http://localhost:8085/api/health/
```

Returns:
```json
{
  "status": "ok",
  "service": "invoice"
}
```

## Security Notes

- Validate order_id parameter
- Implement authentication for invoice endpoints
- Secure inter-service communication
- Use environment variables for secrets
- Regular security updates

## Performance

- Gunicorn with 4 workers
- Database connection pooling
- Cached user/product data in invoice
- Efficient Django ORM queries
- Transaction management for data integrity

## Future Enhancements

- PDF invoice generation
- Email invoice to customer
- Multiple tax rates support
- Discount/coupon integration
- Payment tracking
- Invoice cancellation/void
- Recurring invoices
- Multi-currency support

For comprehensive documentation, see [docs/INVOICE_SERVICE.md](../../docs/INVOICE_SERVICE.md)

