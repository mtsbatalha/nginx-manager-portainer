#!/bin/bash

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

print_header() {
    echo -e "${BLUE}=========================================${NC}"
    echo -e "${BLUE}   $1${NC}"
    echo -e "${BLUE}=========================================${NC}"
}

if [ ! -f "docker-compose.yml" ]; then
    echo -e "${YELLOW}Warning: docker-compose.yml not found in current directory.${NC}"
    echo "Please run install.sh first."
    exit 1
fi

print_header "Container Status"
docker compose ps

echo ""
print_header "Service Logs (Last 20 lines)"
docker compose logs --tail=20

echo ""
print_header "Access Information"

if grep -q "nginx-proxy-manager" docker-compose.yml; then
    echo -e "${GREEN}► Nginx Proxy Manager Admin:${NC} http://localhost:81"
    echo -e "${GREEN}► Nginx HTTP:${NC}              http://localhost:80"
    echo -e "${GREEN}► Nginx HTTPS:${NC}             https://localhost:443"
fi

if grep -q "portainer" docker-compose.yml; then
    echo -e "${GREEN}► Portainer:${NC}                http://localhost:9000"
fi
