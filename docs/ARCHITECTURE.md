# Microservices Architecture Overview

## System Architecture

This project implements a comprehensive e-commerce microservices architecture with seven independent services, each using different technologies and databases to demonstrate polyglot persistence and diverse tech stacks.

```
┌─────────────────────────────────────────────────────────────────────────┐
│                          API Gateway (Nginx)                            │
│                          Port: 8080                                     │
└────────────────────────────┬────────────────────────────────────────────┘
                             │
        ┌────────────────────┼────────────────────┐
        │                    │                    │
        ▼                    ▼                    ▼
┌──────────────┐     ┌──────────────┐    ┌──────────────┐
│    Auth      │     │   Product    │    │    Order     │
│  (Django)    │     │     (Go)     │    │  (FastAPI)   │
│  Port: 8000  │     │  Port: 8080  │    │  Port: 8001  │
└──────┬───────┘     └──────┬───────┘    └──────┬───────┘
       │                    │                    │
       ▼                    ▼                    ▼
  PostgreSQL             MongoDB            PostgreSQL
                                                 + Redis
                                                 
        │                                        │
        └────────────────┬───────────────────────┘
                         │
                         ▼
                  ┌─────────────┐
                  │  RabbitMQ   │
                  │   Message   │
                  │   Broker    │
                  └──────┬──────┘
                         │
        ┌────────────────┼────────────────────┐
        │                │                    │
        ▼                ▼                    ▼
┌──────────────┐  ┌──────────────┐   ┌──────────────┐
│  Analytics   │  │ Notification │   │   Payment    │
│    (Go)      │  │   (Node.js)  │   │    (C#)      │
│ Port: 8082   │  │  Port: 8070  │   │  Port: 8083  │
└──────┬───────┘  └──────────────┘   └──────┬───────┘
       │                                     │
       ▼                                     ▼
  PostgreSQL                              Oracle DB
  
                         │
                         ▼
                  ┌──────────────┐
                  │   Invoice    │
                  │   (Django)   │
                  │  Port: 8085  │
                  └──────┬───────┘
                         │
                         ▼
                    PostgreSQL
```

## Services Overview

### 1. Authentication Service (Auth)
**Technology**: Python + Django + Django REST Framework  
**Database**: PostgreSQL  
**Port**: 8000

**Responsibilities:**
- User registration and login
- JWT token generation and validation
- Role-based access control (admin, vendor, customer)
- Email verification and password reset
- User profile management

**Key Endpoints:**
- `POST /api/users/register/` - User registration
- `POST /api/users/login/` - User login
- `GET /api/users/profile/` - Get user profile
- `GET /api/users/health/` - Health check

### 2. Product Catalog Service
**Technology**: Go (Golang) + Fiber Framework  
**Database**: MongoDB  
**Port**: 8080

**Responsibilities:**
- Product CRUD operations
- Inventory management
- Vendor product management
- Product search and filtering
- Category management

**Key Endpoints:**
- `GET /products` - List products
- `POST /products` - Create product
- `GET /products/:id` - Get product by ID
- `PUT /products/:id` - Update product
- `DELETE /products/:id` - Delete product
- `GET /internal/health` - Health check

### 3. Order Management Service
**Technology**: Python + FastAPI  
**Databases**: PostgreSQL (orders) + Redis (cart)  
**Port**: 8001

**Responsibilities:**
- Shopping cart management (Redis)
- Order creation and tracking
- Order status updates
- RabbitMQ event publishing
- Order history

**Key Endpoints:**
- `GET /api/v1/carts/:user_id` - Get user cart
- `POST /api/v1/carts/:user_id/items` - Add item to cart
- `POST /api/v1/orders` - Create order
- `GET /api/v1/orders/:id` - Get order details
- `PATCH /api/v1/orders/:id` - Update order status
- `GET /api/v1/internal/health` - Health check

**Events Published:**
- `order.created` - When a new order is created
- `order.status_changed` - When order status updates
- `order.cancelled` - When an order is cancelled

### 4. Payment Service
**Technology**: C# + ASP.NET Core  
**Database**: Oracle Database  
**Port**: 8083 (internally 8080)

**Responsibilities:**
- Payment processing with mock gateway
- Refund handling
- Transaction logging
- Payment status tracking

**Key Endpoints:**
- `POST /api/v1/payments` - Create payment
- `GET /api/v1/payments/:id` - Get payment details
- `POST /api/v1/payments/:id/capture` - Capture payment
- `POST /api/v1/payments/:id/refund` - Refund payment
- `GET /internal/health` - Health check

### 5. Notification Service
**Technology**: Node.js + TypeScript  
**Message Queue**: RabbitMQ Consumer  
**Port**: 8070

**Responsibilities:**
- Email/SMS notifications
- RabbitMQ event consumption
- Order and payment event handling
- Notification history

**Key Endpoints:**
- `GET /internal/health` - Health check

**Events Consumed:**
- `order.created` - Send order confirmation
- `order.status_changed` - Send status update
- `payment.succeeded` - Send payment confirmation
- `payment.failed` - Send payment failure notice

### 6. Analytics Service
**Technology**: Go (Golang)  
**Database**: PostgreSQL  
**Port**: 8082

**Responsibilities:**
- Event ingestion and storage
- Metrics collection
- Data aggregation
- Analytics reporting
- RabbitMQ event consumption

**Key Endpoints:**
- `POST /events` - Create event
- `GET /events` - List events
- `GET /metrics` - Get metrics
- `POST /metrics` - Create metric
- `GET /internal/health` - Health check

**Events Consumed:**
- All order events for analytics
- All payment events for analytics
- Custom audit events

### 7. Invoice Service
**Technology**: Python + Django + Django REST Framework  
**Database**: PostgreSQL  
**Port**: 8085

**Responsibilities:**
- Invoice/factor generation for delivered orders
- Aggregates data from Order, Product, and Auth services
- Automatic tax calculation (10%)
- Invoice numbering and tracking
- Prevents duplicate invoice generation

**Key Endpoints:**
- `GET /api/invoices/generate/?order_id=<id>` - Generate invoice for delivered order
- `GET /api/invoices/` - List all invoices (with filters)
- `GET /api/invoices/<invoice_number>/` - Get invoice details
- `GET /api/health/` - Health check

**Service Dependencies:**
- Calls Order Service for order details
- Calls Product Service for product information
- Calls Auth Service for user details

## Infrastructure Components

### API Gateway
**Technology**: Nginx  
**Port**: 8080

**Responsibilities:**
- Reverse proxy for all services
- Load balancing
- SSL termination (in production)
- Request routing

**Routes:**
- `/auth/*` → Auth Service (8000)
- `/products/*` → Product Service (8080)
- `/orders/*` → Order Service (8001)
- `/payments/*` → Payment Service (8083)
- `/metrics/*` → Analytics Service (8082)
- `/invoices/*` → Invoice Service (8085)

### Message Broker
**Technology**: RabbitMQ 3 with Management Plugin  
**Ports**: 5672 (AMQP), 15672 (Management UI)

**Exchanges:**
- `orders` - Order-related events
- `payments` - Payment-related events
- `audit` - Audit trail events

**Queues:**
- Dynamically created by consuming services
- Analytics queue for all events
- Notification queue for customer alerts

### Monitoring Stack

#### Prometheus
**Port**: 9090

**Responsibilities:**
- Metrics scraping from all services
- Time-series data storage
- Alerting rules
- Service health monitoring

#### Grafana
**Port**: 3001

**Responsibilities:**
- Metrics visualization
- Pre-configured dashboards
- Alerting and notifications
- Prometheus data source integration

## Communication Patterns

### Synchronous Communication (REST APIs)

1. **Client → Gateway → Services**
   - All external requests go through API Gateway
   - Gateway routes to appropriate service
   - Services respond with JSON

2. **Service-to-Service**
   - Invoice Service calls Order, Product, and Auth services directly
   - Synchronous HTTP requests with timeouts
   - Fallback handling for service unavailability

### Asynchronous Communication (Message Queue)

1. **Event Publishing**
   - Order Service publishes events to RabbitMQ
   - Payment Service publishes payment events
   - Events are fire-and-forget

2. **Event Consumption**
   - Notification Service consumes order/payment events
   - Analytics Service consumes all events
   - Multiple consumers can listen to same event

**Event Flow:**
```
Order Service → RabbitMQ → [Notification, Analytics]
Payment Service → RabbitMQ → [Notification, Analytics]
```

## Data Storage Strategy (Polyglot Persistence)

### PostgreSQL
**Used by**: Auth, Order, Analytics, Invoice

**Why:**
- ACID compliance for transactions
- Relational data (users, orders, invoices)
- Strong consistency requirements
- Complex queries and joins

### MongoDB
**Used by**: Product

**Why:**
- Flexible schema for product attributes
- Document-oriented storage
- Fast reads for catalog browsing
- Horizontal scalability

### Redis
**Used by**: Order (cart storage)

**Why:**
- In-memory performance for cart operations
- Session/cache management
- TTL support for temporary data
- Fast read/write operations

### Oracle Database
**Used by**: Payment

**Why:**
- Enterprise-grade database for financial data
- Strong ACID guarantees
- Advanced security features
- Transaction integrity

## Deployment Architecture

### Docker Compose (Local Development)

**Profiles:**
- `auth` - Auth service only
- `product` - Product service only
- `order` - Order service only
- `payment` - Payment service only
- `notification` - Notification service only
- `analytics` - Analytics service only
- `invoice` - Invoice service only
- `infra` - Infrastructure services (databases, RabbitMQ, Redis)
- `monitoring` - Prometheus + Grafana
- `gateway` - API Gateway
- `all` - All services together

**Usage:**
```bash
# Start specific service
docker-compose --profile auth up -d

# Start all services
docker-compose --profile all up -d
```

### Kubernetes (Production Ready)

**Namespaces:**
- `marketplace` - Main application namespace
- `monitoring` - Monitoring stack

**Components:**
- Deployments for each service
- Services for inter-service communication
- ConfigMaps for configuration
- Secrets for sensitive data
- Ingress for external access
- Persistent Volumes for databases

## Security Considerations

### Authentication & Authorization
- JWT-based authentication from Auth Service
- Token validation on protected endpoints
- Role-based access control (RBAC)

### Service-to-Service Communication
- Internal network isolation
- API keys for inter-service calls (in production)
- Rate limiting on gateway

### Database Security
- Unique credentials per service
- Network isolation per database
- Encrypted connections (in production)

## Scalability

### Horizontal Scaling
- All services are stateless (except databases)
- Can scale individual services independently
- Load balancing via gateway/k8s

### Vertical Scaling
- Database scaling via read replicas
- Redis clustering for high availability
- MongoDB sharding for large catalogs

### Caching Strategy
- Redis for cart and session data
- Application-level caching in services
- CDN for static assets (gateway)

## Resilience Patterns

### Circuit Breaker
- Prevent cascading failures
- Fallback responses when services are down
- Implemented in Invoice Service for external calls

### Retry Logic
- Automatic retries with exponential backoff
- Dead letter queues for failed messages

### Health Checks
- All services expose `/health` or `/internal/health`
- Kubernetes liveness/readiness probes
- Monitoring stack alerts on failures

## Development Workflow

### Local Development
1. Start required infrastructure: `docker-compose --profile infra up -d`
2. Start service you're working on: `docker-compose --profile <service> up -d`
3. Develop and test
4. View logs: `docker-compose logs -f <service>`

### Testing
- Unit tests per service
- Integration tests with test containers
- End-to-end test scripts provided
- API documentation for manual testing

### CI/CD Pipeline
- **Build**: Multi-arch Docker images
- **Test**: Automated test suite
- **Publish**: GitHub Container Registry
- **Deploy**: Kubernetes manifests

## Technology Choices Rationale

| Technology | Purpose | Why Chosen |
|------------|---------|------------|
| Django | Auth, Invoice | Full-featured framework, ORM, admin panel |
| Go | Product, Analytics | High performance, concurrency, low memory |
| FastAPI | Order | Modern Python, async support, auto docs |
| ASP.NET Core | Payment | Enterprise features, Oracle integration |
| Node.js | Notification | Event-driven, async I/O, npm ecosystem |
| PostgreSQL | Multiple | ACID, reliability, feature-rich |
| MongoDB | Product | Flexible schema, horizontal scaling |
| Redis | Cart | In-memory speed, TTL support |
| Oracle | Payment | Enterprise-grade, financial compliance |
| RabbitMQ | Messaging | Reliable messaging, routing flexibility |
| Nginx | Gateway | High performance, battle-tested |

## API Documentation

Each service provides interactive API documentation:

- **Auth Service**: http://localhost:8000/swagger/
- **Product Service**: http://localhost:8080/swagger
- **Order Service**: http://localhost:8001/docs
- **Payment Service**: http://localhost:8083/swagger (when available)
- **Analytics Service**: http://localhost:8082/swagger (when available)
- **Invoice Service**: http://localhost:8085/swagger/

## Admin Interfaces

- **Auth Service**: http://localhost:8000/admin
- **Order Service**: http://localhost:8001/admin
- **Product Service**: http://localhost:8080/admin
- **Invoice Service**: http://localhost:8085/admin
- **RabbitMQ Management**: http://localhost:15672
- **Grafana**: http://localhost:3001

## Monitoring and Observability

### Logs
- Container logs via Docker/Kubernetes
- Centralized logging (future enhancement)
- Log levels: DEBUG, INFO, WARNING, ERROR

### Metrics
- Prometheus metrics from all services
- Custom business metrics
- Infrastructure metrics (CPU, memory, etc.)

### Tracing
- Request correlation IDs
- Distributed tracing (future enhancement with Jaeger/Zipkin)

## Future Enhancements

- [ ] Service mesh (Istio/Linkerd) for advanced traffic management
- [ ] Distributed tracing with Jaeger
- [ ] Centralized logging with ELK/Loki
- [ ] API rate limiting and throttling
- [ ] Caching layer (Redis/Memcached)
- [ ] GraphQL gateway
- [ ] gRPC for inter-service communication
- [ ] Event sourcing and CQRS patterns
- [ ] Multi-tenancy support
- [ ] Advanced analytics and ML pipelines

