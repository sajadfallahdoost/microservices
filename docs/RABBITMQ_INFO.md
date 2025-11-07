# RabbitMQ Credentials and Commands

## Default Credentials

If you haven't set `RABBITMQ_USER` and `RABBITMQ_PASSWORD` in your `.env` file, RabbitMQ uses:

**Username:** `guest`  
**Password:** `guest`

However, **guest/guest only works for localhost connections**. For remote connections (from other containers), you need to set environment variables.

---

## Set Your Own Credentials

Create a `.env` file in the project root with:

```env
RABBITMQ_USER=admin
RABBITMQ_PASSWORD=your_secure_password_here
```

Or set them when starting:

```bash
RABBITMQ_USER=admin RABBITMQ_PASSWORD=password123 docker compose --profile order up -d
```

---

## Check Current Credentials

**Option 1: Check container environment variables**
```bash
docker compose exec rabbitmq-order env | grep RABBITMQ
```

**Option 2: Check docker-compose logs**
```bash
docker compose logs rabbitmq-order | grep -i "default user"
```

**Option 3: Try logging in**
- Open http://localhost:15672
- Try `guest` / `guest` first
- If that doesn't work, check your `.env` file

---

## RabbitMQ Docker Commands

### Start RabbitMQ (with Order Service)
```bash
docker compose --profile order up -d rabbitmq-order
```

### Start RabbitMQ Only (Standalone)
```bash
docker compose --profile infra up -d rabbitmq
```

### Stop RabbitMQ
```bash
docker compose stop rabbitmq-order
```

### Restart RabbitMQ
```bash
docker compose restart rabbitmq-order
```

### View RabbitMQ Logs
```bash
docker compose logs -f rabbitmq-order
```

### Access RabbitMQ Container Shell
```bash
docker compose exec rabbitmq-order bash
```

### Check RabbitMQ Status
```bash
docker compose ps rabbitmq-order
```

### Remove RabbitMQ (Stops and removes container)
```bash
docker compose rm -f rabbitmq-order
```

### Remove RabbitMQ with Data (WARNING: Deletes all data)
```bash
docker compose down -v
```

---

## RabbitMQ Management UI

**URL:** http://localhost:15672

**Test if it's running:**
```bash
curl http://localhost:15672/api/overview
```

**Test with credentials:**
```bash
curl -u guest:guest http://localhost:15672/api/overview
```

---

## Reset RabbitMQ Password

**Option 1: Set via environment variable and restart**
```bash
# Stop RabbitMQ
docker compose stop rabbitmq-order

# Start with new credentials
RABBITMQ_USER=newuser RABBITMQ_PASSWORD=newpass docker compose --profile order up -d rabbitmq-order
```

**Option 2: Use RabbitMQ CLI inside container**
```bash
docker compose exec rabbitmq-order rabbitmqctl change_password guest newpassword
```

**Option 3: Create new user**
```bash
docker compose exec rabbitmq-order rabbitmqctl add_user admin newpassword
docker compose exec rabbitmq-order rabbitmqctl set_user_tags admin administrator
docker compose exec rabbitmq-order rabbitmqctl set_permissions -p / admin ".*" ".*" ".*"
```

---

## Common Issues

### Can't login with guest/guest
- Guest user only works for localhost
- You need to create a custom user or set environment variables

### Port already in use
```bash
# Check what's using port 15672
netstat -ano | findstr :15672  # Windows
lsof -i :15672                 # Linux/Mac

# Or change port in docker-compose.yml
```

### RabbitMQ not starting
```bash
# Check logs
docker compose logs rabbitmq-order

# Check if port is available
docker compose ps rabbitmq-order
```

---

## Full RabbitMQ Setup Example

```bash
# 1. Create .env file
echo "RABBITMQ_USER=admin" >> .env
echo "RABBITMQ_PASSWORD=SecurePassword123" >> .env

# 2. Start RabbitMQ
docker compose --profile order up -d rabbitmq-order

# 3. Wait for startup (about 10-20 seconds)
sleep 15

# 4. Verify it's running
curl http://localhost:15672/api/overview

# 5. Access Management UI
# Open: http://localhost:15672
# Login: admin / SecurePassword123
```

---

## RabbitMQ Connection URLs

For applications connecting to RabbitMQ:

**From within Docker containers:**
```
amqp://RABBITMQ_USER:RABBITMQ_PASSWORD@rabbitmq-order:5672/
```

**From host machine:**
```
amqp://RABBITMQ_USER:RABBITMQ_PASSWORD@localhost:5672/
```

Example (if using guest/guest):
```
amqp://guest:guest@rabbitmq-order:5672/
```

