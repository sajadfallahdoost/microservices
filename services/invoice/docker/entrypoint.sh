#!/bin/bash
set -e

echo "Waiting for PostgreSQL..."
while ! pg_isready -h ${DATABASE_HOST} -p ${DATABASE_PORT} -U ${DATABASE_USER}; do
  sleep 1
done
echo "PostgreSQL is ready!"

echo "Running migrations..."
python manage.py makemigrations --noinput
python manage.py migrate --noinput

echo "Collecting static files..."
python manage.py collectstatic --noinput

# Optional auto superuser (set envs in compose to enable)
if [ -n "$DJANGO_SUPERUSER_USERNAME" ] && [ -n "$DJANGO_SUPERUSER_EMAIL" ] && [ -n "$DJANGO_SUPERUSER_PASSWORD" ]; then
  echo "Ensuring superuser exists..."
  python manage.py createsuperuser --noinput || echo "Superuser already exists or failed to create"
else
  echo "Superuser environment variables not set. Skipping automatic superuser creation."
  echo "To create a superuser manually, run: docker-compose exec invoice python manage.py createsuperuser"
fi

echo "Starting server..."
exec gunicorn invoicesvc.wsgi:application --bind 0.0.0.0:8085 --workers 4 --timeout 120

