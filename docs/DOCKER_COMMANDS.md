# Docker Commands for Each Service

This guide provides commands to start each microservice individually.

## Prerequisites

Make sure you have a `.env` file with all required environment variables, or set them as needed.

## Individual Service Commands

### 1. Auth Service (Django + PostgreSQL)

**Start:**
```bash
docker compose --profile auth up -d
```

**Stop:**
```bash
docker compose --profile auth down
```

**View Logs:**
```bash
docker compose logs -f auth
```

**Rebuild:**
```bash
docker compose --profile auth up -d --build
```

**Access:**
- Service: http://localhost:8000
- Admin: http://localhost:8000/admin
- API Docs: http://localhost:8000/swagger/

---

### 2. Product Service (Go + MongoDB)

**Start:**
```bash
docker compose --profile product up -d
```

**Stop:**
```bash
docker compose --profile product down
```

**View Logs:**
```bash
docker compose logs -f product
```

**Rebuild:**
```bash
docker compose --profile product up -d --build
```

**Access:**
- Service: http://localhost:8080
- Admin: http://localhost:8080/admin
- Swagger: http://localhost:8080/swagger
- API: http://localhost:8080/products

---

### 3. Order Service (FastAPI + PostgreSQL + Redis + RabbitMQ)

**Start:**
```bash
docker compose --profile order up -d
```

**Stop:**
```bash
docker compose --profile order down
```

**View Logs:**
```bash
docker compose logs -f order
```

**Rebuild:**
```bash
docker compose --profile order up -d --build
```

**Access:**
- Service: http://localhost:8001
- Admin: http://localhost:8001/admin
- API Docs: http://localhost:8001/docs
- RabbitMQ Management: http://localhost:15672

---

### 4. Payment Service (C# + ASP.NET Core + Oracle)

**Start:**
```bash
docker compose --profile payment up -d
```

**Stop:**
```bash
docker compose --profile payment down
```

**View Logs:**
```bash
docker compose logs -f payment
```

**Rebuild:**
```bash
docker compose --profile payment up -d --build
```

**Access:**
- Service: http://localhost:8083

---

### 5. Notification Service (Node.js + RabbitMQ)

**Start:**
```bash
docker compose --profile notification up -d
```

**Stop:**
```bash
docker compose --profile notification down
```

**View Logs:**
```bash
docker compose logs -f notification
```

**Rebuild:**
```bash
docker compose --profile notification up -d --build
```

**Access:**
- Service: http://localhost:8070

---

### 6. Analytics Service (Go + PostgreSQL + RabbitMQ)

**Start:**
```bash
docker compose --profile analytics up -d
```

**Stop:**
```bash
docker compose --profile analytics down
```

**View Logs:**
```bash
docker compose logs -f analytics
```

**Rebuild:**
```bash
docker compose --profile analytics up -d --build
```

**Access:**
- Service: http://localhost:8082

---

### 7. Gateway Service (Nginx)

**Start:**
```bash
docker compose --profile gateway up -d
```

**Stop:**
```bash
docker compose --profile gateway down
```

**View Logs:**
```bash
docker compose logs -f gateway
```

**Rebuild:**
```bash
docker compose --profile gateway up -d --build
```

**Access:**
- Gateway: http://localhost:8080 (default port, check your env)

---

### 8. Infrastructure Services

**RabbitMQ (Standalone):**
```bash
docker compose --profile infra up -d rabbitmq
```

**PostgreSQL (Standalone):**
```bash
docker compose --profile infra up -d postgres-auth postgres-order postgres-analytics
```

**MongoDB (Standalone):**
```bash
docker compose --profile infra up -d mongo
```

**Redis (Standalone):**
```bash
docker compose --profile infra up -d redis
```

**Oracle (Standalone):**
```bash
docker compose --profile infra up -d oracle
```

**All Infrastructure:**
```bash
docker compose --profile infra up -d
```

---

### 9. Monitoring Services

**Prometheus:**
```bash
docker compose --profile monitoring up -d prometheus
```

**Grafana:**
```bash
docker compose --profile monitoring up -d grafana
```

**Both:**
```bash
docker compose --profile monitoring up -d
```

**Access:**
- Prometheus: http://localhost:9090
- Grafana: http://localhost:3001

---

## Quick Start All Services

```bash
# Start all services
docker compose --profile auth --profile product --profile order --profile payment --profile notification --profile analytics --profile gateway up -d

# Or use profiles combination
docker compose --profile all up -d  # If you create an 'all' profile
```

---

## Useful Commands

### View All Running Services
```bash
docker compose ps
```

### View Logs for All Services
```bash
docker compose logs -f
```

### Stop All Services
```bash
docker compose down
```

### Stop and Remove Volumes
```bash
docker compose down -v
```

### Rebuild All Services
```bash
docker compose build
```

### Check Service Health
```bash
# Auth Service
curl http://localhost:8000/internal/health

# Product Service
curl http://localhost:8080/internal/health

# Order Service
curl http://localhost:8001/internal/health
```

### Access Container Shell

**Auth Service:**
```bash
docker compose exec auth bash
```

**Product Service:**
```bash
docker compose exec product sh
```

**Order Service:**
```bash
docker compose exec order bash
```

---

## RabbitMQ Management

**Access RabbitMQ Management UI:**
- URL: http://localhost:15672
- Default credentials: Use values from your `.env` file
  - If not set, try: `guest` / `guest`

**Check if RabbitMQ is running:**
```bash
curl http://localhost:15672/api/overview
```

**View RabbitMQ logs:**
```bash
docker compose logs -f rabbitmq-order
```

---

## Common Issues

### Port Already in Use
If a port is already in use, either:
1. Stop the service using that port
2. Change the port in `docker-compose.yml`
3. Use `docker compose down` to stop all services

### Services Not Starting
1. Check logs: `docker compose logs <service-name>`
2. Check if dependencies are running
3. Verify environment variables in `.env` file

### Database Connection Errors
1. Ensure database service is running first
2. Wait a few seconds for database to initialize
3. Check connection credentials in `.env`

