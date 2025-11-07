# PowerShell script to test the full microservices flow

Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Microservices API Flow Test" -ForegroundColor Cyan
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Create User
Write-Host "Step 1: Creating User in Auth Service" -ForegroundColor Blue
Write-Host "POST http://localhost:8000/api/users/register" -ForegroundColor Gray
Write-Host ""

try {
    $userBody = @{
        username = "testuser"
        email = "test@example.com"
        password = "testpass123"
        password2 = "testpass123"
        first_name = "Test"
        last_name = "User"
        role = "customer"
    } | ConvertTo-Json

    $userResponse = Invoke-RestMethod -Uri "http://localhost:8000/api/users/register" `
        -Method POST `
        -ContentType "application/json" `
        -Body $userBody

    Write-Host "User created successfully!" -ForegroundColor Green
    $userResponse | ConvertTo-Json -Depth 10
    $userId = $userResponse.username
    Write-Host ""
} catch {
    Write-Host "Error creating user: $_" -ForegroundColor Red
    $userId = "testuser"
    Write-Host "Continuing with username: $userId" -ForegroundColor Yellow
}
Write-Host ""
Start-Sleep -Seconds 2

# Step 2: Create Product
Write-Host "Step 2: Creating Product in Product Service" -ForegroundColor Blue
Write-Host "POST http://localhost:8080/products" -ForegroundColor Gray
Write-Host ""

try {
    $productBody = @{
        name = "Test Product"
        description = "A test product for API flow testing"
        price = 99.99
        category = "Electronics"
        vendor_id = "vendor123"
        inventory = 100
    } | ConvertTo-Json

    $productResponse = Invoke-RestMethod -Uri "http://localhost:8080/products" `
        -Method POST `
        -ContentType "application/json" `
        -Body $productBody

    Write-Host "Product created successfully!" -ForegroundColor Green
    $productResponse | ConvertTo-Json -Depth 10
    $productId = $productResponse.id
    $productName = $productResponse.name
    $productPrice = $productResponse.price
    Write-Host ""
} catch {
    Write-Host "Error creating product: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""
Start-Sleep -Seconds 2

# Step 3: Create Order
Write-Host "Step 3: Creating Order in Order Service" -ForegroundColor Blue
Write-Host "POST http://localhost:8001/api/v1/orders" -ForegroundColor Gray
Write-Host ""

try {
    $orderBody = @{
        user_id = $userId
        items = @(@{
            product_id = $productId
            product_name = $productName
            quantity = 2
            unit_price = $productPrice
        })
    } | ConvertTo-Json -Depth 10

    $orderResponse = Invoke-RestMethod -Uri "http://localhost:8001/api/v1/orders" `
        -Method POST `
        -ContentType "application/json" `
        -Body $orderBody

    Write-Host "Order created successfully!" -ForegroundColor Green
    $orderResponse | ConvertTo-Json -Depth 10
    $orderId = $orderResponse.id
    Write-Host ""
} catch {
    Write-Host "Error creating order: $_" -ForegroundColor Red
    Write-Host $_.Exception.Response -ForegroundColor Red
    exit 1
}
Write-Host ""
Start-Sleep -Seconds 2

# Summary
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "Summary" -ForegroundColor Green
Write-Host "==========================================" -ForegroundColor Cyan
Write-Host "1. User created: $userId" -ForegroundColor White
Write-Host "2. Product created: $productId" -ForegroundColor White
Write-Host "3. Order created: $orderId" -ForegroundColor White
Write-Host ""
Write-Host "Services:" -ForegroundColor Yellow
Write-Host "  - Auth Service: http://localhost:8000" -ForegroundColor White
Write-Host "  - Product Service: http://localhost:8080" -ForegroundColor White
Write-Host "  - Order Service: http://localhost:8001" -ForegroundColor White
Write-Host ""
Write-Host "Admin Interfaces:" -ForegroundColor Yellow
Write-Host "  - Order Admin: http://localhost:8001/admin" -ForegroundColor White
Write-Host "  - Product Admin: http://localhost:8080/admin" -ForegroundColor White
Write-Host "  - Django Admin: http://localhost:8000/admin" -ForegroundColor White
Write-Host ""
Write-Host "RabbitMQ:" -ForegroundColor Yellow
Write-Host "  - Management UI: http://localhost:15672" -ForegroundColor White
Write-Host "  - Order events are published when orders are created/updated" -ForegroundColor White
Write-Host ""
Write-Host "Done!" -ForegroundColor Green

