#!/bin/bash

# Setup Checker for New Developers
# This script checks if everything is ready to run the chaos lab

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

print_info() {
    echo -e "${BLUE}ℹ $1${NC}"
}

# Check Docker
check_docker() {
    print_header "Checking Docker"
    
    if command -v docker &> /dev/null; then
        print_success "Docker is installed"
        docker_version=$(docker --version)
        echo "  Version: $docker_version"
        
        # Check if Docker is running
        if docker ps &> /dev/null; then
            print_success "Docker is running"
        else
            print_error "Docker is not running"
            print_info "Start Docker service: sudo systemctl start docker"
            return 1
        fi
    else
        print_error "Docker is not installed"
        print_info "Install from: https://docs.docker.com/get-docker/"
        return 1
    fi
}

# Check PostgreSQL
check_postgresql() {
    print_header "Checking PostgreSQL"
    
    if nc -zv localhost 5432 &> /dev/null; then
        print_success "PostgreSQL is accessible on localhost:5432"
        
        # Test credentials
        if PGPASSWORD="admin123/?" psql -h localhost -U postgres -d postgres -c "SELECT 1;" &> /dev/null; then
            print_success "PostgreSQL credentials are correct (postgres/admin123/?)"
        else
            print_warning "Cannot connect with default credentials"
            print_info "Expected: User=postgres, Password=admin123/?, Database=postgres"
            print_info "Set password: sudo -u postgres psql -c \"ALTER USER postgres PASSWORD 'admin123/?';\""
        fi
    else
        print_error "PostgreSQL is not accessible on localhost:5432"
        print_info "Install PostgreSQL:"
        print_info "  sudo apt update"
        print_info "  sudo apt install postgresql postgresql-contrib"
        print_info "  sudo systemctl start postgresql"
        return 1
    fi
}

# Check required tools
check_tools() {
    print_header "Checking Required Tools"
    
    tools=("curl" "python3" "nc")
    all_good=true
    
    for tool in "${tools[@]}"; do
        if command -v "$tool" &> /dev/null; then
            print_success "$tool is available"
        else
            print_error "$tool is not installed"
            all_good=false
        fi
    done
    
    if [ "$all_good" = false ]; then
        print_info "Install missing tools:"
        print_info "  sudo apt update"
        print_info "  sudo apt install curl python3 netcat-openbsd"
        return 1
    fi
}

# Check project structure
check_project_structure() {
    print_header "Checking Project Structure"
    
    required_files=(
        "scripts/lab-control.sh"
        "scripts/chaos-test.sh"
        "api/app.py"
        "api/Dockerfile"
        "toxiproxy/Dockerfile"
        "toxiproxy/docker-compose.yml"
    )
    
    all_good=true
    
    for file in "${required_files[@]}"; do
        if [ -f "$file" ]; then
            print_success "$file exists"
        else
            print_error "$file is missing"
            all_good=false
        fi
    done
    
    # Check if scripts are executable
    if [ -x "scripts/lab-control.sh" ] && [ -x "scripts/chaos-test.sh" ]; then
        print_success "Scripts are executable"
    else
        print_warning "Scripts may not be executable"
        print_info "Fix with: chmod +x scripts/*.sh"
    fi
    
    if [ "$all_good" = false ]; then
        print_error "Project structure is incomplete"
        return 1
    fi
}

# Check if services are running
check_running_services() {
    print_header "Checking Running Services"
    
    # Check for existing containers
    if docker ps --filter "name=chaos_" --format "{{.Names}}" | grep -q "chaos_"; then
        print_info "Found running chaos lab containers:"
        docker ps --filter "name=chaos_" --format "  {{.Names}} - {{.Status}}"
    else
        print_info "No chaos lab containers running (this is normal for first time)"
    fi
    
    # Check for network
    if docker network ls | grep -q "chaos_network"; then
        print_info "Found chaos_network (containers were started before)"
    else
        print_info "No chaos_network found (this is normal for first time)"
    fi
}

# Provide next steps
provide_next_steps() {
    print_header "Next Steps"
    
    echo "Now you can start the chaos lab:"
    echo ""
    echo -e "${GREEN}./scripts/lab-control.sh start${NC}"
    echo ""
    echo "Then test it:"
    echo ""
    echo -e "${GREEN}./scripts/lab-control.sh test${NC}"
    echo ""
    echo "Try your first chaos test:"
    echo ""
    echo -e "${GREEN}./scripts/chaos-test.sh test ping-db${NC}"
    echo -e "${GREEN}./scripts/chaos-test.sh latency 1000${NC}"
    echo -e "${GREEN}./scripts/chaos-test.sh test ping-db${NC}"
    echo -e "${GREEN}./scripts/chaos-test.sh clear${NC}"
    echo ""
    echo "Read GETTING-STARTED.md for detailed instructions!"
}

# Main execution
main() {
    print_header "🔍 Chaos Lab Setup Checker"
    echo "This script checks if your system is ready to run the chaos engineering lab."
    echo ""
    
    all_checks_passed=true
    
    # Run all checks
    check_docker || all_checks_passed=false
    echo ""
    
    check_postgresql || all_checks_passed=false
    echo ""
    
    check_tools || all_checks_passed=false
    echo ""
    
    check_project_structure || all_checks_passed=false
    echo ""
    
    check_running_services
    echo ""
    
    # Summary
    if [ "$all_checks_passed" = true ]; then
        print_header "🎉 Setup Check Complete"
        print_success "All checks passed! You're ready to start the chaos lab."
        echo ""
        provide_next_steps
    else
        print_header "❌ Setup Issues Found"
        print_error "Please fix the issues above before starting the lab."
        echo ""
        print_info "After fixing issues, run this script again to verify."
    fi
}

# Run the main function
main "$@"
