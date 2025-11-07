#!/bin/bash
set -e

echo "Order service entrypoint starting..."

# Wait for PostgreSQL
if [ -n "$DATABASE_HOST" ] && [ -n "$DATABASE_PORT" ]; then
  echo "Waiting for PostgreSQL at ${DATABASE_HOST}:${DATABASE_PORT}..."
  while ! nc -z "$DATABASE_HOST" "$DATABASE_PORT"; do
    sleep 0.5
  done
  echo "PostgreSQL is up."
fi

# Wait for Redis
if [ -n "$REDIS_HOST" ] && [ -n "$REDIS_PORT" ]; then
  echo "Waiting for Redis at ${REDIS_HOST}:${REDIS_PORT}..."
  while ! nc -z "$REDIS_HOST" "$REDIS_PORT"; do
    sleep 0.5
  done
  echo "Redis is up."
fi

# Wait for RabbitMQ
if [ -n "$AMQP_URL" ]; then
  echo "Waiting for RabbitMQ..."
  # Extract host and port from AMQP URL (format: amqp://user:pass@host:port/)
  RABBITMQ_HOST=$(echo $AMQP_URL | sed -n 's/.*@\([^:]*\):.*/\1/p')
  RABBITMQ_PORT=$(echo $AMQP_URL | sed -n 's/.*:\([0-9]*\)\/.*/\1/p')
  
  if [ -n "$RABBITMQ_HOST" ] && [ -n "$RABBITMQ_PORT" ]; then
    while ! nc -z "$RABBITMQ_HOST" "$RABBITMQ_PORT"; do
      sleep 0.5
    done
    echo "RabbitMQ is up."
  fi
fi

echo "Starting Order service..."
exec python -m app.main

