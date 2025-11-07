# Installation Guide

Panduan instalasi untuk berbagai sistem operasi.

## Prerequisites

### Check if Docker is installed
```bash
docker --version
```

If Docker is not installed, follow the installation guide below.

---

## Ubuntu/Debian Installation

### 1. Install Docker
```bash
# Update package index
sudo apt update

# Install dependencies
sudo apt install -y \
    apt-transport-https \
    ca-certificates \
    curl \
    gnupg \
    lsb-release

# Add Docker's official GPG key
curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /usr/share/keyrings/docker-archive-keyring.gpg

# Set up stable repository
echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/docker-archive-keyring.gpg] https://download.docker.com/linux/ubuntu \
  $(lsb_release -cs) stable" | sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

# Install Docker Engine
sudo apt update
sudo apt install -y docker-ce docker-ce-cli containerd.io

# Start and enable Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add your user to docker group (to run without sudo)
sudo usermod -aG docker $USER

# Apply the new group membership (or logout/login)
newgrp docker
```

### 2. Install Docker Compose

#### Option A: Docker Compose V2 (Recommended - Plugin)
```bash
# This is already included with Docker Desktop and recent Docker Engine versions
docker compose version

# If not available, install plugin:
sudo apt update
sudo apt install docker-compose-plugin

# Verify installation
docker compose version
```

#### Option B: Docker Compose V1 (Standalone)
```bash
# Download latest version
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose

# Apply executable permissions
sudo chmod +x /usr/local/bin/docker-compose

# Verify installation
docker-compose --version
```

### 3. Verify Installation
```bash
# Check Docker
docker --version
docker ps

# Check Docker Compose
docker compose version  # V2
# or
docker-compose --version  # V1
```

---

## CentOS/RHEL Installation

### 1. Install Docker
```bash
# Update package index
sudo yum update -y

# Install required packages
sudo yum install -y yum-utils

# Add Docker repository
sudo yum-config-manager --add-repo https://download.docker.com/linux/centos/docker-ce.repo

# Install Docker Engine
sudo yum install -y docker-ce docker-ce-cli containerd.io

# Start and enable Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add your user to docker group
sudo usermod -aG docker $USER
newgrp docker
```

### 2. Install Docker Compose
```bash
# Install plugin
sudo yum install docker-compose-plugin

# Or install standalone version
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose
```

---

## macOS Installation

### Using Docker Desktop (Recommended)
```bash
# Download Docker Desktop from:
# https://www.docker.com/products/docker-desktop

# Or using Homebrew
brew install --cask docker

# Start Docker Desktop from Applications
# Docker Compose is included
```

### Using Homebrew (Alternative)
```bash
# Install Docker
brew install docker docker-compose

# Install Docker Machine (if needed)
brew install docker-machine
```

---

## Windows Installation

### Using Docker Desktop (Recommended)
1. Download Docker Desktop from: https://www.docker.com/products/docker-desktop
2. Run the installer
3. Follow the installation wizard
4. Restart your computer
5. Docker Compose is included

### Using WSL2 (Windows Subsystem for Linux)
```bash
# In WSL2 terminal, follow Ubuntu installation steps above
```

---

## Quick Setup After Installation

### 1. Navigate to project directory
```bash
cd ~/docker-compose/proxy-manager
```

### 2. Check which Docker Compose version you have
```bash
# V2 (plugin)
docker compose version

# V1 (standalone)
docker-compose --version
```

### 3. Update Makefile if using Docker Compose V2

If you're using Docker Compose V2 (recommended), the commands use `docker compose` (with a space) instead of `docker-compose` (with a hyphen).

**Option A: Create an alias (Quick Fix)**
```bash
# Add to your ~/.bashrc or ~/.zshrc
echo 'alias docker-compose="docker compose"' >> ~/.bashrc
source ~/.bashrc
```

**Option B: Use the commands directly**
```bash
# Instead of make commands, use docker compose directly:
docker compose up -d
docker compose down
docker compose logs -f
```

### 4. Setup environment and start services
```bash
# Copy environment file
cp .env.example .env

# Edit passwords (IMPORTANT!)
nano .env

# Start services
make up  # if using V1 or with alias
# or
docker compose up -d  # if using V2
```

---

## Troubleshooting

### Docker daemon not running
```bash
# Linux
sudo systemctl start docker
sudo systemctl status docker

# macOS/Windows
# Start Docker Desktop application
```

### Permission denied
```bash
# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Or run with sudo (not recommended)
sudo docker ps
```

### Port already in use
```bash
# Check what's using the port
sudo lsof -i :80
sudo lsof -i :443

# Stop conflicting service
sudo systemctl stop apache2  # Example
sudo systemctl stop nginx    # Example
```

### Cannot connect to Docker daemon
```bash
# Check if Docker is running
sudo systemctl status docker

# Check Docker socket
ls -la /var/run/docker.sock

# Fix socket permissions
sudo chmod 666 /var/run/docker.sock
```

### docker-compose command not found
```bash
# Check if plugin is installed
docker compose version

# If not, install it:
sudo apt install docker-compose-plugin  # Ubuntu/Debian
sudo yum install docker-compose-plugin  # CentOS/RHEL

# Or create alias
alias docker-compose="docker compose"
```

---

## Post-Installation Verification

Run these commands to verify everything is working:

```bash
# Check Docker
docker --version
docker ps
docker info

# Check Docker Compose
docker compose version  # V2
docker-compose --version  # V1

# Check network
docker network ls

# Check volumes
docker volume ls

# Test with hello-world
docker run hello-world
```

---

## Next Steps

After installation is complete:

1. Read [QUICKSTART.md](QUICKSTART.md) for quick setup
2. Read [README.md](README.md) for detailed documentation
3. Check [ARCHITECTURE.md](ARCHITECTURE.md) for system overview

---

## Useful Commands Reference

```bash
# Docker commands
docker ps                    # List running containers
docker ps -a                 # List all containers
docker images               # List images
docker logs <container>     # View logs
docker exec -it <container> bash  # Access container shell

# Docker Compose V2 (plugin)
docker compose up -d        # Start services
docker compose down         # Stop services
docker compose ps           # List services
docker compose logs -f      # Follow logs

# Docker Compose V1 (standalone)
docker-compose up -d
docker-compose down
docker-compose ps
docker-compose logs -f
```

---

## Getting Help

- Docker Documentation: https://docs.docker.com/
- Docker Compose Documentation: https://docs.docker.com/compose/
- Project Issues: Check README.md for troubleshooting section
