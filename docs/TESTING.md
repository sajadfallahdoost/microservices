# Complete Test Scenario: Auth → Product → Order Integration

## 🚀 Services Running

All services are now running successfully:

- **Auth Service**: http://localhost:8000
- **Product Service**: http://localhost:8080
- **Order Service**: http://localhost:8001
- **RabbitMQ Management UI**: http://localhost:15672

## 🐰 RabbitMQ Access

**URL**: http://localhost:15672

**Default Credentials**:
- Username: `guest`
- Password: `guest`

> **Note**: If you have custom credentials set in your environment variables, use those instead.

---

## 📋 Complete Test Flow

### Step 1: Create a Customer User (Auth Service)

**Endpoint**: `POST http://localhost:8000/api/users/register/`

**Body**:
```json
{
  "username": "john_customer",
  "email": "john@example.com",
  "password": "SecurePass123!",
  "password_confirm": "SecurePass123!",
  "role": "customer"
}
```

**Expected Response** (201 Created):
```json
{
  "user": {
    "id": 1,
    "username": "john_customer",
    "email": "john@example.com",
    "role": "customer",
    "email_verified": false,
    "created_at": "2025-11-03T..."
  },
  "tokens": {
    "refresh": "eyJhbGciOiJIUzI1...",
    "access": "eyJhbGciOiJIUzI1..."
  }
}
```

**Save the `access` token** - you'll need it for authenticated requests!

---

### Step 2: Create a Product (Product Service)

**Endpoint**: `POST http://localhost:8080/products`

**Body**:
```json
{
  "name": "iPhone 15 Pro",
  "description": "Latest flagship smartphone from Apple with A17 Pro chip",
  "price": 999.99,
  "category": "Electronics",
  "vendor_id": "1",
  "inventory": 50
}
```

**Expected Response** (201 Created):
```json
{
  "id": "654a8b9c7d1e2f3a4b5c6d7e",
  "name": "iPhone 15 Pro",
  "description": "Latest flagship smartphone from Apple with A17 Pro chip",
  "price": 999.99,
  "category": "Electronics",
  "vendor_id": "1",
  "inventory": 50,
  "created_at": "2025-11-03T...",
  "updated_at": "2025-11-03T..."
}
```

**Save the product `id`** - you'll need it to create an order!

---

### Step 3: Get Product Details (Optional - Verify Product Exists)

**Endpoint**: `GET http://localhost:8080/products/{product_id}`

Replace `{product_id}` with the ID from Step 2.

**Expected Response** (200 OK):
```json
{
  "id": "654a8b9c7d1e2f3a4b5c6d7e",
  "name": "iPhone 15 Pro",
  "description": "Latest flagship smartphone from Apple with A17 Pro chip",
  "price": 999.99,
  "category": "Electronics",
  "vendor_id": "1",
  "inventory": 50,
  "created_at": "2025-11-03T...",
  "updated_at": "2025-11-03T..."
}
```

---

### Step 4: Create an Order (Order Service)

**Endpoint**: `POST http://localhost:8001/api/v1/orders`

**Headers**:
```
Content-Type: application/json
```

**Body**:
```json
{
  "user_id": "1",
  "items": [
    {
      "product_id": "654a8b9c7d1e2f3a4b5c6d7e",
      "product_name": "iPhone 15 Pro",
      "quantity": 2,
      "unit_price": 999.99
    }
  ]
}
```

**Expected Response** (201 Created):
```json
{
  "id": "550e8400-e29b-41d4-a716-446655440000",
  "user_id": "1",
  "status": "pending",
  "total_amount": 1999.98,
  "created_at": "2025-11-03T...",
  "updated_at": "2025-11-03T...",
  "items": [
    {
      "id": 1,
      "product_id": "654a8b9c7d1e2f3a4b5c6d7e",
      "product_name": "iPhone 15 Pro",
      "quantity": 2,
      "unit_price": 999.99
    }
  ]
}
```

---

## 🔄 What Happens Behind the Scenes

### When You Create an Order:

1. **Order Service** receives the order request
2. **Order Service** stores the order in **PostgreSQL** database
3. **Order Service** publishes an "order.created" event to **RabbitMQ**
4. **Order Service** clears the user's cart from **Redis**
5. Other services (like Analytics, Notification) can consume the event from **RabbitMQ**

### Message Flow:
```
User → Order Service → PostgreSQL (Store Order)
                    ↓
                RabbitMQ (Publish Event: order.created)
                    ↓
        [Analytics Service] [Notification Service]
                (Consumers can listen here)
```

---

## 🐰 Viewing RabbitMQ Messages

1. Open http://localhost:15672 in your browser
2. Login with `guest` / `guest`
3. Go to the **"Queues"** tab
4. You should see queues related to order events
5. Click on a queue to see messages
6. Under **"Get messages"**, click **"Get Message(s)"** to view the published events

---

## 📦 Additional Order Operations

### Get All Orders for a User

**Endpoint**: `GET http://localhost:8001/api/v1/orders?user_id=1`

**Expected Response** (200 OK):
```json
[
  {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "user_id": "1",
    "status": "pending",
    "total_amount": 1999.98,
    "created_at": "2025-11-03T...",
    "updated_at": "2025-11-03T...",
    "items": [...]
  }
]
```

### Get a Specific Order

**Endpoint**: `GET http://localhost:8001/api/v1/orders/{order_id}`

Replace `{order_id}` with your order ID.

### Update Order Status

**Endpoint**: `PATCH http://localhost:8001/api/v1/orders/{order_id}`

**Body**:
```json
{
  "status": "confirmed"
}
```

**Status Options**: `pending`, `confirmed`, `shipped`, `delivered`, `cancelled`

**This will publish a "status_changed" event to RabbitMQ!**

### Cancel an Order

**Endpoint**: `DELETE http://localhost:8001/api/v1/orders/{order_id}`

**This will publish a "cancelled" event to RabbitMQ!**

---

## 🛒 Cart Operations (Redis-based)

### Add Item to Cart

**Endpoint**: `POST http://localhost:8001/api/v1/carts/{user_id}/items`

**Body**:
```json
{
  "product_id": "654a8b9c7d1e2f3a4b5c6d7e",
  "product_name": "iPhone 15 Pro",
  "quantity": 1,
  "unit_price": 999.99
}
```

### View Cart

**Endpoint**: `GET http://localhost:8001/api/v1/carts/{user_id}`

### Remove Item from Cart

**Endpoint**: `DELETE http://localhost:8001/api/v1/carts/{user_id}/items/{product_id}`

### Clear Cart

**Endpoint**: `DELETE http://localhost:8001/api/v1/carts/{user_id}`

---

## 🔍 Testing the Complete Flow with cURL

```bash
# 1. Create User
curl -X POST http://localhost:8000/api/users/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_customer",
    "email": "john@example.com",
    "password": "SecurePass123!",
    "password_confirm": "SecurePass123!",
    "role": "customer"
  }'

# 2. Create Product
PRODUCT_RESPONSE=$(curl -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "iPhone 15 Pro",
    "description": "Latest flagship smartphone",
    "price": 999.99,
    "category": "Electronics",
    "vendor_id": "1",
    "inventory": 50
  }')

# Extract product ID (you'll need jq installed)
PRODUCT_ID=$(echo $PRODUCT_RESPONSE | jq -r '.id')

# 3. Create Order
curl -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d "{
    \"user_id\": \"1\",
    \"items\": [
      {
        \"product_id\": \"$PRODUCT_ID\",
        \"product_name\": \"iPhone 15 Pro\",
        \"quantity\": 2,
        \"unit_price\": 999.99
      }
    ]
  }"
```

---

## 📊 Service Health Checks

- Auth: http://localhost:8000/api/users/health/
- Product: http://localhost:8080/internal/health
- Order: http://localhost:8001/api/v1/internal/health

---

## 🔧 PowerShell Test Script

Save this as `test_complete_flow.ps1`:

```powershell
# Create User
Write-Host "Creating user..." -ForegroundColor Green
$userResponse = Invoke-RestMethod -Uri "http://localhost:8000/api/users/register/" `
  -Method POST `
  -ContentType "application/json" `
  -Body (@{
    username = "john_customer"
    email = "john@example.com"
    password = "SecurePass123!"
    password_confirm = "SecurePass123!"
    role = "customer"
  } | ConvertTo-Json)

Write-Host "User created: $($userResponse.user.username)" -ForegroundColor Cyan
$userId = $userResponse.user.id

# Create Product
Write-Host "`nCreating product..." -ForegroundColor Green
$productResponse = Invoke-RestMethod -Uri "http://localhost:8080/products" `
  -Method POST `
  -ContentType "application/json" `
  -Body (@{
    name = "iPhone 15 Pro"
    description = "Latest flagship smartphone"
    price = 999.99
    category = "Electronics"
    vendor_id = "1"
    inventory = 50
  } | ConvertTo-Json)

Write-Host "Product created: $($productResponse.name) - ID: $($productResponse.id)" -ForegroundColor Cyan
$productId = $productResponse.id

# Create Order
Write-Host "`nCreating order..." -ForegroundColor Green
$orderResponse = Invoke-RestMethod -Uri "http://localhost:8001/api/v1/orders" `
  -Method POST `
  -ContentType "application/json" `
  -Body (@{
    user_id = $userId.ToString()
    items = @(
      @{
        product_id = $productId
        product_name = "iPhone 15 Pro"
        quantity = 2
        unit_price = 999.99
      }
    )
  } | ConvertTo-Json -Depth 10)

Write-Host "Order created: $($orderResponse.id)" -ForegroundColor Cyan
Write-Host "Total amount: $($orderResponse.total_amount)" -ForegroundColor Yellow

Write-Host "`n✅ Complete flow executed successfully!" -ForegroundColor Green
Write-Host "Check RabbitMQ at http://localhost:15672 (guest/guest)" -ForegroundColor Yellow
```

Run with: `.\test_complete_flow.ps1`

---

## 📚 Documentation URLs

- **Auth API**: http://localhost:8000/swagger/
- **Product API**: http://localhost:8080/swagger
- **Order API**: http://localhost:8001/docs

---

## ✅ Success Indicators

1. **Auth Service**: User created with JWT tokens
2. **Product Service**: Product created and stored in MongoDB
3. **Order Service**: Order created and stored in PostgreSQL
4. **Redis**: Cart data cached (if cart was used)
5. **RabbitMQ**: Event published and visible in management UI

---

## 🎯 Summary

This scenario demonstrates a complete e-commerce flow:

1. **Customer Registration** (Auth Service → PostgreSQL)
2. **Product Creation** (Product Service → MongoDB)
3. **Order Placement** (Order Service → PostgreSQL + Redis + RabbitMQ)
4. **Event Publishing** (RabbitMQ for other services to consume)

All three services are now working together with RabbitMQ as the message broker!

