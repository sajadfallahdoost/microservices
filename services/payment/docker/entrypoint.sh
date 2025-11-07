#!/bin/bash
set -e

echo "Payment service entrypoint starting..."

# Extract Oracle host and port from connection string if available
if [ -n "$ORACLE_CONN" ]; then
  echo "Waiting for Oracle Database..."
  
  # Extract host and port from Oracle connection string
  # Format: User Id=user;Password=pass;Data Source=host:port/service;
  ORACLE_HOST=$(echo $ORACLE_CONN | sed -n 's/.*Data Source=\([^:]*\):.*/\1/p')
  ORACLE_PORT=$(echo $ORACLE_CONN | sed -n 's/.*:\([0-9]*\)\/.*/\1/p')
  
  if [ -n "$ORACLE_HOST" ] && [ -n "$ORACLE_PORT" ]; then
    echo "Checking Oracle at ${ORACLE_HOST}:${ORACLE_PORT}..."
    timeout=60
    counter=0
    while ! nc -z "$ORACLE_HOST" "$ORACLE_PORT" 2>/dev/null; do
      counter=$((counter+1))
      if [ $counter -gt $timeout ]; then
        echo "Timeout waiting for Oracle Database"
        exit 1
      fi
      echo "Waiting for Oracle... ($counter/$timeout)"
      sleep 1
    done
    echo "Oracle Database is up."
    
    # Give Oracle a bit more time to fully initialize
    echo "Giving Oracle extra time to initialize..."
    sleep 5
  fi
fi

echo "Starting Payment service..."
exec dotnet Payment.Api.dll

