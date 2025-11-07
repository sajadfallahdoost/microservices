#!/bin/bash

# Monitor all services in real-time to see communication
# This script opens multiple terminal windows/tabs to monitor logs

echo "Starting service monitors..."
echo ""
echo "Opening log monitors for all services..."
echo "Press Ctrl+C to stop monitoring"
echo ""

# Function to open new terminal and monitor service
monitor_service() {
    local service=$1
    local color=$2
    echo -e "${color}Monitoring: $service${NC}"
    docker compose logs -f $service 2>&1 | while read line; do
        echo -e "${color}[$service]${NC} $line"
    done
}

# Monitor all services in parallel
(
    docker compose logs -f auth 2>&1 | sed 's/^/[AUTH] /' &
    docker compose logs -f product 2>&1 | sed 's/^/[PRODUCT] /' &
    docker compose logs -f order 2>&1 | sed 's/^/[ORDER] /' &
    docker compose logs -f rabbitmq-order 2>&1 | sed 's/^/[RABBITMQ] /' &
    wait
) &

echo "All monitors started!"
echo "Viewing combined logs from all services..."
echo ""
echo "Stopping monitors... Press Ctrl+C"
echo ""

# Cleanup on exit
trap "kill 0" EXIT
wait

