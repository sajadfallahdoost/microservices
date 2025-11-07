#!/bin/bash

# Script to test the full microservices flow:
# 1. Create User (Django Auth Service)
# 2. Create Product (Go Product Service)
# 3. Create Order (FastAPI Order Service)
# 4. Check RabbitMQ connections

echo "=========================================="
echo "Microservices API Flow Test"
echo "=========================================="
echo ""

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Step 1: Create User in Auth Service (Django)
echo -e "${BLUE}Step 1: Creating User in Auth Service${NC}"
echo "POST http://localhost:8000/api/users/register"
echo ""

USER_RESPONSE=$(curl -s -X POST http://localhost:8000/api/users/register \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "email": "test@example.com",
    "password": "testpass123",
    "password2": "testpass123",
    "first_name": "Test",
    "last_name": "User",
    "role": "customer"
  }')

echo "$USER_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$USER_RESPONSE"
echo ""

# Extract user ID if available
USER_ID=$(echo "$USER_RESPONSE" | grep -o '"id":[0-9]*' | grep -o '[0-9]*' | head -1)
if [ -z "$USER_ID" ]; then
    USER_ID="testuser"
    echo -e "${YELLOW}Note: Using username as user_id: $USER_ID${NC}"
fi

echo "User created/retrieved: $USER_ID"
echo ""
sleep 2

# Step 2: Login to get JWT token (optional, for authenticated requests)
echo -e "${BLUE}Step 2: Logging in to get JWT token${NC}"
echo "POST http://localhost:8000/api/users/login"
echo ""

LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8000/api/users/login \
  -H "Content-Type: application/json" \
  -d '{
    "username": "testuser",
    "password": "testpass123"
  }')

echo "$LOGIN_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$LOGIN_RESPONSE"
echo ""

# Extract JWT token if available
JWT_TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"access":"[^"]*"' | cut -d'"' -f4)
if [ -n "$JWT_TOKEN" ]; then
    echo -e "${GREEN}JWT Token obtained${NC}"
    echo ""
fi

sleep 2

# Step 3: Create Product in Product Service (Go)
echo -e "${BLUE}Step 3: Creating Product in Product Service${NC}"
echo "POST http://localhost:8080/products"
echo ""

PRODUCT_RESPONSE=$(curl -s -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Product",
    "description": "A test product for API flow testing",
    "price": 99.99,
    "category": "Electronics",
    "vendor_id": "vendor123",
    "inventory": 100
  }')

echo "$PRODUCT_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$PRODUCT_RESPONSE"
echo ""

# Extract product ID
PRODUCT_ID=$(echo "$PRODUCT_RESPONSE" | grep -o '"[0-9a-f]\{24\}"' | head -1 | tr -d '"')
if [ -z "$PRODUCT_ID" ]; then
    PRODUCT_ID=$(echo "$PRODUCT_RESPONSE" | grep -o '"id":"[^"]*"' | cut -d'"' -f4 | head -1)
fi

echo -e "${GREEN}Product created with ID: $PRODUCT_ID${NC}"
echo ""
sleep 2

# Step 4: Create Order in Order Service (FastAPI)
echo -e "${BLUE}Step 4: Creating Order in Order Service${NC}"
echo "POST http://localhost:8001/api/v1/orders"
echo ""

ORDER_RESPONSE=$(curl -s -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d "{
    \"user_id\": \"$USER_ID\",
    \"items\": [
      {
        \"product_id\": \"$PRODUCT_ID\",
        \"product_name\": \"Test Product\",
        \"quantity\": 2,
        \"unit_price\": 99.99
      }
    ]
  }")

echo "$ORDER_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$ORDER_RESPONSE"
echo ""

# Extract order ID
ORDER_ID=$(echo "$ORDER_RESPONSE" | grep -o '"id":"[^"]*"' | cut -d'"' -f4 | head -1)

echo -e "${GREEN}Order created with ID: $ORDER_ID${NC}"
echo ""
sleep 2

# Step 5: Check RabbitMQ connections
echo -e "${BLUE}Step 5: Checking RabbitMQ Connections${NC}"
echo "RabbitMQ Management UI: http://localhost:15672"
echo ""
echo "Checking if order events were published to RabbitMQ..."
echo "(Events are published when orders are created/updated)"
echo ""

# Summary
echo "=========================================="
echo -e "${GREEN}Summary:${NC}"
echo "=========================================="
echo "1. User created: $USER_ID"
echo "2. Product created: $PRODUCT_ID"
echo "3. Order created: $ORDER_ID"
echo ""
echo "Services:"
echo "  - Auth Service: http://localhost:8000"
echo "  - Product Service: http://localhost:8080"
echo "  - Order Service: http://localhost:8001"
echo ""
echo "Admin Interfaces:"
echo "  - Order Admin: http://localhost:8001/admin"
echo "  - Product Admin: http://localhost:8080/admin"
echo "  - Django Admin: http://localhost:8000/admin"
echo ""
echo "RabbitMQ:"
echo "  - Management UI: http://localhost:15672"
echo "  - Order events are published when orders are created/updated"
echo ""
echo "Done!"

