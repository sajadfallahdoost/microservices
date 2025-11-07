# Invoice Service Documentation

## Overview

The **Invoice Service** is a Django-based microservice that generates invoices/factors for delivered orders. It aggregates data from three other services to create complete, tax-calculated invoices with all necessary customer and product information.

### Service Integration

The Invoice Service communicates with:
1. **Order Service** (Port 8001) - Get order details and verify order is delivered
2. **Product Service** (Port 8080) - Get detailed product information for each item
3. **Auth Service** (Port 8000) - Get user/customer details

## Quick Start

### Starting the Service

```bash
# Start the invoice service with Docker Compose
docker-compose --profile invoice up -d

# Check if it's running
curl http://localhost:8085/api/health/
```

**Expected response:**
```json
{
  "status": "ok",
  "service": "invoice"
}
```

### Prerequisites

Before generating an invoice, you need:
- ✅ A registered user (from Auth Service)
- ✅ Created products (from Product Service)
- ✅ An order with status = **"delivered"** (from Order Service)

## Architecture

```
┌─────────────────┐
│  Invoice Service│
│   (Django)      │
│   Port: 8085    │
└────────┬────────┘
         │
         ├─────────► Order Service (Port 8001)
         │          - Get order details
         │          - Verify order status = "delivered"
         │
         ├─────────► Product Service (Port 8080)
         │          - Get product details for each item
         │
         └─────────► Auth Service (Port 8000)
                    - Get user information
```

## Features

- ✅ Generate invoices for **delivered orders only**
- ✅ Aggregate data from multiple microservices
- ✅ Calculate subtotal, tax (10%), and total amounts
- ✅ Store invoices in PostgreSQL database
- ✅ REST API with Swagger documentation
- ✅ Prevent duplicate invoice generation
- ✅ Admin interface for invoice management

## API Endpoints

### 1. Generate Invoice (Main Endpoint)

**GET** `/api/invoices/generate/?order_id=<order_id>`

Generates an invoice for a delivered order by calling all three external services.

**Query Parameters:**
- `order_id` (required): The order ID to generate invoice for

**Example Usage:**
```bash
# Replace ORDER_ID with your actual order ID
curl "http://localhost:8085/api/invoices/generate/?order_id=ORDER_ID"
```

**Response (201 Created):**
```json
{
  "id": 1,
  "invoice_number": "INV-20250103120000-abc12345",
  "order_id": "abc12345-def6-7890-ghij-klmnopqrstuv",
  "user_id": "1",
  "user_name": "john_doe",
  "user_email": "john@example.com",
  "order_status": "delivered",
  "order_date": "2025-01-03T10:00:00Z",
  "subtotal": "2599.98",
  "tax": "260.00",
  "total_amount": "2859.98",
  "status": "issued",
  "items": [
    {
      "id": 1,
      "product_id": "507f1f77bcf86cd799439011",
      "product_name": "Laptop",
      "product_description": "High-performance laptop",
      "quantity": 2,
      "unit_price": "1299.99",
      "line_total": "2599.98"
    }
  ],
  "created_at": "2025-01-03T12:00:00Z",
  "updated_at": "2025-01-03T12:00:00Z"
}
```

**Error Responses:**
- `400 Bad Request`: Order is not delivered or order_id missing
- `404 Not Found`: Order not found
- `500 Internal Server Error`: Service communication error

### 2. List Invoices

**GET** `/api/invoices/`

List all invoices with optional filters.

**Query Parameters:**
- `user_id` (optional): Filter by user
- `order_id` (optional): Filter by order

**Examples:**
```bash
# List all invoices
curl "http://localhost:8085/api/invoices/"

# Filter by user
curl "http://localhost:8085/api/invoices/?user_id=1"

# Filter by order
curl "http://localhost:8085/api/invoices/?order_id=abc12345"
```

### 3. Get Invoice Details

**GET** `/api/invoices/<invoice_number>/`

Retrieve a specific invoice by its invoice number.

**Example:**
```bash
curl "http://localhost:8085/api/invoices/INV-20250103120000-abc12345/"
```

### 4. Health Check

**GET** `/api/health/`

Check if the service is running.

**Response:**
```json
{
  "status": "ok",
  "service": "invoice"
}
```

## Service Communication Flow

```
Client Request
    │
    ▼
┌─────────────────────┐
│ Invoice Service     │
│ GET /api/invoices/  │
│     generate/       │
└──────────┬──────────┘
           │
           ├─── 1. GET /api/orders/{id} ────────► Order Service
           │         ◄──────────────────────────  (order details + status)
           │
           ├─── 2. GET /api/users/{id} ─────────► Auth Service
           │         ◄──────────────────────────  (user info)
           │
           ├─── 3. GET /api/products/{id} ──────► Product Service
           │         ◄──────────────────────────  (product details)
           │         (repeated for each item)
           │
           ▼
      Generate Invoice
      Calculate Totals
      Save to Database
           │
           ▼
      Return Invoice JSON
```

## Database Schema

### Invoice Model
- `invoice_number`: Unique invoice identifier (e.g., INV-20250103120000-abc12345)
- `order_id`: Reference to order (indexed)
- `user_id`, `user_name`, `user_email`: Cached user info
- `order_status`, `order_date`: Cached order info
- `subtotal`, `tax`, `total_amount`: Financial calculations
- `status`: Invoice status (draft/issued/paid/cancelled)
- `created_at`, `updated_at`: Timestamps

### InvoiceItem Model
- `invoice`: Foreign key to Invoice
- `product_id`, `product_name`, `product_description`: Cached product info
- `quantity`, `unit_price`, `line_total`: Line item calculations
- `created_at`: Timestamp

## Tax Calculation

- **Subtotal** = Sum of (quantity × unit_price) for all items
- **Tax** = Subtotal × 10%
- **Total** = Subtotal + Tax

All amounts are rounded to 2 decimal places.

## Setup and Deployment

### Environment Variables

Create environment variables for the service:

```bash
# Invoice Service Database
INVOICE_DB_HOST=postgres-invoice-invoice
INVOICE_DB_PORT=5432
INVOICE_DB_NAME=invoicedb
INVOICE_DB_USER=invoiceuser
INVOICE_DB_PASSWORD=invoicepass

# Service URLs
AUTH_SERVICE_URL=http://auth:8000
ORDER_SERVICE_URL=http://order:8001
PRODUCT_SERVICE_URL=http://product:8080
```

### Using Docker Compose

```bash
# Build and start the invoice service with dependencies
docker-compose --profile invoice up -d

# View logs
docker-compose logs -f invoice

# Stop the service
docker-compose --profile invoice down
```

### Running Standalone (Development)

```bash
cd services/invoice

# Install dependencies
pip install -r requirements.txt

# Set environment variables
export DATABASE_HOST=localhost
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

## Complete Workflow Example

### Step 1: Create a User (Auth Service)
```bash
curl -X POST http://localhost:8000/api/users/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "testpass123",
    "password_confirm": "testpass123",
    "role": "customer"
  }'
```

Response will include user ID.

### Step 2: Create Products (Product Service)
```bash
curl -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 999.99,
    "stock": 10,
    "category": "Electronics"
  }'
```

Response will include product ID (MongoDB ObjectID).

### Step 3: Create an Order (Order Service)
```bash
curl -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "1",
    "items": [
      {
        "product_id": "507f1f77bcf86cd799439011",
        "product_name": "Laptop",
        "quantity": 1,
        "unit_price": 999.99
      }
    ]
  }'
```

Response will include order ID.

### Step 4: Update Order Status to Delivered
```bash
curl -X PATCH http://localhost:8001/api/v1/orders/{order_id} \
  -H "Content-Type: application/json" \
  -d '{
    "status": "delivered"
  }'
```

### Step 5: Generate Invoice
```bash
curl -X GET "http://localhost:8085/api/invoices/generate/?order_id={order_id}"
```

This will:
1. Call Order Service to verify order is delivered
2. Call Product Service to get product details
3. Call Auth Service to get user details
4. Generate and return the invoice

## Admin Interface

Access the Django admin at `http://localhost:8085/admin/`

Features:
- View all invoices
- Search by invoice number, order ID, user
- Filter by status, date
- View invoice items inline
- Cannot edit calculated fields

To create a superuser:
```bash
docker-compose exec invoice python manage.py createsuperuser
```

## API Documentation

### Swagger UI
`http://localhost:8085/swagger/`

### ReDoc
`http://localhost:8085/redoc/`

## Error Handling

The service handles various error scenarios:

1. **Order not found**: Returns 404 from Order Service
2. **Order not delivered**: Returns 400 with message "Cannot generate invoice. Order status is 'pending', but must be 'delivered'"
3. **User service unavailable**: Uses fallback user data
4. **Product service unavailable**: Uses basic product info from order
5. **Duplicate invoice**: Returns existing invoice (200 OK) instead of creating new one

## Through API Gateway

If you're using the API Gateway (port 8080):

```bash
curl "http://localhost:8080/invoices/api/invoices/generate/?order_id=ORDER_ID"
```

## Troubleshooting

### "Order not found"
- Verify the order exists in the Order Service
- Check: `curl http://localhost:8001/api/v1/orders/YOUR_ORDER_ID`

### "Order status must be 'delivered'"
- Update order status: 
```bash
curl -X PATCH http://localhost:8001/api/v1/orders/YOUR_ORDER_ID \
  -H "Content-Type: application/json" \
  -d '{"status": "delivered"}'
```

### Service not responding
- Check if all services are running:
```bash
docker-compose ps
```

- Check logs:
```bash
docker-compose logs invoice
```

### Cannot connect to other services
Ensure all services are running and on the same Docker network:
```bash
docker-compose ps
```

### Database connection issues
Check database environment variables and ensure PostgreSQL is running:
```bash
docker-compose logs postgres-invoice-invoice
```

## Technical Details

- **Framework**: Django 4.2 with Django REST Framework
- **Database**: PostgreSQL
- **HTTP Client**: Python `requests` library
- **API Documentation**: drf-yasg (Swagger/OpenAPI)
- **Server**: Gunicorn with 4 workers
- **Port**: 8085

## Ports Reference

| Service  | Port |
|----------|------|
| Auth     | 8000 |
| Order    | 8001 |
| Product  | 8080 |
| Payment  | 8083 |
| Invoice  | 8085 |
| Gateway  | 8080 |

## Testing

### Automated Test Script

**On Linux/Mac:**
```bash
bash scripts/test_invoice_flow.sh
```

**On Windows PowerShell:**
```powershell
powershell -ExecutionPolicy Bypass -File scripts/test_invoice_flow.ps1
```

This script will:
1. Create a test user
2. Create a test product
3. Create an order
4. Try to generate invoice (will fail - not delivered)
5. Update order to "delivered" status
6. Generate invoice successfully
7. Retrieve the invoice
8. Test duplicate prevention

## Important Notes

⚠️ **Invoice generation will FAIL if:**
- Order ID doesn't exist
- Order status is NOT "delivered"
- Order service is not running

✅ **Duplicate Prevention:**
If you call the generate endpoint with the same order_id twice, it will return the existing invoice instead of creating a duplicate.

## Future Enhancements

Potential improvements:
- [ ] Add PDF generation for invoices
- [ ] Email invoice to customer
- [ ] Support multiple tax rates
- [ ] Add discount/coupon support
- [ ] Implement invoice templates
- [ ] Add payment tracking
- [ ] Support invoice cancellation/refunds
- [ ] Add async/background processing for invoice generation
- [ ] Implement caching for frequently accessed data
- [ ] Add authentication/authorization

