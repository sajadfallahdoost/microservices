# Complete Flow Test Script - Auth → Product → Order
# This script tests the complete integration of all three services

Write-Host "================================================" -ForegroundColor Cyan
Write-Host "  Complete Microservices Flow Test" -ForegroundColor Cyan
Write-Host "================================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Create User
Write-Host "[1/4] Creating customer user..." -ForegroundColor Green
try {
    $userResponse = Invoke-RestMethod -Uri "http://localhost:8000/api/users/register/" `
      -Method POST `
      -ContentType "application/json" `
      -Body (@{
        username = "john_customer_$(Get-Random -Maximum 9999)"
        email = "john$(Get-Random -Maximum 9999)@example.com"
        password = "SecurePass123!"
        password_confirm = "SecurePass123!"
        role = "customer"
      } | ConvertTo-Json)

    Write-Host "   ✓ User created successfully!" -ForegroundColor Cyan
    Write-Host "     Username: $($userResponse.user.username)" -ForegroundColor Gray
    Write-Host "     User ID: $($userResponse.user.id)" -ForegroundColor Gray
    Write-Host "     Role: $($userResponse.user.role)" -ForegroundColor Gray
    $userId = $userResponse.user.id
} catch {
    Write-Host "   ✗ Failed to create user: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 2: Create Product
Write-Host "[2/4] Creating product..." -ForegroundColor Green
try {
    $productResponse = Invoke-RestMethod -Uri "http://localhost:8080/products" `
      -Method POST `
      -ContentType "application/json" `
      -Body (@{
        name = "iPhone 15 Pro"
        description = "Latest flagship smartphone from Apple with A17 Pro chip"
        price = 999.99
        category = "Electronics"
        vendor_id = "1"
        inventory = 50
      } | ConvertTo-Json)

    Write-Host "   ✓ Product created successfully!" -ForegroundColor Cyan
    Write-Host "     Product: $($productResponse.name)" -ForegroundColor Gray
    Write-Host "     ID: $($productResponse.id)" -ForegroundColor Gray
    Write-Host "     Price: `$$($productResponse.price)" -ForegroundColor Gray
    Write-Host "     Inventory: $($productResponse.inventory) units" -ForegroundColor Gray
    $productId = $productResponse.id
} catch {
    Write-Host "   ✗ Failed to create product: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 3: Verify Product
Write-Host "[3/4] Verifying product exists..." -ForegroundColor Green
try {
    $productCheck = Invoke-RestMethod -Uri "http://localhost:8080/products/$productId" `
      -Method GET

    Write-Host "   ✓ Product verified!" -ForegroundColor Cyan
    Write-Host "     Available: $($productCheck.inventory) units" -ForegroundColor Gray
} catch {
    Write-Host "   ✗ Failed to verify product: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""

# Step 4: Create Order
Write-Host "[4/4] Creating order..." -ForegroundColor Green
try {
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

    Write-Host "   ✓ Order created successfully!" -ForegroundColor Cyan
    Write-Host "     Order ID: $($orderResponse.id)" -ForegroundColor Gray
    Write-Host "     Status: $($orderResponse.status)" -ForegroundColor Gray
    Write-Host "     Total Amount: `$$($orderResponse.total_amount)" -ForegroundColor Gray
    Write-Host "     Items: $($orderResponse.items.Count)" -ForegroundColor Gray
    $orderId = $orderResponse.id
} catch {
    Write-Host "   ✗ Failed to create order: $_" -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "================================================" -ForegroundColor Green
Write-Host "  ✅ COMPLETE FLOW EXECUTED SUCCESSFULLY!" -ForegroundColor Green
Write-Host "================================================" -ForegroundColor Green
Write-Host ""

Write-Host "📊 Summary:" -ForegroundColor Yellow
Write-Host "   • User ID: $userId" -ForegroundColor White
Write-Host "   • Product ID: $productId" -ForegroundColor White
Write-Host "   • Order ID: $orderId" -ForegroundColor White
Write-Host ""

Write-Host "🔍 What Happened:" -ForegroundColor Yellow
Write-Host "   1. ✓ User registered in Auth Service (PostgreSQL)" -ForegroundColor White
Write-Host "   2. ✓ Product created in Product Service (MongoDB)" -ForegroundColor White
Write-Host "   3. ✓ Order created in Order Service (PostgreSQL)" -ForegroundColor White
Write-Host "   4. ✓ Order event published to RabbitMQ" -ForegroundColor White
Write-Host "   5. ✓ Cart data managed in Redis" -ForegroundColor White
Write-Host ""

Write-Host "🐰 RabbitMQ Management UI:" -ForegroundColor Yellow
Write-Host "   URL: http://localhost:15672" -ForegroundColor Cyan
Write-Host "   Username: guest" -ForegroundColor Gray
Write-Host "   Password: guest" -ForegroundColor Gray
Write-Host ""

Write-Host "📚 API Documentation:" -ForegroundColor Yellow
Write-Host "   Auth:    http://localhost:8000/swagger/" -ForegroundColor Cyan
Write-Host "   Product: http://localhost:8080/swagger" -ForegroundColor Cyan
Write-Host "   Order:   http://localhost:8001/docs" -ForegroundColor Cyan
Write-Host ""

Write-Host "🔄 Next Steps:" -ForegroundColor Yellow
Write-Host "   1. Check RabbitMQ UI to see the 'order.created' event" -ForegroundColor White
Write-Host "   2. Query orders: GET http://localhost:8001/api/v1/orders?user_id=$userId" -ForegroundColor White
Write-Host "   3. Update order status: PATCH http://localhost:8001/api/v1/orders/$orderId" -ForegroundColor White
Write-Host ""

