# API Guide - Creating User, Product, and Order

This guide shows you how to create a user, product, and order via API calls, and how they connect through RabbitMQ.

## Services Overview

- **Auth Service** (Django): `http://localhost:8000`
- **Product Service** (Go): `http://localhost:8080`
- **Order Service** (FastAPI): `http://localhost:8001`
- **RabbitMQ**: `http://localhost:15672` (Management UI)

## Step 1: Create User (Django Auth Service)

### Register a new user:

```bash
curl -X POST http://localhost:8000/api/users/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "testpass123",
    "password2": "testpass123",
    "first_name": "Test",
    "last_name": "User",
    "role": "customer"
  }'
```

**Response:**
```json
{
  "id": 1,
  "username": "testuser",
  "email": "test@example.com",
  "first_name": "Test",
  "last_name": "User",
  "role": "customer"
}
```

### Login to get JWT token:

```bash
curl -X POST http://localhost:8000/api/users/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "testpass123"
  }'
```

**Response:**
```json
{
  "access": "eyJ0eXAiOiJKV1QiLCJhbGc...",
  "refresh": "eyJ0eXAiOiJKV1QiLCJhbGc..."
}
```

## Step 2: Create Product (Go Product Service)

```bash
curl -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Laptop",
    "description": "High-performance laptop",
    "price": 1299.99,
    "category": "Electronics",
    "vendor_id": "vendor123",
    "inventory": 50
  }'
```

**Response:**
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

**Note the Product ID** (MongoDB ObjectID) - you'll need it for creating the order.

## Step 3: Create Order (FastAPI Order Service)

```bash
curl -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "testuser",
    "items": [
      {
        "product_id": "65f1234567890abcdef12345",
        "product_name": "Laptop",
        "quantity": 1,
        "unit_price": 1299.99
      }
    ]
  }'
```

**Response:**
```json
{
  "id": "abc123-def456-ghi789",
  "user_id": "testuser",
  "status": "pending",
  "total_amount": 1299.99,
  "items": [
    {
      "id": 1,
      "order_id": "abc123-def456-ghi789",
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

## RabbitMQ Event Flow

When an order is created or updated, the Order Service publishes events to RabbitMQ:

### Order Created Event

When you create an order, the Order Service publishes to RabbitMQ exchange `orders` with routing key `order.created`:

```json
{
  "order_id": "abc123-def456-ghi789",
  "user_id": "testuser",
  "total_amount": 1299.99,
  "items": [
    {
      "product_id": "65f1234567890abcdef12345",
      "quantity": 1,
      "unit_price": 1299.99
    }
  ]
}
```

### Order Status Changed Event

When you update an order status, it publishes `order.status_changed`:

```json
{
  "order_id": "abc123-def456-ghi789",
  "user_id": "testuser",
  "old_status": "pending",
  "new_status": "confirmed"
}
```

### Viewing RabbitMQ Events

1. Open RabbitMQ Management UI: `http://localhost:15672`
2. Login with credentials from your `.env` file (default: guest/guest)
3. Go to **Exchanges** → `orders` exchange
4. Check **Bindings** to see queue bindings
5. Go to **Queues** to see messages

## Complete Test Script

Run the provided `test_api_flow.sh` script to test the entire flow:

```bash
chmod +x test_api_flow.sh
./test_api_flow.sh
```

Or use the Windows PowerShell version:

```powershell
# PowerShell script
$userResponse = Invoke-RestMethod -Uri "http://localhost:8000/api/users/register" -Method POST -ContentType "application/json" -Body (@{
    username = "testuser"
    email = "test@example.com"
    password = "testpass123"
    password2 = "testpass123"
    first_name = "Test"
    last_name = "User"
    role = "customer"
} | ConvertTo-Json)

$productResponse = Invoke-RestMethod -Uri "http://localhost:8080/products" -Method POST -ContentType "application/json" -Body (@{
    name = "Test Product"
    description = "Test product"
    price = 99.99
    category = "Electronics"
    vendor_id = "vendor123"
    inventory = 100
} | ConvertTo-Json)

$orderResponse = Invoke-RestMethod -Uri "http://localhost:8001/api/v1/orders" -Method POST -ContentType "application/json" -Body (@{
    user_id = $userResponse.username
    items = @(@{
        product_id = $productResponse.id
        product_name = $productResponse.name
        quantity = 1
        unit_price = $productResponse.price
    })
} | ConvertTo-Json)

Write-Host "User: $($userResponse.username)"
Write-Host "Product: $($productResponse.id)"
Write-Host "Order: $($orderResponse.id)"
```

## Admin Interfaces

- **Order Admin**: `http://localhost:8001/admin` - View and manage orders
- **Product Admin**: `http://localhost:8080/admin` - View and manage products
- **Django Admin**: `http://localhost:8000/admin` - View and manage users

## API Documentation

- **Auth Service Swagger**: `http://localhost:8000/swagger/`
- **Order Service Docs**: `http://localhost:8001/docs`
- **Product Service Swagger**: `http://localhost:8080/swagger`

