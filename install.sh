#!/bin/bash

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Helper function for headers
print_header() {
    echo -e "${BLUE}=========================================${NC}"
    echo -e "${BLUE}   $1${NC}"
    echo -e "${BLUE}=========================================${NC}"
}

print_success() {
    echo -e "${GREEN}✔ $1${NC}"
}

print_error() {
    echo -e "${RED}✖ $1${NC}"
}

# Check for Docker and Docker Compose
check_dependencies() {
    print_header "Checking Dependencies"
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed."
        read -p "Do you want to install Docker automatically? (y/n): " install_docker
        if [[ "$install_docker" =~ ^[Yy]$ ]]; then
            curl -fsSL https://get.docker.com -o get-docker.sh
            sh get-docker.sh
            print_success "Docker installed successfully."
        else
            echo "Please install Docker manually and try again."
            exit 1
        fi
    else
        print_success "Docker is already installed."
    fi

    if ! docker compose version &> /dev/null; then
         print_error "Docker Compose Plugin is not installed."
         echo "Attempting to install docker-compose-plugin..."
         sudo apt-get update && sudo apt-get install -y docker-compose-plugin
         if ! docker compose version &> /dev/null; then
            echo "Failed to install Docker Compose. Please install it manually."
            exit 1
         fi
         print_success "Docker Compose installed."
    else
        print_success "Docker Compose is available."
    fi
}

# Function to generate docker-compose.yml
generate_compose() {
    local install_npm=$1
    local install_portainer=$2

    print_header "Generating Configuration"

    cat > docker-compose.yml <<EOF
version: '3.8'

services:
EOF

    if [ "$install_npm" = true ]; then
        cat >> docker-compose.yml <<EOF
  app:
    image: 'jc21/nginx-proxy-manager:latest'
    restart: unless-stopped
    ports:
      - '80:80'
      - '81:81'
      - '443:443'
    volumes:
      - ./data:/data
      - ./letsencrypt:/etc/letsencrypt
    healthcheck:
      test: ["CMD", "/bin/check-health"]
      interval: 10s
      timeout: 3s
EOF
        echo "  - Added Nginx Proxy Manager"
    fi

    if [ "$install_portainer" = true ]; then
        cat >> docker-compose.yml <<EOF
  portainer:
    image: portainer/portainer-ce:latest
    security_opt:
      - no-new-privileges:true
    volumes:
      - /etc/localtime:/etc/localtime:ro
      - /var/run/docker.sock:/var/run/docker.sock:ro
      - ./portainer_data:/data
    ports:
      - 9000:9000
    restart: unless-stopped
EOF
        echo "  - Added Portainer"
    fi

    print_success "docker-compose.yml created."
}

# Main Menu
show_menu() {
    clear
    print_header "Nginx Proxy Manager & Portainer Installer"
    echo "1. Install Both (Recommended)"
    echo "2. Install Nginx Proxy Manager Only"
    echo "3. Install Portainer Only"
    echo "4. Exit"
    echo ""
    read -p "Select an option [1-4]: " choice

    case $choice in
        1)
            check_dependencies
            generate_compose true true
            ;;
        2)
            check_dependencies
            generate_compose true false
            ;;
        3)
            check_dependencies
            generate_compose false true
            ;;
        4)
            exit 0
            ;;
        *)
            print_error "Invalid option"
            sleep 1
            show_menu
            ;;
    esac

    print_header "Deploying Containers"
    docker compose up -d
    
    echo ""
    print_header "Installation Complete"
    if [ "$choice" == "1" ] || [ "$choice" == "2" ]; then
        echo -e "${GREEN}Nginx Proxy Manager Admin: http://localhost:81${NC}"
        echo "Default Email:    admin@example.com"
        echo "Default Password: changeme"
    fi
    if [ "$choice" == "1" ] || [ "$choice" == "3" ]; then
        echo -e "${GREEN}Portainer: http://localhost:9000${NC}"
    fi
    echo ""
}

# Run as root check
if [ "$EUID" -ne 0 ]; then
  echo "Please run as root (sudo ./install.sh)"
  exit
fi

show_menu
