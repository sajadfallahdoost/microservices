# Multi-Service Marketplace Platform

A modular e-commerce microservices platform demonstrating polyglot persistence, event-driven architecture, and modern DevOps practices across multiple technologies.

## 🏗️ Architecture

```
                           ┌─────────────────────┐
                           │   API Gateway       │
                           │     (Nginx)         │
                           │    Port: 8080       │
                           └──────────┬──────────┘
                                      │
         ┌────────────────────────────┼────────────────────────────┐
         │                            │                            │
         ▼                            ▼                            ▼
  ┌─────────────┐            ┌─────────────┐            ┌─────────────┐
  │    Auth     │            │   Product   │            │    Order    │
  │  (Django)   │            │    (Go)     │            │  (FastAPI)  │
  │ Port: 8000  │            │ Port: 8080  │            │ Port: 8001  │
  └──────┬──────┘            └──────┬──────┘            └──────┬──────┘
         │                          │                          │
         ▼                          ▼                          ▼
    PostgreSQL                   MongoDB                  PostgreSQL
                                                          + Redis
                                      │
                                      ▼
                              ┌──────────────┐
                              │   RabbitMQ   │
                              │    Message   │
                              │    Broker    │
                              └──────┬───────┘
                                     │
         ┌───────────────────────────┼───────────────────────────┐
         │                           │                           │
         ▼                           ▼                           ▼
  ┌─────────────┐            ┌─────────────┐            ┌─────────────┐
  │  Analytics  │            │Notification │            │   Payment   │
  │    (Go)     │            │  (Node.js)  │            │    (C#)     │
  │ Port: 8082  │            │ Port: 8070  │            │ Port: 8083  │
  └──────┬──────┘            └─────────────┘            └──────┬──────┘
         │                                                      │
         ▼                                                      ▼
    PostgreSQL                                              Oracle DB
    
                              ┌─────────────┐
                              │   Invoice   │
                              │  (Django)   │
                              │ Port: 8085  │
                              └──────┬──────┘
                                     │
                                     ▼
                                PostgreSQL
```

## 🚀 Quick Start

### Prerequisites

- Docker and Docker Compose
- Git

### Start All Services

```bash
# Clone the repository
git clone <repository-url>
cd microservice/backend

# Start all services
docker-compose --profile all up -d

# Check service status
docker-compose ps

# View logs
docker-compose logs -f
```

### Start Individual Services

```bash
# Start only the Auth service
docker-compose --profile auth up -d

# Start only the Product service
docker-compose --profile product up -d

# Start only the Order service
docker-compose --profile order up -d

# Start only the Payment service
docker-compose --profile payment up -d

# Start only the Notification service
docker-compose --profile notification up -d

# Start only the Analytics service
docker-compose --profile analytics up -d

# Start only the Invoice service
docker-compose --profile invoice up -d

# Start monitoring stack
docker-compose --profile monitoring up -d

# Start API Gateway
docker-compose --profile gateway up -d
```

## 📦 Services Overview

| Service | Technology | Database | Port | Profile |
|---------|-----------|----------|------|---------|
| **Auth** | Django + DRF | PostgreSQL | 8000 | `auth` |
| **Product** | Go + Fiber | MongoDB | 8080 | `product` |
| **Order** | FastAPI | PostgreSQL + Redis | 8001 | `order` |
| **Payment** | ASP.NET Core | Oracle | 8083 | `payment` |
| **Notification** | Node.js + TypeScript | - | 8070 | `notification` |
| **Analytics** | Go | PostgreSQL | 8082 | `analytics` |
| **Invoice** | Django + DRF | PostgreSQL | 8085 | `invoice` |
| **Gateway** | Nginx | - | 8080 | `gateway` |

### 1. Authentication Service
**Django-based service for user management and JWT authentication**

- User registration and login
- JWT token generation and validation
- Role-based access control (admin, vendor, customer)
- Password reset and email verification

**Documentation**: [services/auth/README.md](services/auth/README.md)

```bash
# Start service
docker-compose --profile auth up -d

# Health check
curl http://localhost:8000/api/users/health/
```

### 2. Product Catalog Service
**Go-based high-performance product catalog with MongoDB**

- Product CRUD operations
- Inventory management
- Category management
- Fast search and filtering

**Documentation**: [services/product/README.md](services/product/README.md)

```bash
# Start service
docker-compose --profile product up -d

# Health check
curl http://localhost:8080/internal/health
```

### 3. Order Management Service
**FastAPI service with Redis caching and RabbitMQ events**

- Shopping cart management (Redis)
- Order creation and tracking
- Order status updates
- Event publishing to RabbitMQ

**Documentation**: [services/order/README.md](services/order/README.md)

```bash
# Start service
docker-compose --profile order up -d

# Health check
curl http://localhost:8001/api/v1/internal/health
```

### 4. Payment Service
**ASP.NET Core service with Oracle Database**

- Payment processing with mock gateway
- Refund handling
- Transaction logging
- Payment status tracking

**Documentation**: [services/payment/README.md](services/payment/README.md)

```bash
# Start service
docker-compose --profile payment up -d

# Health check (wait ~60s for Oracle to initialize)
curl http://localhost:8083/health
```

### 5. Notification Service
**Node.js service consuming RabbitMQ events**

- Email/SMS notifications
- Order event handling
- Payment event handling
- Event-driven architecture

**Documentation**: [services/notification/README.md](services/notification/README.md)

```bash
# Start service
docker-compose --profile notification up -d

# Health check
curl http://localhost:8070/health
```

### 6. Analytics Service
**Go service for event tracking and metrics**

- Event ingestion and storage
- Metrics collection
- Data aggregation
- RabbitMQ event consumption

**Documentation**: [services/analytics/README.md](services/analytics/README.md)

```bash
# Start service
docker-compose --profile analytics up -d

# Health check
curl http://localhost:8082/internal/health
```

### 7. Invoice Service
**Django service aggregating data from multiple services**

- Invoice generation for delivered orders
- Service orchestration (Order, Product, Auth)
- Automatic tax calculation (10%)
- Duplicate prevention

**Documentation**: [services/invoice/README.md](services/invoice/README.md)

```bash
# Start service
docker-compose --profile invoice up -d

# Health check
curl http://localhost:8085/api/health/
```

## 📚 Documentation

Comprehensive documentation is available in the `/docs` folder:

- **[Quick Start Guide](docs/QUICK_START.md)** - Get started quickly
- **[Architecture Overview](docs/ARCHITECTURE.md)** - System design and patterns
- **[API Guide](docs/API_GUIDE.md)** - API usage examples
- **[Invoice Service](docs/INVOICE_SERVICE.md)** - Invoice service details
- **[Testing Guide](docs/TESTING.md)** - Testing scenarios and scripts
- **[Docker Commands](docs/DOCKER_COMMANDS.md)** - Docker reference
- **[RabbitMQ Info](docs/RABBITMQ_INFO.md)** - Message queue setup
- **[Service Communication](docs/SERVICE_COMMUNICATION.md)** - Inter-service communication

## 🔧 Infrastructure

### Message Broker
- **RabbitMQ**: http://localhost:15672 (guest/guest)
- Event-driven async communication
- Order and payment events

### Monitoring
- **Prometheus**: http://localhost:9090
- **Grafana**: http://localhost:3001 (admin/admin)

### API Gateway
- **Nginx**: http://localhost:8080
- Routes requests to appropriate services

## 🧪 Testing

Test scripts are available in the `/scripts` folder:

```bash
# Test complete flow (all services)
bash scripts/test_complete_flow.sh

# Test API flow
bash scripts/test_api_flow.sh

# Test invoice flow
bash scripts/test_invoice_flow.sh

# Windows PowerShell
powershell scripts/test_invoice_flow.ps1
```

## 🌐 API Access

### Through API Gateway (Port 8080)
- Auth: `http://localhost:8080/auth/api/v1/auth/*`
- Product: `http://localhost:8080/products/*`
- Order: `http://localhost:8080/orders/api/v1/*`
- Payment: `http://localhost:8080/payments/api/v1/*`
- Analytics: `http://localhost:8080/metrics/*`
- Invoice: `http://localhost:8080/invoices/api/*`

### Direct Service Access
- Auth: http://localhost:8000
- Product: http://localhost:8080
- Order: http://localhost:8001
- Payment: http://localhost:8083
- Notification: http://localhost:8070
- Analytics: http://localhost:8082
- Invoice: http://localhost:8085

## 📖 API Documentation

Each service provides interactive API documentation:

- **Auth**: http://localhost:8000/swagger/
- **Product**: http://localhost:8080/swagger
- **Order**: http://localhost:8001/docs
- **Analytics**: http://localhost:8082/swagger (when available)
- **Invoice**: http://localhost:8085/swagger/

## 🔐 Admin Interfaces

- **Auth Admin**: http://localhost:8000/admin
- **Order Admin**: http://localhost:8001/admin
- **Product Admin**: http://localhost:8080/admin
- **Invoice Admin**: http://localhost:8085/admin
- **RabbitMQ Management**: http://localhost:15672
- **Grafana Dashboards**: http://localhost:3001

## 🗃️ Database Technologies

| Database | Services | Purpose |
|----------|----------|---------|
| **PostgreSQL** | Auth, Order, Analytics, Invoice | ACID transactions, relational data |
| **MongoDB** | Product | Flexible schema, document storage |
| **Redis** | Order | Fast cart caching |
| **Oracle** | Payment | Enterprise-grade financial data |

## 🔄 Event-Driven Architecture

Services communicate asynchronously via RabbitMQ:

**Events Published:**
- `order.created` - New order created
- `order.status_changed` - Order status updated
- `order.cancelled` - Order cancelled
- `payment.succeeded` - Payment successful
- `payment.failed` - Payment failed

**Event Consumers:**
- **Notification Service**: Sends notifications for order/payment events
- **Analytics Service**: Tracks all events for metrics

## 🛠️ Common Commands

### Service Management
```bash
# Start all services
docker-compose --profile all up -d

# Stop all services
docker-compose --profile all down

# Restart a specific service
docker-compose restart <service-name>

# View logs for specific service
docker-compose logs -f <service-name>

# Check service status
docker-compose ps
```

### Database Access
```bash
# PostgreSQL (Auth service)
docker-compose exec postgres-auth-auth psql -U authuser -d authdb

# MongoDB (Product service)
docker-compose exec mongo-product mongosh -u mongouser -p mongopass

# Redis (Order service)
docker-compose exec redis-order redis-cli

# Oracle (Payment service)
docker-compose exec oracle-payment sqlplus oracleuser/oraclepass@XEPDB1
```

### Development Commands
```bash
# Auth service
docker-compose exec auth python manage.py makemigrations
docker-compose exec auth python manage.py migrate
docker-compose exec auth python manage.py createsuperuser

# Invoice service
docker-compose exec invoice python manage.py makemigrations
docker-compose exec invoice python manage.py migrate
docker-compose exec invoice python manage.py createsuperuser

# Rebuild a service
docker-compose --profile <service> build --no-cache
docker-compose --profile <service> up -d
```

## 🚢 Deployment

### Docker Compose (Local/Development)
```bash
# Full stack
docker-compose --profile all up -d

# Individual services
docker-compose --profile auth --profile product --profile order up -d
```

### Kubernetes (Production)
```bash
# Apply namespace
kubectl apply -f k8s/namespaces.yaml

# Deploy gateway
kubectl apply -f k8s/gateway/

# Deploy monitoring
kubectl apply -f k8s/monitoring/
```

## 📊 Monitoring and Observability

- **Prometheus** metrics from all services
- **Grafana** dashboards for visualization
- Health check endpoints on all services
- Container logs via Docker/Kubernetes
- RabbitMQ management UI for message tracking

## 🔒 Security

- JWT-based authentication
- Environment variables for secrets
- Database credentials per service
- Network isolation via Docker networks
- Role-based access control

## 🎯 Key Features

✅ **Polyglot Architecture** - Multiple languages and frameworks  
✅ **Polyglot Persistence** - Different databases for different needs  
✅ **Event-Driven** - Async communication via RabbitMQ  
✅ **Service Independence** - Services can be deployed separately  
✅ **Auto-Initialization** - Database migrations and setup on startup  
✅ **Health Checks** - All services expose health endpoints  
✅ **API Documentation** - Swagger/OpenAPI for all services  
✅ **Admin Interfaces** - UI for managing data  
✅ **Monitoring Ready** - Prometheus + Grafana integration  
✅ **CI/CD Ready** - GitHub Actions workflows included  

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## 📝 License

This project is licensed under the MIT License.

## 🆘 Troubleshooting

### Services not starting
```bash
# Check Docker daemon
docker ps

# Check service logs
docker-compose logs <service-name>

# Rebuild and restart
docker-compose --profile <service> build --no-cache
docker-compose --profile <service> up -d
```

### Database connection errors
- Ensure database containers are running
- Check environment variables in docker-compose.yml
- Wait for databases to fully initialize (Oracle takes ~60s)

### Port conflicts
- Check if ports are already in use: `netstat -an | grep <port>`
- Change port mappings in docker-compose.yml if needed

### Memory issues
- Increase Docker memory allocation
- Start services individually instead of all at once
- Monitor with: `docker stats`

## 📞 Support

For issues, questions, or contributions:
- Check service-specific README in `services/<service>/`
- Review documentation in `docs/`
- Check test scripts in `scripts/`

---

**Built with ❤️ using Docker, Django, Go, FastAPI, ASP.NET Core, Node.js, and more!**
