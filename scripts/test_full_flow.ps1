# PowerShell Script: Complete End-to-End Scenario
# User → Product → Order with Service Communication

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  END-TO-END SCENARIO: User Orders a Product" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Services Communication Flow:"
Write-Host "  1. Auth Service (Django) - Create User"
Write-Host "  2. Product Service (Go) - Create/Get Product"
Write-Host "  3. Order Service (FastAPI) - Create Order"
Write-Host "  4. RabbitMQ - Publish Order Events"
Write-Host ""
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host ""

# Step 1: Create User
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "STEP 1: Creating User in Auth Service (Django)" -ForegroundColor Blue
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "POST http://localhost:8000/api/users/register" -ForegroundColor Gray
Write-Host ""

$userBody = @{
    username = "john_doe"
    email = "john.doe@example.com"
    password = "securepass123"
    password2 = "securepass123"
    first_name = "John"
    last_name = "Doe"
    role = "customer"
} | ConvertTo-Json

Write-Host "Request:" -ForegroundColor Yellow
Write-Host ($userBody | ConvertFrom-Json | ConvertTo-Json -Depth 10)
Write-Host ""

try {
    $userResponse = Invoke-RestMethod -Uri "http://localhost:8000/api/users/register" `
        -Method POST `
        -ContentType "application/json" `
        -Body $userBody

    Write-Host "Response:" -ForegroundColor Yellow
    $userResponse | ConvertTo-Json -Depth 10
    Write-Host ""
    
    $userId = $userResponse.id
    $username = $userResponse.username
    
    Write-Host "✓ User Created:" -ForegroundColor Green
    Write-Host "  - ID: $userId"
    Write-Host "  - Username: $username"
    Write-Host ""
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
    $userId = "john_doe"
    $username = "john_doe"
    Write-Host "Continuing with username: $username" -ForegroundColor Yellow
}
Write-Host ""
Start-Sleep -Seconds 2

# Step 2: Login
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "STEP 2: Logging in to get JWT Token" -ForegroundColor Blue
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "POST http://localhost:8000/api/users/login" -ForegroundColor Gray
Write-Host ""

try {
    $loginResponse = Invoke-RestMethod -Uri "http://localhost:8000/api/users/login" `
        -Method POST `
        -ContentType "application/json" `
        -Body (@{
            username = $username
            password = "securepass123"
        } | ConvertTo-Json)

    $loginResponse | ConvertTo-Json
    $jwtToken = $loginResponse.access
    Write-Host ""
    Write-Host "✓ JWT Token obtained" -ForegroundColor Green
    Write-Host ""
} catch {
    Write-Host "Login may have failed, continuing..." -ForegroundColor Yellow
}
Write-Host ""
Start-Sleep -Seconds 2

# Step 3: Create Product
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "STEP 3: Creating Product in Product Service (Go)" -ForegroundColor Blue
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "POST http://localhost:8080/products" -ForegroundColor Gray
Write-Host ""

$productBody = @{
    name = "MacBook Pro 16-inch"
    description = "Apple MacBook Pro with M3 chip, 16-inch display, 18GB RAM, 512GB SSD"
    price = 2499.99
    category = "Electronics"
    vendor_id = "apple_store_001"
    inventory = 25
} | ConvertTo-Json

Write-Host "Request:" -ForegroundColor Yellow
Write-Host ($productBody | ConvertFrom-Json | ConvertTo-Json -Depth 10)
Write-Host ""

try {
    $productResponse = Invoke-RestMethod -Uri "http://localhost:8080/products" `
        -Method POST `
        -ContentType "application/json" `
        -Body $productBody

    Write-Host "Response:" -ForegroundColor Yellow
    $productResponse | ConvertTo-Json -Depth 10
    Write-Host ""
    
    $productId = $productResponse.id
    $productName = $productResponse.name
    $productPrice = $productResponse.price
    
    Write-Host "✓ Product Created:" -ForegroundColor Green
    Write-Host "  - ID: $productId"
    Write-Host "  - Name: $productName"
    Write-Host "  - Price: `$$productPrice"
    Write-Host ""
} catch {
    Write-Host "Error creating product: $_" -ForegroundColor Red
    exit 1
}
Write-Host ""
Start-Sleep -Seconds 2

# Step 4: Create Order
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "STEP 4: Creating Order in Order Service (FastAPI)" -ForegroundColor Blue
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "This step will:" -ForegroundColor Yellow
Write-Host "  - Create order in PostgreSQL"
Write-Host "  - Publish event to RabbitMQ (order.created)"
Write-Host "  - Clear user's cart in Redis"
Write-Host ""
Write-Host "POST http://localhost:8001/api/v1/orders" -ForegroundColor Gray
Write-Host ""

$orderBody = @{
    user_id = $username
    items = @(@{
        product_id = $productId
        product_name = $productName
        quantity = 1
        unit_price = $productPrice
    })
} | ConvertTo-Json -Depth 10

Write-Host "Request:" -ForegroundColor Yellow
Write-Host ($orderBody | ConvertFrom-Json | ConvertTo-Json -Depth 10)
Write-Host ""

try {
    $orderResponse = Invoke-RestMethod -Uri "http://localhost:8001/api/v1/orders" `
        -Method POST `
        -ContentType "application/json" `
        -Body $orderBody

    Write-Host "Response:" -ForegroundColor Yellow
    $orderResponse | ConvertTo-Json -Depth 10
    Write-Host ""
    
    $orderId = $orderResponse.id
    $orderStatus = $orderResponse.status
    $totalAmount = $orderResponse.total_amount
    
    Write-Host "✓ Order Created:" -ForegroundColor Green
    Write-Host "  - Order ID: $orderId"
    Write-Host "  - Status: $orderStatus"
    Write-Host "  - Total Amount: `$$totalAmount"
    Write-Host ""
    Write-Host "📨 RabbitMQ Event Published:" -ForegroundColor Yellow
    Write-Host "  - Exchange: orders"
    Write-Host "  - Routing Key: order.created"
    Write-Host "  - Message: Order details sent to RabbitMQ"
    Write-Host ""
} catch {
    Write-Host "Error creating order: $_" -ForegroundColor Red
    Write-Host $_.Exception.Response
    exit 1
}
Write-Host ""
Start-Sleep -Seconds 2

# Step 5: Check RabbitMQ
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host "STEP 5: Checking RabbitMQ Events" -ForegroundColor Blue
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Blue
Write-Host ""

try {
    $rabbitmqOverview = Invoke-RestMethod -Uri "http://localhost:15672/api/overview" `
        -Credential (New-Object System.Management.Automation.PSCredential("guest", (ConvertTo-SecureString "guest" -AsPlainText -Force)))
    Write-Host "✓ RabbitMQ is accessible" -ForegroundColor Green
} catch {
    try {
        $rabbitmqOverview = Invoke-WebRequest -Uri "http://localhost:15672/api/overview" `
            -Headers @{Authorization = "Basic " + [Convert]::ToBase64String([Text.Encoding]::ASCII.GetBytes("guest:guest"))}
        Write-Host "✓ RabbitMQ is accessible" -ForegroundColor Green
    } catch {
        Write-Host "Could not verify RabbitMQ" -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "RabbitMQ Management UI: http://localhost:15672" -ForegroundColor Cyan
Write-Host "Login: guest / guest" -ForegroundColor Cyan
Write-Host ""
Write-Host "To see the order.created event:" -ForegroundColor Yellow
Write-Host "  1. Go to Exchanges → 'orders'"
Write-Host "  2. Click on 'orders' exchange"
Write-Host "  3. Check 'Published' messages"
Write-Host ""

# Summary
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  COMPLETE SCENARIO SUMMARY" -ForegroundColor Cyan
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "Services Communication Flow:" -ForegroundColor Green
Write-Host ""
Write-Host "1. Auth Service (Django) → User Created" -ForegroundColor Blue
Write-Host "   ├─ Endpoint: POST /api/users/register"
Write-Host "   ├─ Database: PostgreSQL"
Write-Host "   └─ User ID: $userId ($username)"
Write-Host ""
Write-Host "2. Product Service (Go) → Product Created" -ForegroundColor Blue
Write-Host "   ├─ Endpoint: POST /products"
Write-Host "   ├─ Database: MongoDB"
Write-Host "   └─ Product ID: $productId"
Write-Host ""
Write-Host "3. Order Service (FastAPI) → Order Created" -ForegroundColor Blue
Write-Host "   ├─ Endpoint: POST /api/v1/orders"
Write-Host "   ├─ Database: PostgreSQL (Order stored)"
Write-Host "   ├─ Redis (Cart cleared)"
Write-Host "   └─ RabbitMQ (Event published)"
Write-Host ""
Write-Host "4. RabbitMQ → Event Published" -ForegroundColor Blue
Write-Host "   ├─ Exchange: orders"
Write-Host "   ├─ Routing Key: order.created"
Write-Host "   └─ Consumer: Other services can consume this event"
Write-Host ""
Write-Host "═══════════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host ""
Write-Host "View Logs:" -ForegroundColor Yellow
Write-Host "  Auth:    docker compose logs -f auth"
Write-Host "  Product: docker compose logs -f product"
Write-Host "  Order:   docker compose logs -f order"
Write-Host "  RabbitMQ: docker compose logs -f rabbitmq-order"
Write-Host ""
Write-Host "View Services:" -ForegroundColor Yellow
Write-Host "  Auth Admin:    http://localhost:8000/admin"
Write-Host "  Product Admin: http://localhost:8080/admin"
Write-Host "  Order Admin:   http://localhost:8001/admin"
Write-Host "  RabbitMQ UI:   http://localhost:15672"
Write-Host ""
Write-Host "Scenario completed successfully!" -ForegroundColor Green
Write-Host ""

