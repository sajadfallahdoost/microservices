# Authentication Service

## Overview

Django-based authentication service providing user registration, login, JWT token management, and role-based access control for the microservices platform.

## Technology Stack

- **Framework**: Django 4.2 + Django REST Framework
- **Database**: PostgreSQL 15
- **Authentication**: JWT (JSON Web Tokens)
- **Port**: 8000

## Features

- User registration with email verification
- JWT-based authentication
- Role-based access control (admin, vendor, customer)
- Password reset functionality
- User profile management
- Token refresh mechanism

## Quick Start

### Using Docker (Recommended)

```bash
# Start the service
docker-compose --profile auth up -d

# Check service health
curl http://localhost:8000/api/users/health/

# View logs
docker-compose logs -f auth

# Stop the service
docker-compose --profile auth down
```

### Local Development

```bash
cd services/auth

# Install dependencies
pip install -r requirements.txt

# Set environment variables
export DATABASE_HOST=localhost
export DATABASE_PORT=5432
export DATABASE_NAME=authdb
export DATABASE_USER=authuser
export DATABASE_PASSWORD=authpass
export JWT_SECRET=your-secret-key

# Run migrations
python manage.py makemigrations
python manage.py migrate

# Create superuser
python manage.py createsuperuser

# Run development server
python manage.py runserver 8000
```

## Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_HOST` | PostgreSQL host | `postgres-auth-auth` |
| `DATABASE_PORT` | PostgreSQL port | `5432` |
| `DATABASE_NAME` | Database name | `authdb` |
| `DATABASE_USER` | Database user | `authuser` |
| `DATABASE_PASSWORD` | Database password | `authpass` |
| `JWT_SECRET` | Secret key for JWT tokens | Required |
| `DJANGO_SUPERUSER_USERNAME` | Auto-create superuser username | Optional |
| `DJANGO_SUPERUSER_EMAIL` | Auto-create superuser email | Optional |
| `DJANGO_SUPERUSER_PASSWORD` | Auto-create superuser password | Optional |

## API Endpoints

### User Registration
```bash
POST /api/users/register/
Content-Type: application/json

{
  "username": "john_doe",
  "email": "john@example.com",
  "password": "SecurePass123!",
  "password_confirm": "SecurePass123!",
  "role": "customer"
}
```

**Response (201 Created):**
```json
{
  "user": {
    "id": 1,
    "username": "john_doe",
    "email": "john@example.com",
    "role": "customer",
    "email_verified": false
  },
  "tokens": {
    "access": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
    "refresh": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
  }
}
```

### User Login
```bash
POST /api/users/login/
Content-Type: application/json

{
  "username": "john_doe",
  "password": "SecurePass123!"
}
```

**Response (200 OK):**
```json
{
  "access": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "refresh": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9..."
}
```

### Get User Profile
```bash
GET /api/users/profile/
Authorization: Bearer <access_token>
```

### Health Check
```bash
GET /api/users/health/
```

## Database Schema

### User Model
- `id` (Primary Key)
- `username` (Unique, Required)
- `email` (Unique, Required)
- `password` (Hashed)
- `role` (customer, vendor, admin)
- `email_verified` (Boolean)
- `is_active` (Boolean)
- `created_at` (Timestamp)
- `updated_at` (Timestamp)

## Roles

- **customer**: Standard user, can browse and purchase
- **vendor**: Can manage products
- **admin**: Full system access

## Admin Interface

Access Django admin at: `http://localhost:8000/admin`

To create a superuser:
```bash
docker-compose exec auth python manage.py createsuperuser
```

Or set environment variables for automatic creation:
```bash
DJANGO_SUPERUSER_USERNAME=admin
DJANGO_SUPERUSER_EMAIL=admin@example.com
DJANGO_SUPERUSER_PASSWORD=admin123
```

## API Documentation

- **Swagger UI**: http://localhost:8000/swagger/
- **ReDoc**: http://localhost:8000/redoc/

## Testing

```bash
# Run tests
python manage.py test

# With coverage
coverage run --source='.' manage.py test
coverage report
```

## Troubleshooting

### Database connection errors
```bash
# Check if PostgreSQL is running
docker-compose ps postgres-auth-auth

# Check logs
docker-compose logs postgres-auth-auth
```

### Migration issues
```bash
# Reset migrations (development only!)
docker-compose exec auth python manage.py migrate users zero
docker-compose exec auth python manage.py makemigrations
docker-compose exec auth python manage.py migrate
```

### Token errors
- Ensure JWT_SECRET is set correctly
- Check token expiration settings in settings.py
- Verify token format in Authorization header: `Bearer <token>`

## Development Commands

```bash
# Create migrations
docker-compose exec auth python manage.py makemigrations

# Apply migrations
docker-compose exec auth python manage.py migrate

# Create superuser
docker-compose exec auth python manage.py createsuperuser

# Django shell
docker-compose exec auth python manage.py shell

# Collect static files
docker-compose exec auth python manage.py collectstatic
```

## Security Notes

- Change JWT_SECRET in production
- Use strong passwords
- Enable HTTPS in production
- Set appropriate CORS settings
- Regular security updates

## Integration with Other Services

This service is called by:
- **Invoice Service**: To get user information for invoices
- **Order Service**: To verify user identity (future enhancement)
- **All Services**: For authentication (future enhancement)

## Ports

- **Service**: 8000
- **Database**: 5432 (internal only)

## Service Dependencies

- PostgreSQL database
- None (standalone service)

## Health Check

The service provides a health check endpoint:
```bash
curl http://localhost:8000/api/users/health/
```

Returns:
```json
{
  "status": "healthy",
  "database": "connected"
}
```

