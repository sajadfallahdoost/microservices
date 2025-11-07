#!/bin/bash

# Quick Test Script - Auth → Product → Order
# Tests the complete integration of all three services

echo "================================================"
echo "  Quick Microservices Flow Test"
echo "================================================"
echo ""

# Step 1: Create User
echo "[1/3] Creating customer user..."
USER_RESPONSE=$(curl -s -X POST http://localhost:8000/api/users/register/ \
  -H "Content-Type: application/json" \
  -d "{\"username\":\"customer_$RANDOM\",\"email\":\"user$RANDOM@example.com\",\"password\":\"SecurePass123!\",\"password_confirm\":\"SecurePass123!\",\"role\":\"customer\"}")

USER_ID=$(echo $USER_RESPONSE | grep -o '"id":[0-9]*' | head -1 | grep -o '[0-9]*')
USERNAME=$(echo $USER_RESPONSE | grep -o '"username":"[^"]*"' | head -1 | cut -d'"' -f4)

if [ -z "$USER_ID" ]; then
    echo "   ✗ Failed to create user"
    exit 1
fi

echo "   ✓ User created: $USERNAME (ID: $USER_ID)"

# Step 2: Create Product
echo "[2/3] Creating product..."
PRODUCT_RESPONSE=$(curl -s -X POST http://localhost:8080/products \
  -H "Content-Type: application/json" \
  -d '{"name":"iPhone 15 Pro","description":"Latest flagship smartphone","price":999.99,"category":"Electronics","vendor_id":"1","inventory":50}')

PRODUCT_ID=$(echo $PRODUCT_RESPONSE | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)

if [ -z "$PRODUCT_ID" ]; then
    echo "   ✗ Failed to create product"
    exit 1
fi

echo "   ✓ Product created: iPhone 15 Pro (ID: $PRODUCT_ID)"

# Step 3: Create Order
echo "[3/3] Creating order..."
ORDER_RESPONSE=$(curl -s -X POST http://localhost:8001/api/v1/orders \
  -H "Content-Type: application/json" \
  -d "{\"user_id\":\"$USER_ID\",\"items\":[{\"product_id\":\"$PRODUCT_ID\",\"product_name\":\"iPhone 15 Pro\",\"quantity\":2,\"unit_price\":999.99}]}")

ORDER_ID=$(echo $ORDER_RESPONSE | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)

if [ -z "$ORDER_ID" ]; then
    echo "   ✗ Failed to create order"
    exit 1
fi

echo "   ✓ Order created: $ORDER_ID (Total: \$1999.98)"

echo ""
echo "================================================"
echo "  ✅ COMPLETE FLOW EXECUTED SUCCESSFULLY!"
echo "================================================"
echo ""
echo "📊 Summary:"
echo "   • User ID: $USER_ID"
echo "   • Product ID: $PRODUCT_ID"
echo "   • Order ID: $ORDER_ID"
echo ""
echo "🐰 RabbitMQ Management UI:"
echo "   URL: http://localhost:15672"
echo "   Username: guest"
echo "   Password: guest"
echo ""
echo "🔍 View Order:"
echo "   curl http://localhost:8001/api/v1/orders?user_id=$USER_ID"
echo ""

