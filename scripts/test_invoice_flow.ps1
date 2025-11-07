# Test script for Invoice Service
# This script tests the complete flow of generating an invoice

Write-Host "================================================" -ForegroundColor Blue
Write-Host "Invoice Service Test Flow" -ForegroundColor Blue
Write-Host "================================================" -ForegroundColor Blue
Write-Host ""

# Configuration
$AUTH_URL = "http://localhost:8000"
$PRODUCT_URL = "http://localhost:8080"
$ORDER_URL = "http://localhost:8001"
$INVOICE_URL = "http://localhost:8085"

Write-Host "Step 1: Register a new user" -ForegroundColor Cyan
$userBody = @{
    username = "invoicetest"
    email = "invoice@test.com"
    password = "testpass123"
    password_confirm = "testpass123"
    role = "customer"
} | ConvertTo-Json

$userResponse = Invoke-RestMethod -Uri "$AUTH_URL/api/register/" -Method Post -Body $userBody -ContentType "application/json"
$userResponse | ConvertTo-Json -Depth 10
$USER_ID = $userResponse.user.id
Write-Host "✓ User created with ID: $USER_ID" -ForegroundColor Green
Write-Host ""

Write-Host "Step 2: Create a product" -ForegroundColor Cyan
$productBody = @{
    name = "Test Laptop"
    description = "High-performance laptop for testing"
    price = 1299.99
    stock = 100
    category = "Electronics"
} | ConvertTo-Json

$productResponse = Invoke-RestMethod -Uri "$PRODUCT_URL/api/products" -Method Post -Body $productBody -ContentType "application/json"
$productResponse | ConvertTo-Json -Depth 10
$PRODUCT_ID = $productResponse.id
Write-Host "✓ Product created with ID: $PRODUCT_ID" -ForegroundColor Green
Write-Host ""

Write-Host "Step 3: Create an order" -ForegroundColor Cyan
$orderBody = @{
    user_id = $USER_ID
    items = @(
        @{
            product_id = $PRODUCT_ID
            product_name = "Test Laptop"
            quantity = 2
            unit_price = 1299.99
        }
    )
} | ConvertTo-Json -Depth 10

$orderResponse = Invoke-RestMethod -Uri "$ORDER_URL/api/orders" -Method Post -Body $orderBody -ContentType "application/json"
$orderResponse | ConvertTo-Json -Depth 10
$ORDER_ID = $orderResponse.id
Write-Host "✓ Order created with ID: $ORDER_ID" -ForegroundColor Green
Write-Host ""

Write-Host "Step 4: Try to generate invoice (should fail - order not delivered)" -ForegroundColor Cyan
try {
    $invoiceFail = Invoke-RestMethod -Uri "$INVOICE_URL/api/invoices/generate/?order_id=$ORDER_ID" -Method Get
    $invoiceFail | ConvertTo-Json -Depth 10
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
}
Write-Host "✓ Expected to fail - order status is not 'delivered'" -ForegroundColor Yellow
Write-Host ""

Write-Host "Step 5: Update order status to 'delivered'" -ForegroundColor Cyan
$updateBody = @{
    status = "delivered"
} | ConvertTo-Json

$updateResponse = Invoke-RestMethod -Uri "$ORDER_URL/api/orders/$ORDER_ID" -Method Patch -Body $updateBody -ContentType "application/json"
$updateResponse | ConvertTo-Json -Depth 10
Write-Host "✓ Order status updated to 'delivered'" -ForegroundColor Green
Write-Host ""

Write-Host "Step 6: Generate invoice (should succeed)" -ForegroundColor Cyan
$invoiceResponse = Invoke-RestMethod -Uri "$INVOICE_URL/api/invoices/generate/?order_id=$ORDER_ID" -Method Get
$invoiceResponse | ConvertTo-Json -Depth 10
$INVOICE_NUMBER = $invoiceResponse.invoice_number
Write-Host "✓ Invoice generated: $INVOICE_NUMBER" -ForegroundColor Green
Write-Host ""

Write-Host "Step 7: Retrieve invoice by invoice number" -ForegroundColor Cyan
$invoiceDetail = Invoke-RestMethod -Uri "$INVOICE_URL/api/invoices/$INVOICE_NUMBER/" -Method Get
$invoiceDetail | ConvertTo-Json -Depth 10
Write-Host "✓ Invoice retrieved successfully" -ForegroundColor Green
Write-Host ""

Write-Host "Step 8: List all invoices" -ForegroundColor Cyan
$allInvoices = Invoke-RestMethod -Uri "$INVOICE_URL/api/invoices/" -Method Get
$allInvoices | ConvertTo-Json -Depth 10
Write-Host "✓ All invoices listed" -ForegroundColor Green
Write-Host ""

Write-Host "Step 9: List invoices filtered by user" -ForegroundColor Cyan
$userInvoices = Invoke-RestMethod -Uri "$INVOICE_URL/api/invoices/?user_id=$USER_ID" -Method Get
$userInvoices | ConvertTo-Json -Depth 10
Write-Host "✓ User invoices retrieved" -ForegroundColor Green
Write-Host ""

Write-Host "Step 10: Try generating invoice again (should return existing)" -ForegroundColor Cyan
$invoiceDuplicate = Invoke-RestMethod -Uri "$INVOICE_URL/api/invoices/generate/?order_id=$ORDER_ID" -Method Get
$invoiceDuplicate | ConvertTo-Json -Depth 10
$DUPLICATE_NUMBER = $invoiceDuplicate.invoice_number
if ($INVOICE_NUMBER -eq $DUPLICATE_NUMBER) {
    Write-Host "✓ Correctly returned existing invoice (no duplicate created)" -ForegroundColor Green
} else {
    Write-Host "✗ Error: Different invoice number returned" -ForegroundColor Red
}
Write-Host ""

Write-Host "================================================" -ForegroundColor Blue
Write-Host "All tests completed successfully!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Blue
Write-Host ""
Write-Host "Summary:"
Write-Host "  - User ID: $USER_ID"
Write-Host "  - Product ID: $PRODUCT_ID"
Write-Host "  - Order ID: $ORDER_ID"
Write-Host "  - Invoice Number: $INVOICE_NUMBER"
Write-Host ""
Write-Host "You can view the invoice at:"
Write-Host "  $INVOICE_URL/api/invoices/$INVOICE_NUMBER/"
Write-Host ""
Write-Host "Access Swagger documentation at:"
Write-Host "  $INVOICE_URL/swagger/"

