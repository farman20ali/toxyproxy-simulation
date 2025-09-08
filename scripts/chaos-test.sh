#!/bin/bash

# Direct Chaos Testing Script
# Works by executing commands inside the Toxiproxy container

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CONTAINER_NAME="chaos_toxiproxy"
PROXY_NAME="postgres_proxy"
API_URL="http://localhost:5000"

print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

# Check if container is running
check_container() {
    if ! docker ps --filter "name=$CONTAINER_NAME" --format "{{.Names}}" | grep -q "$CONTAINER_NAME"; then
        print_error "Toxiproxy container is not running. Start with: ./scripts/lab-control.sh start"
        exit 1
    fi
    
    if ! curl -s "$API_URL/health" > /dev/null; then
        print_error "API is not running. Start with: ./scripts/lab-control.sh start"
        exit 1
    fi
}

# Execute command in Toxiproxy container
exec_toxiproxy() {
    docker exec "$CONTAINER_NAME" "$@"
}

# List all toxics
list_toxics() {
    print_header "Current Toxics"
    exec_toxiproxy curl -s "http://localhost:8474/proxies/$PROXY_NAME/toxics" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    if data:
        for toxic in data:
            print(f'Name: {toxic[\"name\"]}, Type: {toxic[\"type\"]}, Attributes: {toxic[\"attributes\"]}')
    else:
        print('No toxics active')
except Exception as e:
    print('Failed to parse toxics:', str(e))
"
}

# Clear all toxics
clear_toxics() {
    print_header "Clearing All Toxics"
    
    # Get list of toxics
    toxics=$(exec_toxiproxy curl -s "http://localhost:8474/proxies/$PROXY_NAME/toxics" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    for toxic in data:
        if toxic['name'] != 'noop':
            print(toxic['name'])
except:
    pass
")
    
    if [ -z "$toxics" ]; then
        print_success "No toxics to remove"
        return
    fi
    
    # Remove each toxic
    for toxic in $toxics; do
        if [ "$toxic" != "" ]; then
            exec_toxiproxy curl -s -X DELETE "http://localhost:8474/proxies/$PROXY_NAME/toxics/$toxic" > /dev/null
            print_success "Removed toxic: $toxic"
        fi
    done
}

# Add latency toxic
add_latency() {
    local latency=${1:-1000}
    local jitter=${2:-0}
    
    print_header "Adding Latency Toxic"
    echo "Latency: ${latency}ms, Jitter: ${jitter}ms"
    
    response=$(exec_toxiproxy curl -s -X POST "http://localhost:8474/proxies/$PROXY_NAME/toxics" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"latency_toxic\",
            \"type\": \"latency\",
            \"attributes\": {
                \"latency\": $latency,
                \"jitter\": $jitter
            }
        }")
    
    if echo "$response" | grep -q "latency_toxic"; then
        print_success "Latency toxic added successfully"
    else
        print_error "Failed to add latency toxic"
        echo "Response: $response"
    fi
}

# Add bandwidth limit toxic
add_bandwidth_limit() {
    local rate=${1:-100}
    
    print_header "Adding Bandwidth Limit Toxic"
    echo "Rate: ${rate} KB/s"
    
    response=$(exec_toxiproxy curl -s -X POST "http://localhost:8474/proxies/$PROXY_NAME/toxics" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"bandwidth_toxic\",
            \"type\": \"bandwidth\",
            \"attributes\": {
                \"rate\": $rate
            }
        }")
    
    if echo "$response" | grep -q "bandwidth_toxic"; then
        print_success "Bandwidth limit toxic added successfully"
    else
        print_error "Failed to add bandwidth toxic"
        echo "Response: $response"
    fi
}

# Add timeout toxic
add_timeout() {
    local timeout=${1:-5000}
    
    print_header "Adding Timeout Toxic"
    echo "Timeout: ${timeout}ms"
    
    response=$(exec_toxiproxy curl -s -X POST "http://localhost:8474/proxies/$PROXY_NAME/toxics" \
        -H "Content-Type: application/json" \
        -d "{
            \"name\": \"timeout_toxic\",
            \"type\": \"timeout\",
            \"attributes\": {
                \"timeout\": $timeout
            }
        }")
    
    if echo "$response" | grep -q "timeout_toxic"; then
        print_success "Timeout toxic added successfully"
    else
        print_error "Failed to add timeout toxic"
        echo "Response: $response"
    fi
}

# Test API endpoint
test_api() {
    local endpoint=${1:-"ping-db"}
    
    print_header "Testing API Endpoint: /$endpoint"
    
    start_time=$(date +%s%N)
    response=$(curl -s -w "\n%{http_code}" "$API_URL/$endpoint")
    end_time=$(date +%s%N)
    
    http_code=$(echo "$response" | tail -n1)
    body=$(echo "$response" | head -n -1)
    
    duration=$((($end_time - $start_time) / 1000000))
    
    echo "HTTP Status: $http_code"
    echo "Response Time: ${duration}ms"
    echo "Response Body:"
    echo "$body" | python3 -m json.tool 2>/dev/null || echo "$body"
}

# Stress test
stress_test() {
    local operations=${1:-5}
    
    print_header "Running Stress Test"
    echo "Operations: $operations"
    
    test_api "stress-test?operations=$operations"
}

# Show proxy status
show_proxy_status() {
    print_header "Proxy Status"
    exec_toxiproxy curl -s "http://localhost:8474/proxies/$PROXY_NAME" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(f'Name: {data[\"name\"]}')
    print(f'Listen: {data[\"listen\"]}')
    print(f'Upstream: {data[\"upstream\"]}')
    print(f'Enabled: {data[\"enabled\"]}')
    print(f'Toxics: {len(data[\"toxics\"])}')
except Exception as e:
    print('Failed to parse proxy status:', str(e))
"
}

# Show usage
usage() {
    echo "Direct Chaos Testing Script"
    echo "Executes commands inside the Toxiproxy container"
    echo ""
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  status                  - Show proxy status"
    echo "  list                    - List all active toxics"
    echo "  clear                   - Clear all toxics"
    echo "  latency [ms] [jitter]   - Add latency toxic (default: 1000ms, 0ms jitter)"
    echo "  bandwidth [kb/s]        - Add bandwidth limit toxic (default: 100 KB/s)"
    echo "  timeout [ms]            - Add timeout toxic (default: 5000ms)"
    echo "  test [endpoint]         - Test API endpoint (default: ping-db)"
    echo "  stress [operations]     - Run stress test (default: 5 operations)"
    echo ""
    echo "Examples:"
    echo "  $0 latency 2000 500     # Add 2s latency with 500ms jitter"
    echo "  $0 bandwidth 50         # Limit bandwidth to 50 KB/s"
    echo "  $0 test ping-db         # Test database connectivity"
    echo "  $0 stress 10            # Run stress test with 10 operations"
    echo ""
    echo "Note: Start services first with: ./scripts/lab-control.sh start"
}

# Main script logic
main() {
    check_container
    
    case "$1" in
        "status")
            show_proxy_status
            ;;
        "list")
            list_toxics
            ;;
        "clear")
            clear_toxics
            ;;
        "latency")
            add_latency "$2" "$3"
            ;;
        "bandwidth")
            add_bandwidth_limit "$2"
            ;;
        "timeout")
            add_timeout "$2"
            ;;
        "test")
            test_api "$2"
            ;;
        "stress")
            stress_test "$2"
            ;;
        *)
            usage
            ;;
    esac
}

# Run main function with all arguments
main "$@"
