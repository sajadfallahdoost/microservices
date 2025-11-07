# Service Communication Guide

This guide explains how the three services (Auth, Product, Order) communicate in a complete user order scenario.

## Scenario: User Orders a Product

### Complete Flow

```
┌─────────────┐      ┌──────────────┐      ┌──────────────┐      ┌─────────────┐
│   Client    │─────▶│ Auth Service │─────▶│ Product Svc  │─────▶│ Order Svc  │
│             │      │  (Django)    │      │    (Go)      │      │  (FastAPI)  │
└─────────────┘      └──────────────┘      └──────────────┘      └─────────────┘
                                                     │                    │
                                                     │                    │
                                                     ▼                    ▼
                                              ┌─────────────┐      ┌─────────────┐
                                              │  MongoDB    │      │  PostgreSQL │
                                              └─────────────┘      │   + Redis   │
                                                                   │   + RabbitMQ│
                                                                   └─────────────┘
                                                                          │
                                                                          ▼
                                                                   ┌─────────────┐
                                                                   │  RabbitMQ   │
                                                                   │   Events    │
                                                                   └─────────────┘
```

---

## Step-by-Step Communication

### Step 1: Create User (Auth Service)

**Client → Auth Service (Django)**

- **Endpoint:** `POST http://localhost:8000/api/users/register`
- **Database:** PostgreSQL (`postgres-auth`)
- **Action:** User account created and stored

**Request:**
```json
{
  "username": "john_doe",
  "email": "john.doe@example.com",
  "password": "securepass123",
  "password2": "securepass123",
  "first_name": "John",
  "last_name": "Doe",
  "role": "customer"
}
```

**Response:**
```json
{
  "id": 1,
  "username": "john_doe",
  "email": "john.doe@example.com",
  ...
}
```

**What happens:**
- User data validated
- Password hashed
- User record saved to PostgreSQL
- Returns user details

---

### Step 2: Create Product (Product Service)

**Client → Product Service (Go)**

- **Endpoint:** `POST http://localhost:8080/products`
- **Database:** MongoDB (`mongo-product`)
- **Action:** Product created and stored

**Request:**
```json
{
  "name": "MacBook Pro 16-inch",
  "description": "Apple MacBook Pro with M3 chip",
  "price": 2499.99,
  "category": "Electronics",
  "vendor_id": "apple_store_001",
  "inventory": 25
}
```

**Response:**
```json
{
  "id": "65f1234567890abcdef12345",
  "name": "MacBook Pro 16-inch",
  "price": 2499.99,
  ...
}
```

**What happens:**
- Product data received
- Product document saved to MongoDB
- Returns product with MongoDB ObjectID

---

### Step 3: Create Order (Order Service)

**Client → Order Service (FastAPI)**

- **Endpoint:** `POST http://localhost:8001/api/v1/orders`
- **Database:** PostgreSQL (`postgres-order`)
- **Cache:** Redis (cart operations)
- **Message Queue:** RabbitMQ (events)

**Request:**
```json
{
  "user_id": "john_doe",
  "items": [
    {
      "product_id": "65f1234567890abcdef12345",
      "product_name": "MacBook Pro 16-inch",
      "quantity": 1,
      "unit_price": 2499.99
    }
  ]
}
```

**What happens in Order Service:**

1. **Order Calculation:**
   - Calculates total amount from items
   - Validates order data

2. **Database Write (PostgreSQL):**
   - Creates Order record
   - Creates OrderItem records
   - Commits transaction

3. **Event Publishing (RabbitMQ):**
   - Publishes `order.created` event to RabbitMQ
   - Exchange: `orders`
   - Routing Key: `order.created`
   - Message contains order details

4. **Cache Update (Redis):**
   - Clears user's cart in Redis
   - (If cart existed)

5. **Response:**
   - Returns created order with ID

**RabbitMQ Event Published:**
```json
{
  "order_id": "abc123-def456-ghi789",
  "user_id": "john_doe",
  "total_amount": 2499.99,
  "items": [
    {
      "product_id": "65f1234567890abcdef12345",
      "quantity": 1,
      "unit_price": 2499.99
    }
  ]
}
```

---

## Service Communication Summary

### Direct HTTP Communication
- Client → Auth Service: User registration/login
- Client → Product Service: Product CRUD operations
- Client → Order Service: Order creation/management

### Database Communication
- Auth Service ↔ PostgreSQL (Auth DB): User data
- Product Service ↔ MongoDB: Product data
- Order Service ↔ PostgreSQL (Order DB): Order data
- Order Service ↔ Redis: Cart/cache data

### Message Queue Communication (RabbitMQ)
- Order Service → RabbitMQ: Publishes order events
  - `order.created` - When order is created
  - `order.status_changed` - When order status updates
  - `order.cancelled` - When order is cancelled
- Other Services ← RabbitMQ: Can consume these events
  - Analytics Service: Listen for order events
  - Notification Service: Listen for order events
  - Payment Service: Listen for order events

---

## How to See Communication

### 1. Run the Test Script

**Bash (Linux/Mac/Git Bash):**
```bash
chmod +x test_full_flow.sh
./test_full_flow.sh
```

**PowerShell (Windows):**
```powershell
.\test_full_flow.ps1
```

### 2. Monitor Service Logs

**All Services:**
```bash
# Terminal 1: Auth Service
docker compose logs -f auth

# Terminal 2: Product Service
docker compose logs -f product

# Terminal 3: Order Service
docker compose logs -f order

# Terminal 4: RabbitMQ
docker compose logs -f rabbitmq-order
```

### 3. View RabbitMQ Events

1. Open RabbitMQ Management UI: http://localhost:15672
2. Login: `guest` / `guest`
3. Navigate to **Exchanges** → Click **`orders`** exchange
4. Check **Published** messages
5. Click on **Bindings** to see queue bindings

### 4. Check Databases

**PostgreSQL (Orders):**
```bash
docker compose exec postgres-order-order psql -U order_user -d orders -c "SELECT * FROM orders;"
```

**MongoDB (Products):**
```bash
docker compose exec mongo-product mongosh -u product_user -p product_pass --authenticationDatabase admin --eval "db.products.find().pretty()"
```

**Redis (Cart):**
```bash
docker compose exec redis-order redis-cli KEYS "*"
```

---

## Admin Interfaces

View the data in admin interfaces:

- **Auth Admin:** http://localhost:8000/admin → See users
- **Product Admin:** http://localhost:8080/admin → See products
- **Order Admin:** http://localhost:8001/admin → See orders

---

## Complete Test Example

Run this sequence to see full communication:

1. **Create User:**
```bash
curl -X POST http://localhost:8000/api/users/register \
  -H "Content-Type: application/json" \
  -d '{"username":"testuser","email":"test@example.com","password":"pass123","password2":"pass123","role":"customer"}'
```

2. **Create Product:**
```bash
curl -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d '{"name":"Laptop","price":999.99,"category":"Electronics","vendor_id":"vendor1","inventory":10}'
```

3. **Create Order (with product ID from step 2):**
```bash
curl -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d '{"user_id":"testuser","items":[{"product_id":"PRODUCT_ID_HERE","product_name":"Laptop","quantity":1,"unit_price":999.99}]}'
```

4. **Check RabbitMQ:**
   - Open http://localhost:15672
   - Go to Exchanges → `orders`
   - See the published message

---

## Troubleshooting

### Service Not Communicating
1. Check if all services are running: `docker compose ps`
2. Check service logs: `docker compose logs <service-name>`
3. Verify network connectivity: Services should be on `market` network

### RabbitMQ Events Not Showing
1. Check RabbitMQ is running: `docker compose ps rabbitmq-order`
2. Check Order Service logs for RabbitMQ connection errors
3. Verify AMQP_URL environment variable in order service

### Database Connection Issues
1. Ensure database containers are running
2. Check environment variables for database credentials
3. Verify network connectivity between services and databases

