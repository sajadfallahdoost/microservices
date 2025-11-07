# 🚀 Quick Start Guide - Microservices Integration

## ✅ Services are Running!

All three services are up and connected via RabbitMQ:

| Service | URL | Status |
|---------|-----|--------|
| Auth | http://localhost:8000 | ✅ Running |
| Product | http://localhost:8080 | ✅ Running |
| Order | http://localhost:8001 | ✅ Running |
| RabbitMQ UI | http://localhost:15672 | ✅ Running |

---

## 🐰 RabbitMQ Management Access

**URL**: http://localhost:15672  
**Username**: `guest`  
**Password**: `guest`

**What to Check**:
1. Go to "Queues" tab to see message queues
2. Click on a queue to see published messages
3. Look for `order.created` events when orders are placed

---

## 📝 Quick Test - 3 Steps

### 1️⃣ Create a Customer (Auth Service)

```bash
curl -X POST http://localhost:8000/api/users/register/ \
  -H "Content-Type: application/json" \
  -d '{
    "username": "john_doe",
    "email": "john@example.com",
    "password": "SecurePass123!",
    "password_confirm": "SecurePass123!",
    "role": "customer"
  }'
```

**Response**: You'll get a user ID (save it!)

---

### 2️⃣ Create a Product (Product Service)

```bash
curl -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "iPhone 15 Pro",
    "description": "Latest flagship smartphone",
    "price": 999.99,
    "category": "Electronics",
    "vendor_id": "1",
    "inventory": 50
  }'
```

**Response**: You'll get a product ID (save it!)

---

### 3️⃣ Create an Order (Order Service)

```bash
curl -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": "YOUR_USER_ID",
    "items": [{
      "product_id": "YOUR_PRODUCT_ID",
      "product_name": "iPhone 15 Pro",
      "quantity": 2,
      "unit_price": 999.99
    }]
  }'
```

**Response**: Order created! Event published to RabbitMQ!

---

## 🔍 What Happens Behind the Scenes

```
┌─────────────┐
│   Customer  │
└──────┬──────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│  1. Register User (Auth Service → PostgreSQL)           │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│  2. Create Product (Product Service → MongoDB)          │
└─────────────────────────────────────────────────────────┘
       │
       ▼
┌─────────────────────────────────────────────────────────┐
│  3. Place Order (Order Service)                         │
│     ├─ Save to PostgreSQL                               │
│     ├─ Cache cart in Redis                              │
│     └─ Publish event to RabbitMQ ───┐                   │
└─────────────────────────────────────┘                   │
                                                           │
                                                           ▼
                                    ┌─────────────────────────────┐
                                    │      RabbitMQ Broker        │
                                    │  (Message: order.created)   │
                                    └─────────────────────────────┘
                                               │
                                               ├─► Analytics Service (can consume)
                                               ├─► Notification Service (can consume)
                                               └─► Payment Service (can consume)
```

---

## 📊 API Documentation

- **Auth**: http://localhost:8000/swagger/
- **Product**: http://localhost:8080/swagger
- **Order**: http://localhost:8001/docs

---

## 🧪 Tested Successfully

✅ **User Created**: ID `3`, Username `test_customer`  
✅ **Product Created**: ID `6908c2808470d523b001bb5f`, iPhone 15 Pro  
✅ **Order Created**: ID `16e75f6e-fb80-414f-9c07-8167e39a10c0`, Total: $1999.98  
✅ **RabbitMQ Event Published**: `order.created` event sent  

---

## 📚 Full Documentation

See `COMPLETE_TEST_SCENARIO.md` for:
- Detailed API endpoints with request/response examples
- Cart management (Redis)
- Order status updates
- Event types in RabbitMQ
- PowerShell and Bash test scripts

---

## 🎯 Key Endpoints

### Auth Service (Port 8000)
- `POST /api/users/register/` - Register new user
- `POST /api/users/login/` - User login
- `GET /api/users/profile/` - Get user profile
- `GET /api/users/health/` - Health check

### Product Service (Port 8080)
- `POST /products` - Create product
- `GET /products` - List products
- `GET /products/{id}` - Get product
- `PUT /products/{id}` - Update product
- `DELETE /products/{id}` - Delete product
- `GET /internal/health` - Health check

### Order Service (Port 8001)
- `POST /api/v1/orders` - Create order
- `GET /api/v1/orders` - List orders
- `GET /api/v1/orders/{id}` - Get order
- `PATCH /api/v1/orders/{id}` - Update order status
- `DELETE /api/v1/orders/{id}` - Cancel order
- `POST /api/v1/carts/{user_id}/items` - Add to cart
- `GET /api/v1/carts/{user_id}` - Get cart
- `GET /api/v1/internal/health` - Health check

---

## 🔄 RabbitMQ Events

The Order Service publishes these events:

1. **order.created** - When a new order is created
2. **order.status_changed** - When order status updates
3. **order.cancelled** - When an order is cancelled

### Viewing Events:
1. Open http://localhost:15672
2. Login with `guest` / `guest`
3. Go to "Queues" tab
4. Select a queue
5. Click "Get Message(s)" to view

---

## 💡 Tips

- Use PowerShell script: `.\test_complete_flow.ps1` for automated testing
- All services log to console - check with `docker compose logs -f`
- RabbitMQ messages are visible in the management UI
- Redis cache is used for cart management
- Order events are async - other services can consume them

---

## 🛠️ Troubleshooting

**Services not responding?**
```bash
docker compose --profile auth --profile product --profile order ps
```

**Check logs:**
```bash
docker compose logs -f auth
docker compose logs -f product
docker compose logs -f order
```

**Restart services:**
```bash
docker compose --profile auth --profile product --profile order restart
```

---

## ✨ What You've Achieved

You now have a working microservices architecture with:

- ✅ Three independent services communicating via RabbitMQ
- ✅ Auth service with JWT tokens (Django + PostgreSQL)
- ✅ Product service with MongoDB (Go + Fiber)
- ✅ Order service with Redis caching (Python + FastAPI)
- ✅ Message broker for async communication (RabbitMQ)
- ✅ Complete e-commerce flow: Register → Browse → Order

**Next Steps**: Start the Notification and Analytics services to see the full event-driven architecture in action!

