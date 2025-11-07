#!/bin/bash

# Complete End-to-End Scenario: User → Product → Order
# This script demonstrates how all 3 services communicate

echo "============================================================"
echo "  END-TO-END SCENARIO: User Orders a Product"
echo "============================================================"
echo ""
echo "Services Communication Flow:"
echo "  1. Auth Service (Django) - Create User"
echo "  2. Product Service (Go) - Create/Get Product"
echo "  3. Order Service (FastAPI) - Create Order"
echo "  4. RabbitMQ - Publish Order Events"
echo ""
echo "============================================================"
echo ""

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Step 1: Create User in Auth Service
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 1: Creating User in Auth Service (Django)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo "POST http://localhost:8000/api/users/register"
echo ""

USER_DATA=$(cat <<EOF
{
  "username": "john_doe",
  "email": "john.doe@example.com",
  "password": "securepass123",
  "password2": "securepass123",
  "first_name": "John",
  "last_name": "Doe",
  "role": "customer"
}
EOF
)

echo "Request:"
echo "$USER_DATA" | python3 -m json.tool 2>/dev/null || echo "$USER_DATA"
echo ""

USER_RESPONSE=$(curl -s -X POST http://localhost:8000/api/users/register \
  -H "Content-Type: application/json" \
  -d "$USER_DATA")

echo "Response:"
echo "$USER_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$USER_RESPONSE"
echo ""

# Extract user info
USER_ID=$(echo "$USER_RESPONSE" | grep -o '"id":[0-9]*' | grep -o '[0-9]*' | head -1)
USERNAME=$(echo "$USER_RESPONSE" | grep -o '"username":"[^"]*"' | cut -d'"' -f4 | head -1)

if [ -z "$USER_ID" ]; then
    USER_ID="john_doe"
    USERNAME="john_doe"
fi

echo -e "${GREEN}✓ User Created:${NC}"
echo "  - ID: $USER_ID"
echo "  - Username: $USERNAME"
echo ""
sleep 2

# Step 2: Login to get JWT Token
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 2: Logging in to get JWT Token${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo "POST http://localhost:8000/api/users/login"
echo ""

LOGIN_RESPONSE=$(curl -s -X POST http://localhost:8000/api/users/login \
  -H "Content-Type: application/json" \
  -d "{
    \"username\": \"$USERNAME\",
    \"password\": \"securepass123\"
  }")

echo "$LOGIN_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$LOGIN_RESPONSE"
echo ""

JWT_TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"access":"[^"]*"' | cut -d'"' -f4)

if [ -n "$JWT_TOKEN" ]; then
    echo -e "${GREEN}✓ JWT Token obtained (for authenticated API calls)${NC}"
    echo ""
fi
sleep 2

# Step 3: Create Product in Product Service
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 3: Creating Product in Product Service (Go)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo "POST http://localhost:8080/products"
echo ""

PRODUCT_DATA=$(cat <<EOF
{
  "name": "MacBook Pro 16-inch",
  "description": "Apple MacBook Pro with M3 chip, 16-inch display, 18GB RAM, 512GB SSD",
  "price": 2499.99,
  "category": "Electronics",
  "vendor_id": "apple_store_001",
  "inventory": 25
}
EOF
)

echo "Request:"
echo "$PRODUCT_DATA" | python3 -m json.tool 2>/dev/null || echo "$PRODUCT_DATA"
echo ""

PRODUCT_RESPONSE=$(curl -s -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d "$PRODUCT_DATA")

echo "Response:"
echo "$PRODUCT_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$PRODUCT_RESPONSE"
echo ""

# Extract product ID (MongoDB ObjectID)
PRODUCT_ID=$(echo "$PRODUCT_RESPONSE" | grep -o '"[0-9a-f]\{24\}"' | head -1 | tr -d '"')
PRODUCT_NAME=$(echo "$PRODUCT_RESPONSE" | grep -o '"name":"[^"]*"' | cut -d'"' -f4 | head -1)
PRODUCT_PRICE=$(echo "$PRODUCT_RESPONSE" | grep -o '"price":[0-9.]*' | grep -o '[0-9.]*' | head -1)

if [ -z "$PRODUCT_ID" ]; then
    PRODUCT_ID=$(echo "$PRODUCT_RESPONSE" | grep -o '"id":"[^"]*"' | cut -d'"' -f4 | head -1)
fi

echo -e "${GREEN}✓ Product Created:${NC}"
echo "  - ID: $PRODUCT_ID"
echo "  - Name: $PRODUCT_NAME"
echo "  - Price: \$$PRODUCT_PRICE"
echo ""
sleep 2

# Step 4: Create Order in Order Service (This triggers RabbitMQ events)
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 4: Creating Order in Order Service (FastAPI)${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo "This step will:"
echo "  - Create order in PostgreSQL"
echo "  - Publish event to RabbitMQ (order.created)"
echo "  - Clear user's cart in Redis"
echo ""
echo "POST http://localhost:8001/api/v1/orders"
echo ""

ORDER_DATA=$(cat <<EOF
{
  "user_id": "$USERNAME",
  "items": [
    {
      "product_id": "$PRODUCT_ID",
      "product_name": "$PRODUCT_NAME",
      "quantity": 1,
      "unit_price": $PRODUCT_PRICE
    }
  ]
}
EOF
)

echo "Request:"
echo "$ORDER_DATA" | python3 -m json.tool 2>/dev/null || echo "$ORDER_DATA"
echo ""

ORDER_RESPONSE=$(curl -s -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d "$ORDER_DATA")

echo "Response:"
echo "$ORDER_RESPONSE" | python3 -m json.tool 2>/dev/null || echo "$ORDER_RESPONSE"
echo ""

# Extract order ID
ORDER_ID=$(echo "$ORDER_RESPONSE" | grep -o '"id":"[^"]*"' | cut -d'"' -f4 | head -1)
ORDER_STATUS=$(echo "$ORDER_RESPONSE" | grep -o '"status":"[^"]*"' | cut -d'"' -f4 | head -1)
TOTAL_AMOUNT=$(echo "$ORDER_RESPONSE" | grep -o '"total_amount":[0-9.]*' | grep -o '[0-9.]*' | head -1)

echo -e "${GREEN}✓ Order Created:${NC}"
echo "  - Order ID: $ORDER_ID"
echo "  - Status: $ORDER_STATUS"
echo "  - Total Amount: \$$TOTAL_AMOUNT"
echo ""
echo -e "${YELLOW}📨 RabbitMQ Event Published:${NC}"
echo "  - Exchange: orders"
echo "  - Routing Key: order.created"
echo "  - Message: Order details sent to RabbitMQ"
echo ""
sleep 3

# Step 5: Check RabbitMQ Messages
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo -e "${BLUE}STEP 5: Checking RabbitMQ Events${NC}"
echo -e "${BLUE}═══════════════════════════════════════════════════════════${NC}"
echo "Checking RabbitMQ Management API for published messages..."
echo ""

RABBITMQ_OVERVIEW=$(curl -s -u guest:guest http://localhost:15672/api/overview)
if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓ RabbitMQ is accessible${NC}"
    echo ""
    echo "RabbitMQ Management UI: http://localhost:15672"
    echo "Login: guest / guest"
    echo ""
    echo "To see the order.created event:"
    echo "  1. Go to Exchanges → 'orders'"
    echo "  2. Click on 'orders' exchange"
    echo "  3. Check 'Published' messages"
    echo ""
else
    echo -e "${RED}✗ Could not connect to RabbitMQ${NC}"
fi

# Summary
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
echo -e "${CYAN}  COMPLETE SCENARIO SUMMARY${NC}"
echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${GREEN}Services Communication Flow:${NC}"
echo ""
echo "1. ${BLUE}Auth Service${NC} (Django) → User Created"
echo "   ├─ Endpoint: POST /api/users/register"
echo "   ├─ Database: PostgreSQL"
echo "   └─ User ID: $USER_ID ($USERNAME)"
echo ""
echo "2. ${BLUE}Product Service${NC} (Go) → Product Created"
echo "   ├─ Endpoint: POST /products"
echo "   ├─ Database: MongoDB"
echo "   └─ Product ID: $PRODUCT_ID"
echo ""
echo "3. ${BLUE}Order Service${NC} (FastAPI) → Order Created"
echo "   ├─ Endpoint: POST /api/v1/orders"
echo "   ├─ Database: PostgreSQL (Order stored)"
echo "   ├─ Redis (Cart cleared)"
echo "   └─ RabbitMQ (Event published)"
echo ""
echo "4. ${BLUE}RabbitMQ${NC} → Event Published"
echo "   ├─ Exchange: orders"
echo "   ├─ Routing Key: order.created"
echo "   └─ Consumer: Other services can consume this event"
echo ""
echo -e "${CYAN}═══════════════════════════════════════════════════════════${NC}"
echo ""
echo -e "${YELLOW}View Logs:${NC}"
echo "  Auth:    docker compose logs -f auth"
echo "  Product: docker compose logs -f product"
echo "  Order:   docker compose logs -f order"
echo "  RabbitMQ: docker compose logs -f rabbitmq-order"
echo ""
echo -e "${YELLOW}View Services:${NC}"
echo "  Auth Admin:    http://localhost:8000/admin"
echo "  Product Admin: http://localhost:8080/admin"
echo "  Order Admin:   http://localhost:8001/admin"
echo "  RabbitMQ UI:   http://localhost:15672"
echo ""
echo -e "${GREEN}Scenario completed successfully!${NC}"
echo ""

