#!/bin/bash

# Simple Proxy with Chaos Testing
# Routes requests through Toxiproxy for chaos engineering

# Configuration Variables
EXTERNAL_API_BASE="${EXTERNAL_API_BASE:-https://api.example.com}"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CONTAINER_NAME="chaos_toxiproxy"
PROXY_CONTAINER="simple_proxy"

print_header() {
    echo -e "${BLUE}=== $1 ===${NC}"
}

print_success() {
    echo -e "${GREEN}✓ $1${NC}"
}

print_error() {
    echo -e "${RED}✗ $1${NC}"
}

print_info() {
    echo -e "${YELLOW}ℹ $1${NC}"
}

# Execute command in Toxiproxy container
exec_toxiproxy() {
    docker exec "$CONTAINER_NAME" "$@"
}

# Start the simple proxy
start_proxy() {
    print_header "Starting Simple Proxy"
    
    print_info "Using External API: $EXTERNAL_API_BASE"
    
    cd proxy
    EXTERNAL_API_BASE="$EXTERNAL_API_BASE" docker-compose up -d
    
    echo "Waiting for proxy to be ready..."
    for i in {1..30}; do
        if curl -s http://localhost:8090/health > /dev/null; then
            print_success "Simple proxy is ready on port 8090!"
            break
        else
            echo "Waiting for proxy... ($i/30)"
            sleep 2
        fi
    done
}

# Setup Toxiproxy for the simple proxy
setup_toxiproxy_for_proxy() {
    print_header "Setting up Toxiproxy for Simple Proxy"
    
    # Create proxy for the simple proxy service
    exec_toxiproxy curl -s -X POST "http://localhost:8474/proxies" \
        -H "Content-Type: application/json" \
        -d '{
            "name": "simple_proxy_chaos",
            "listen": "[::]:8091",
            "upstream": "simple_proxy:8090"
        }' > /dev/null
    
    print_success "Toxiproxy setup complete!"
    print_info "Direct proxy: http://localhost:8090"
    print_info "Chaos proxy:  http://localhost:8091"
    
    echo ""
    echo "Now your Quarkus app should call: http://localhost:8091"
    echo "This will route through Toxiproxy -> Simple Proxy -> External API"
}

# Add chaos to the proxy
add_chaos() {
    local chaos_type=$1
    local value=$2
    local jitter=${3:-0}
    
    print_header "Adding $chaos_type chaos to Simple Proxy"
    
    case "$chaos_type" in
        "latency")
            toxic_data="{
                \"name\": \"proxy_latency\",
                \"type\": \"latency\",
                \"attributes\": {
                    \"latency\": $value,
                    \"jitter\": $jitter
                }
            }"
            ;;
        "bandwidth")
            toxic_data="{
                \"name\": \"proxy_bandwidth\",
                \"type\": \"bandwidth\",
                \"attributes\": {
                    \"rate\": $value
                }
            }"
            ;;
        "timeout")
            toxic_data="{
                \"name\": \"proxy_timeout\",
                \"type\": \"timeout\",
                \"attributes\": {
                    \"timeout\": $value
                }
            }"
            ;;
        *)
            print_error "Unknown chaos type: $chaos_type"
            echo "Available types: latency, bandwidth, timeout"
            return 1
            ;;
    esac
    
    response=$(exec_toxiproxy curl -s -X POST "http://localhost:8474/proxies/simple_proxy_chaos/toxics" \
        -H "Content-Type: application/json" \
        -d "$toxic_data")
    
    if echo "$response" | grep -q "proxy_${chaos_type}"; then
        print_success "$chaos_type chaos added successfully"
    else
        print_error "Failed to add $chaos_type chaos"
        echo "Response: $response"
    fi
}

# Clear all chaos
clear_chaos() {
    print_header "Clearing All Chaos from Simple Proxy"
    
    toxics=$(exec_toxiproxy curl -s "http://localhost:8474/proxies/simple_proxy_chaos/toxics" | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    for toxic in data:
        if toxic['name'] != 'noop':
            print(toxic['name'])
except:
    pass
")
    
    if [ -n "$toxics" ]; then
        for toxic in $toxics; do
            exec_toxiproxy curl -s -X DELETE "http://localhost:8474/proxies/simple_proxy_chaos/toxics/$toxic" > /dev/null
            print_success "Removed $toxic"
        done
    else
        print_success "No chaos to clear"
    fi
}

# Test the proxy
test_proxy() {
    local use_chaos=${1:-false}
    
    if [ "$use_chaos" = "true" ]; then
        url="http://localhost:8091"
        print_header "Testing Simple Proxy (WITH CHAOS)"
    else
        url="http://localhost:8090"
        print_header "Testing Simple Proxy (NO CHAOS)"
    fi
    
    echo "Testing: $url/health"
    curl -s "$url/health" | python3 -m json.tool 2>/dev/null || echo "No JSON response"
    
    echo ""
    echo "Test your API call:"
    echo "# The proxy handles ANY path you send to it"
    echo ""
    echo "# Examples:"
    echo "curl '$url/any/path/you/want' \\"
    echo "  -H 'Authorization: Bearer YOUR_TOKEN'"
    echo ""
    echo "curl '$url/api/v1/users?id=123' \\"
    echo "  -H 'Authorization: Bearer YOUR_TOKEN'"
    echo ""
    echo "curl '$url/different/endpoint' \\"
    echo "  -H 'Authorization: Bearer YOUR_TOKEN' \\"
    echo "  -H 'Content-Type: application/json' \\"
    echo "  -d '{\"key\": \"value\"}'"
}

# Show current configuration
show_config() {
    print_header "Current Configuration"
    echo "EXTERNAL_API_BASE: $EXTERNAL_API_BASE"
    echo ""
    echo "The proxy will forward ANY path to: $EXTERNAL_API_BASE/[your-path]"
    echo ""
    echo "To change the base URL:"
    echo "export EXTERNAL_API_BASE=\"https://your-api.com\""
    echo "./scripts/simple-proxy.sh start"
    echo ""
    echo "Usage examples:"
    echo "curl 'http://localhost:8090/any/path' -H 'Authorization: Bearer TOKEN'"
    echo "curl 'http://localhost:8091/api/v1/users' -H 'Authorization: Bearer TOKEN'"
    echo "curl 'http://localhost:8091/different/endpoint' --data '{\"json\": \"data\"}'"
}

# Show status
show_status() {
    print_header "Proxy Status"
    
    echo "Simple Proxy:"
    docker ps --filter "name=simple_proxy" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null || echo "Not running"
    
    echo ""
    echo "Toxiproxy for Simple Proxy:"
    exec_toxiproxy curl -s "http://localhost:8474/proxies/simple_proxy_chaos" 2>/dev/null | python3 -c "
import sys, json
try:
    data = json.load(sys.stdin)
    print(f'Listen: {data[\"listen\"]}')
    print(f'Upstream: {data[\"upstream\"]}')
    print(f'Enabled: {data[\"enabled\"]}')
    print(f'Toxics: {len(data[\"toxics\"])}')
    if data['toxics']:
        for toxic in data['toxics']:
            if toxic['name'] != 'noop':
                print(f'  - {toxic[\"name\"]}: {toxic[\"type\"]} {toxic[\"attributes\"]}')
except:
    print('Toxiproxy not setup for simple proxy')
"
}

# Stop services
stop_proxy() {
    print_header "Stopping Simple Proxy"
    cd proxy
    docker-compose down
    print_success "Simple proxy stopped"
}

# Show usage
usage() {
    echo "Simple Proxy with Chaos Testing"
    echo ""
    echo "Usage: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "Commands:"
    echo "  start                    - Start simple proxy"
    echo "  setup                    - Setup Toxiproxy for the proxy"
    echo "  stop                     - Stop simple proxy"
    echo "  status                   - Show proxy status"
    echo "  config                   - Show current configuration"
    echo "  test [chaos]             - Test proxy (add 'chaos' to test via Toxiproxy)"
    echo "  chaos [type] [value]     - Add chaos (latency, bandwidth, timeout)"
    echo "  clear                    - Clear all chaos"
    echo ""
    echo "Examples:"
    echo "  $0 start                 # Start the proxy"
    echo "  $0 setup                 # Setup Toxiproxy"
    echo "  $0 config                # Show configuration"
    echo "  $0 test                  # Test without chaos"
    echo "  $0 chaos latency 2000    # Add 2s latency"
    echo "  $0 test chaos            # Test with chaos"
    echo "  $0 clear                 # Remove chaos"
    echo ""
    echo "Proxy URLs:"
    echo "  Direct:  http://localhost:8090/your-path"
    echo "  Chaos:   http://localhost:8091/your-path"
}

# Main script logic
main() {
    case "$1" in
        "start")
            start_proxy
            ;;
        "setup")
            setup_toxiproxy_for_proxy
            ;;
        "stop")
            stop_proxy
            ;;
        "status")
            show_status
            ;;
        "config")
            show_config
            ;;
        "test")
            if [ "$2" = "chaos" ]; then
                test_proxy true
            else
                test_proxy false
            fi
            ;;
        "chaos")
            add_chaos "$2" "$3" "$4"
            ;;
        "clear")
            clear_chaos
            ;;
        *)
            usage
            ;;
    esac
}

# Run main function with all arguments
main "$@"
