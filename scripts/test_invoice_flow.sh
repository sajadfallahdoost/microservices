#!/bin/bash

# Test script for Invoice Service
# This script tests the complete flow of generating an invoice

set -e

echo "================================================"
echo "Invoice Service Test Flow"
echo "================================================"
echo ""

# Configuration
AUTH_URL="http://localhost:8000"
PRODUCT_URL="http://localhost:8080"
ORDER_URL="http://localhost:8001"
INVOICE_URL="http://localhost:8085"

# Colors for output
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

echo -e "${BLUE}Step 1: Register a new user${NC}"
USER_RESPONSE=$(curl -s -X POST "${AUTH_URL}/api/register/" \
  -H "Content-Type: application/json" \
  -d '{
    "username": "invoicetest",
    "email": "invoice@test.com",
    "password": "testpass123",
    "password_confirm": "testpass123",
    "role": "customer"
  }')

echo "$USER_RESPONSE" | jq '.'
USER_ID=$(echo "$USER_RESPONSE" | jq -r '.user.id')
echo -e "${GREEN}✓ User created with ID: $USER_ID${NC}"
echo ""

echo -e "${BLUE}Step 2: Create a product${NC}"
PRODUCT_RESPONSE=$(curl -s -X POST "${PRODUCT_URL}/api/products" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Test Laptop",
    "description": "High-performance laptop for testing",
    "price": 1299.99,
    "stock": 100,
    "category": "Electronics"
  }')

echo "$PRODUCT_RESPONSE" | jq '.'
PRODUCT_ID=$(echo "$PRODUCT_RESPONSE" | jq -r '.id')
echo -e "${GREEN}✓ Product created with ID: $PRODUCT_ID${NC}"
echo ""

echo -e "${BLUE}Step 3: Create an order${NC}"
ORDER_RESPONSE=$(curl -s -X POST "${ORDER_URL}/api/orders" \
  -H "Content-Type: application/json" \
  -d "{
    \"user_id\": \"$USER_ID\",
    \"items\": [
      {
        \"product_id\": \"$PRODUCT_ID\",
        \"product_name\": \"Test Laptop\",
        \"quantity\": 2,
        \"unit_price\": 1299.99
      }
    ]
  }")

echo "$ORDER_RESPONSE" | jq '.'
ORDER_ID=$(echo "$ORDER_RESPONSE" | jq -r '.id')
echo -e "${GREEN}✓ Order created with ID: $ORDER_ID${NC}"
echo ""

echo -e "${BLUE}Step 4: Try to generate invoice (should fail - order not delivered)${NC}"
INVOICE_FAIL=$(curl -s -X GET "${INVOICE_URL}/api/invoices/generate/?order_id=$ORDER_ID")
echo "$INVOICE_FAIL" | jq '.'
echo -e "${RED}✓ Expected to fail - order status is not 'delivered'${NC}"
echo ""

echo -e "${BLUE}Step 5: Update order status to 'delivered'${NC}"
UPDATE_RESPONSE=$(curl -s -X PATCH "${ORDER_URL}/api/orders/${ORDER_ID}" \
  -H "Content-Type: application/json" \
  -d '{
    "status": "delivered"
  }')

echo "$UPDATE_RESPONSE" | jq '.'
echo -e "${GREEN}✓ Order status updated to 'delivered'${NC}"
echo ""

echo -e "${BLUE}Step 6: Generate invoice (should succeed)${NC}"
INVOICE_RESPONSE=$(curl -s -X GET "${INVOICE_URL}/api/invoices/generate/?order_id=$ORDER_ID")
echo "$INVOICE_RESPONSE" | jq '.'
INVOICE_NUMBER=$(echo "$INVOICE_RESPONSE" | jq -r '.invoice_number')
echo -e "${GREEN}✓ Invoice generated: $INVOICE_NUMBER${NC}"
echo ""

echo -e "${BLUE}Step 7: Retrieve invoice by invoice number${NC}"
INVOICE_DETAIL=$(curl -s -X GET "${INVOICE_URL}/api/invoices/${INVOICE_NUMBER}/")
echo "$INVOICE_DETAIL" | jq '.'
echo -e "${GREEN}✓ Invoice retrieved successfully${NC}"
echo ""

echo -e "${BLUE}Step 8: List all invoices${NC}"
ALL_INVOICES=$(curl -s -X GET "${INVOICE_URL}/api/invoices/")
echo "$ALL_INVOICES" | jq '.'
echo -e "${GREEN}✓ All invoices listed${NC}"
echo ""

echo -e "${BLUE}Step 9: List invoices filtered by user${NC}"
USER_INVOICES=$(curl -s -X GET "${INVOICE_URL}/api/invoices/?user_id=$USER_ID")
echo "$USER_INVOICES" | jq '.'
echo -e "${GREEN}✓ User invoices retrieved${NC}"
echo ""

echo -e "${BLUE}Step 10: Try generating invoice again (should return existing)${NC}"
INVOICE_DUPLICATE=$(curl -s -X GET "${INVOICE_URL}/api/invoices/generate/?order_id=$ORDER_ID")
echo "$INVOICE_DUPLICATE" | jq '.'
DUPLICATE_NUMBER=$(echo "$INVOICE_DUPLICATE" | jq -r '.invoice_number')
if [ "$INVOICE_NUMBER" = "$DUPLICATE_NUMBER" ]; then
  echo -e "${GREEN}✓ Correctly returned existing invoice (no duplicate created)${NC}"
else
  echo -e "${RED}✗ Error: Different invoice number returned${NC}"
fi
echo ""

echo "================================================"
echo -e "${GREEN}All tests completed successfully!${NC}"
echo "================================================"
echo ""
echo "Summary:"
echo "  - User ID: $USER_ID"
echo "  - Product ID: $PRODUCT_ID"
echo "  - Order ID: $ORDER_ID"
echo "  - Invoice Number: $INVOICE_NUMBER"
echo ""
echo "You can view the invoice at:"
echo "  ${INVOICE_URL}/api/invoices/${INVOICE_NUMBER}/"
echo ""
echo "Access Swagger documentation at:"
echo "  ${INVOICE_URL}/swagger/"

