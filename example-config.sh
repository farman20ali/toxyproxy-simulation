#!/bin/bash

# Example: Using custom API configuration
# This shows how to configure the simple proxy for different APIs

echo "=== Example: Custom API Configuration ==="

# Method 1: Export variables in your shell
echo "1. Export variables in your shell:"
echo "export EXTERNAL_API_BASE='https://api.example.com'"
echo "export API_PATH='v1/users/profile'"
echo "export AUTH_TOKEN='your-real-token-here'"
echo "export QUERY_PARAMS='include=details&format=json'"
echo ""

# Method 2: Set variables for single command
echo "2. Set variables for single command:"
echo "EXTERNAL_API_BASE='https://api.example.com' API_PATH='v1/users' ./scripts/simple-proxy.sh start"
echo ""

# Method 3: Create a custom test script
echo "3. Create custom test script:"
cat << 'EOF'
#!/bin/bash
# my-api-test.sh

# Configure for your specific API
export EXTERNAL_API_BASE="https://my-api.com"
export API_PATH="v2/data/records"
export AUTH_TOKEN="$(cat ~/.api-token)"  # Read from file
export QUERY_PARAMS="limit=10&sort=desc"

# Start proxy with your configuration
./scripts/simple-proxy.sh start

# Setup chaos proxy
./scripts/simple-proxy.sh setup

# Test without chaos
echo "Testing without chaos:"
./scripts/simple-proxy.sh test

# Add some latency
./scripts/simple-proxy.sh chaos latency 1500

# Test with chaos
echo "Testing with chaos:"
./scripts/simple-proxy.sh test chaos

# Clean up
./scripts/simple-proxy.sh clear
EOF

echo ""
echo "4. Quick test with different API:"
echo "# Test with JSONPlaceholder API"
echo "export EXTERNAL_API_BASE='https://jsonplaceholder.typicode.com'"
echo "export API_PATH='posts/1'"
echo "export AUTH_TOKEN=''"  # No auth needed
echo "export QUERY_PARAMS=''"
echo "./scripts/simple-proxy.sh config"
echo "curl http://localhost:8090/posts/1"
