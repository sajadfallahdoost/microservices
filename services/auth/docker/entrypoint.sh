# services/auth/docker/entrypoint.sh
#!/usr/bin/env sh
set -e

echo "Auth service entrypoint starting…"

# Wait for Postgres (from compose envs)
if [ -n "$DATABASE_HOST" ] && [ -n "$DATABASE_PORT" ]; then
  echo "Waiting for Postgres at ${DATABASE_HOST}:${DATABASE_PORT}…"
  while ! nc -z "$DATABASE_HOST" "$DATABASE_PORT"; do
    sleep 0.5
  done
  echo "Postgres is up."
fi

# Static (safe to ignore failure in dev)
python manage.py collectstatic --noinput || true

# You can keep makemigrations for dev (no-op if none)
echo "makemigrations (best effort)…"
python manage.py makemigrations --noinput || true

echo "Applying migrations…"
python manage.py migrate --noinput

# Optional auto superuser (set envs in compose to enable)
if [ -n "$DJANGO_SUPERUSER_USERNAME" ] && [ -n "$DJANGO_SUPERUSER_EMAIL" ] && [ -n "$DJANGO_SUPERUSER_PASSWORD" ]; then
  echo "Ensuring superuser exists…"
  python manage.py createsuperuser --noinput || echo "Superuser already exists or failed to create"
else
  echo "Superuser environment variables not set. Skipping automatic superuser creation."
  echo "To create a superuser manually, run: docker-compose exec auth python manage.py createsuperuser"
fi

echo "Starting Django runserver…"
exec python manage.py runserver 0.0.0.0:8000
