#!/bin/bash

# Nginx Proxy Manager Installation Script
# This script will install Docker and Docker Compose if not already installed

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}================================${NC}"
echo -e "${GREEN}Nginx Proxy Manager Installer${NC}"
echo -e "${GREEN}================================${NC}"
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then
    echo -e "${YELLOW}This script needs sudo privileges. Running with sudo...${NC}"
    exec sudo "$0" "$@"
fi

# Detect OS
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VER=$VERSION_ID
else
    echo -e "${RED}Cannot detect OS. Please install Docker manually.${NC}"
    exit 1
fi

echo -e "${GREEN}Detected OS: $OS $VER${NC}"
echo ""

# Function to check if Docker is installed
check_docker() {
    if command -v docker &> /dev/null; then
        echo -e "${GREEN}✓ Docker is already installed${NC}"
        docker --version
        return 0
    else
        echo -e "${YELLOW}✗ Docker is not installed${NC}"
        return 1
    fi
}

# Function to check if Docker Compose is installed
check_docker_compose() {
    if docker compose version &> /dev/null; then
        echo -e "${GREEN}✓ Docker Compose (V2) is already installed${NC}"
        docker compose version
        return 0
    elif command -v docker-compose &> /dev/null; then
        echo -e "${GREEN}✓ Docker Compose (V1) is already installed${NC}"
        docker-compose --version
        return 0
    else
        echo -e "${YELLOW}✗ Docker Compose is not installed${NC}"
        return 1
    fi
}

# Install Docker on Ubuntu/Debian
install_docker_debian() {
    echo -e "${YELLOW}Installing Docker on Debian/Ubuntu...${NC}"

    # Update package index
    apt-get update

    # Install dependencies
    apt-get install -y \
        apt-transport-https \
        ca-certificates \
        curl \
        gnupg \
        lsb-release

    # Add Docker's official GPG key
    install -m 0755 -d /etc/apt/keyrings
    curl -fsSL https://download.docker.com/linux/$OS/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
    chmod a+r /etc/apt/keyrings/docker.gpg

    # Set up repository
    echo \
      "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/$OS \
      $(lsb_release -cs) stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null

    # Install Docker Engine
    apt-get update
    apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

    # Start and enable Docker
    systemctl start docker
    systemctl enable docker

    echo -e "${GREEN}✓ Docker installed successfully${NC}"
}

# Install Docker on CentOS/RHEL
install_docker_centos() {
    echo -e "${YELLOW}Installing Docker on CentOS/RHEL...${NC}"

    # Update package index
    yum update -y

    # Install dependencies
    yum install -y yum-utils

    # Add Docker repository
    yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

    # Install Docker Engine
    yum install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin

    # Start and enable Docker
    systemctl start docker
    systemctl enable docker

    echo -e "${GREEN}✓ Docker installed successfully${NC}"
}

# Main installation logic
main() {
    echo "Checking Docker installation..."
    if ! check_docker; then
        case $OS in
            ubuntu|debian)
                install_docker_debian
                ;;
            centos|rhel|rocky|almalinux)
                install_docker_centos
                ;;
            *)
                echo -e "${RED}Unsupported OS: $OS${NC}"
                echo "Please install Docker manually: https://docs.docker.com/engine/install/"
                exit 1
                ;;
        esac
    fi

    echo ""
    echo "Checking Docker Compose installation..."
    if ! check_docker_compose; then
        echo -e "${YELLOW}Installing Docker Compose plugin...${NC}"
        case $OS in
            ubuntu|debian)
                apt-get update
                apt-get install -y docker-compose-plugin
                ;;
            centos|rhel|rocky|almalinux)
                yum install -y docker-compose-plugin
                ;;
        esac
        echo -e "${GREEN}✓ Docker Compose installed successfully${NC}"
    fi

    echo ""
    echo -e "${GREEN}================================${NC}"
    echo -e "${GREEN}Installation Complete!${NC}"
    echo -e "${GREEN}================================${NC}"
    echo ""

    # Verify installation
    echo "Verification:"
    docker --version
    docker compose version

    echo ""
    echo -e "${GREEN}Next steps:${NC}"
    echo "1. Setup environment: cp .env.example .env && nano .env"
    echo "2. Start services: make up (or: docker compose up -d)"
    echo "3. Access NPM: http://localhost:81"
    echo ""
    echo "For more information, see README.md or QUICKSTART.md"
}

# Run main function
main

# Add current user to docker group (if not root)
if [ -n "$SUDO_USER" ]; then
    echo ""
    echo -e "${YELLOW}Adding user $SUDO_USER to docker group...${NC}"
    usermod -aG docker $SUDO_USER
    echo -e "${GREEN}✓ User added to docker group${NC}"
    echo -e "${YELLOW}Note: You may need to logout and login again for group changes to take effect${NC}"
    echo "Or run: newgrp docker"
fi
