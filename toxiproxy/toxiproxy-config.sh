#!/bin/bash

# Toxiproxy configuration script
# This script sets up the postgres proxy after toxiproxy starts

echo "Configuring Toxiproxy..."

# Wait for toxiproxy to be ready
for i in {1..30}; do
    if curl -s http://localhost:8474/version > /dev/null; then
        echo "Toxiproxy is ready!"
        break
    else
        echo "Waiting for Toxiproxy... ($i/30)"
        sleep 2
    fi
done

# Find the Docker host IP
DOCKER_HOST_IP=$(ip route | grep docker0 | awk '{print $9}' | head -1)
if [ -z "$DOCKER_HOST_IP" ]; then
    DOCKER_HOST_IP="172.17.0.1"  # Default Docker host IP
fi

echo "Using Docker host IP: $DOCKER_HOST_IP"

# Create postgres proxy to your existing PostgreSQL
echo "Creating postgres proxy to $DOCKER_HOST_IP:5432..."
curl -X POST http://localhost:8474/proxies \
    -H "Content-Type: application/json" \
    -d "{
        \"name\": \"postgres_proxy\",
        \"listen\": \"0.0.0.0:8666\",
        \"upstream\": \"$DOCKER_HOST_IP:5432\"
    }"

if [ $? -eq 0 ]; then
    echo "Postgres proxy created successfully!"
    
    # Verify the proxy
    echo "Verifying proxy configuration..."
    curl -s http://localhost:8474/proxies/postgres_proxy | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(f'Proxy: {data[\"name\"]} -> {data[\"upstream\"]} (listening on {data[\"listen\"]})')
except:
    print('Failed to parse proxy configuration')
"
else
    echo "Failed to create postgres proxy"
    exit 1
fi

echo "Toxiproxy configuration completed!"
