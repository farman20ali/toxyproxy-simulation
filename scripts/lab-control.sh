#!/bin/bash

# Simplified Chaos Engineering Lab Script
# Uses existing PostgreSQL instead of containerized one

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PROJECT_ROOT="/home/bahl/_wf/toxyproxy-simulation"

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

# Create network if it doesn't exist
create_network() {
    print_header "Creating Docker Network"
    
    if docker network ls | grep -q "chaos_network"; then
        print_success "Network 'chaos_network' already exists"
    else
        docker network create chaos_network
        print_success "Network 'chaos_network' created"
    fi
}

# Check existing PostgreSQL
check_postgres() {
    print_header "Checking Existing PostgreSQL"
    
    if nc -z localhost 5432; then
        print_success "PostgreSQL is accessible on localhost:5432"
        
        # Test connection with credentials
        if PGPASSWORD="admin123/?" psql -h localhost -U postgres -d postgres -c "SELECT 1;" > /dev/null 2>&1; then
            print_success "PostgreSQL credentials verified"
        else
            print_warning "Could not verify PostgreSQL credentials (but service is running)"
        fi
    else
        print_error "PostgreSQL is not accessible on localhost:5432"
        return 1
    fi
}

# Start Toxiproxy
start_toxiproxy() {
    print_header "Starting Toxiproxy"
    
    cd "$PROJECT_ROOT/toxiproxy"
    docker-compose up -d
    
    # Wait for Toxiproxy to be ready
    echo "Waiting for Toxiproxy to be ready..."
    for i in {1..30}; do
        if curl -s http://localhost:8474/version > /dev/null; then
            print_success "Toxiproxy is ready!"
            break
        else
            echo "Waiting for Toxiproxy... ($i/30)"
            sleep 2
        fi
    done
    
    # Configure proxy
    echo "Configuring Toxiproxy proxy..."
    docker exec chaos_toxiproxy /usr/local/bin/toxiproxy-config.sh
    print_success "Toxiproxy configured!"
}

# Start API
start_api() {
    print_header "Starting API Service"
    
    cd "$PROJECT_ROOT/api"
    docker-compose up -d
    
    # Wait for API to be ready
    echo "Waiting for API to be ready..."
    for i in {1..30}; do
        if curl -s http://localhost:5000/health > /dev/null; then
            print_success "API is ready!"
            break
        else
            echo "Waiting for API... ($i/30)"
            sleep 2
        fi
    done
}

# Stop services (not PostgreSQL)
stop_services() {
    print_header "Stopping Services"
    
    cd "$PROJECT_ROOT/api" && docker-compose down
    cd "$PROJECT_ROOT/toxiproxy" && docker-compose down  
    
    print_success "Services stopped (PostgreSQL left running)"
}

# Clean everything (not PostgreSQL)
clean_services() {
    print_header "Cleaning Resources"
    
    cd "$PROJECT_ROOT/api" && docker-compose down -v
    cd "$PROJECT_ROOT/toxiproxy" && docker-compose down -v
    
    # Remove network
    docker network rm chaos_network 2>/dev/null || true
    
    print_success "Resources cleaned (PostgreSQL left running)"
}

# Show status
show_status() {
    print_header "Service Status"
    
    echo "PostgreSQL (External):"
    if nc -z localhost 5432; then
        echo "✓ Running on localhost:5432"
    else
        echo "✗ Not accessible on localhost:5432"
    fi
    
    echo ""
    echo "Toxiproxy:"
    docker ps --filter "name=chaos_toxiproxy" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null || echo "Not running"
    
    echo ""
    echo "API:"
    docker ps --filter "name=chaos_api" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}" 2>/dev/null || echo "Not running"
    
    echo ""
    echo "Network:"
    docker network ls | grep chaos_network || echo "Network not found"
}

# Run tests
run_tests() {
    print_header "Running Basic Tests"
    
    echo "1. Testing PostgreSQL..."
    if nc -z localhost 5432; then
        print_success "PostgreSQL is accessible"
    else
        print_error "PostgreSQL is not accessible"
    fi
    
    echo ""
    echo "2. Testing Toxiproxy..."
    if curl -s http://localhost:8474/version > /dev/null; then
        print_success "Toxiproxy is healthy"
        echo "Version: $(curl -s http://localhost:8474/version)"
        
        echo ""
        echo "Proxy status:"
        curl -s http://localhost:8474/proxies/postgres_proxy | python3 -m json.tool
    else
        print_error "Toxiproxy is not responding"
    fi
    
    echo ""
    echo "3. Testing API..."
    if curl -s http://localhost:5000/health > /dev/null; then
        print_success "API is healthy"
        curl -s http://localhost:5000/health | python3 -m json.tool
    else
        print_error "API is not responding"
    fi
    
    echo ""
    echo "4. Testing Database Connectivity..."
    response=$(curl -s http://localhost:5000/ping-db)
    if echo "$response" | grep -q "success"; then
        print_success "Database connectivity works"
        echo "$response" | python3 -m json.tool
    else
        print_warning "Database connectivity has issues"
        echo "$response" | python3 -m json.tool
    fi
}

# Show help
show_help() {
    echo "Simplified Chaos Engineering Lab"
    echo "Uses your existing PostgreSQL on localhost:5432"
    echo ""
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  start       - Start Toxiproxy and API (uses existing PostgreSQL)"
    echo "  stop        - Stop Toxiproxy and API"
    echo "  restart     - Restart services"
    echo "  clean       - Stop and remove containers"
    echo "  status      - Show status of all services"
    echo "  test        - Run connectivity tests"
    echo "  help        - Show this help message"
    echo ""
    echo "Prerequisites:"
    echo "  • PostgreSQL running on localhost:5432"
    echo "  • User: postgres, Password: admin123/?, Database: postgres"
    echo ""
}

# Main command handler
case "$1" in
    "start")
        check_postgres || exit 1
        create_network
        start_toxiproxy
        start_api
        echo ""
        print_success "🚀 Chaos Engineering Lab is ready!"
        echo ""
        echo "Services available:"
        echo "  • PostgreSQL: localhost:5432 (your existing database)"
        echo "  • Toxiproxy API: http://localhost:8474"
        echo "  • Proxied PostgreSQL: localhost:8666"
        echo "  • API: http://localhost:5000"
        echo ""
        echo "Run '$0 test' to verify everything is working"
        ;;
    "stop")
        stop_services
        ;;
    "restart")
        stop_services
        sleep 2
        check_postgres || exit 1
        create_network
        start_toxiproxy
        start_api
        ;;
    "clean")
        clean_services
        ;;
    "status")
        show_status
        ;;
    "test")
        run_tests
        ;;
    "help"|*)
        show_help
        ;;
esac
