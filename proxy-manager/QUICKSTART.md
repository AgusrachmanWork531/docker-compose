# Quick Start Guide

Panduan cepat untuk setup Nginx Proxy Manager dengan PostgreSQL & Redis.

## Prerequisites

- Docker & Docker Compose installed
- Ports available: 80, 443, 81, 5432, 6379, 5050, 8081

## 0. Install Docker & Docker Compose (if not installed)

### Quick Install (Recommended)
```bash
# Run automated installer
chmod +x install.sh
sudo ./install.sh
```

### Manual Install

#### Ubuntu/Debian:
```bash
# Install Docker
sudo apt update
sudo apt install -y docker.io docker-compose-plugin

# Start Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Verify
docker --version
docker compose version
```

#### CentOS/RHEL:
```bash
# Install Docker
sudo yum install -y docker docker-compose-plugin

# Start Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker
```

#### Already have docker-compose (V1)?
```bash
# Create alias for compatibility
echo 'alias docker-compose="docker compose"' >> ~/.bashrc
source ~/.bashrc
```

For detailed installation instructions, see [INSTALL.md](INSTALL.md)

## 1. Setup (1 minute)

```bash
# Clone atau masuk ke directory
cd proxy-manager

# Copy environment file
cp .env.example .env

# Edit passwords (PENTING!)
nano .env
```

## 2. Start Services (2 minutes)

```bash
# Start all services
make up
# atau: docker-compose up -d

# Check status
make health
# atau: docker-compose ps
```

## 3. Access Services

### Nginx Proxy Manager
- URL: http://localhost:81
- Email: `admin@example.com`
- Password: `changeme`

⚠️ **PENTING**: Ganti password setelah login!

### pgAdmin (PostgreSQL Manager)
- URL: http://localhost:5050
- Login: sesuai `.env` file

### Redis Commander
- URL: http://localhost:8081
- Login: sesuai `.env` file

## 4. Create First Proxy

1. Login ke NPM (http://localhost:81)
2. Click **Proxy Hosts** → **Add Proxy Host**
3. Fill in:
   - Domain: `your-domain.com`
   - Forward Hostname: `your-backend-service`
   - Forward Port: `3000` (or your port)
   - Enable **Block Common Exploits**
4. Go to **SSL** tab
   - Enable **Request New SSL Certificate**
   - Enable **Force SSL**
   - Enable **HTTP/2 Support**
5. Click **Save**

## 5. Connect Your Application

### Environment Variables
```bash
# PostgreSQL
DATABASE_URL=postgresql://npm:your-password@npm-postgres:5432/npm

# Redis
REDIS_URL=redis://:your-password@npm-redis:6379/0
```

### Docker Compose
```yaml
services:
  my-app:
    image: my-app:latest
    environment:
      DATABASE_URL: postgresql://npm:changeme@npm-postgres:5432/npm
      REDIS_URL: redis://:changeme@npm-redis:6379/0
    networks:
      - proxy-network

networks:
  proxy-network:
    external: true
```

## Common Commands

```bash
# View logs
make logs
docker-compose logs -f nginx-proxy-manager

# Backup everything
make backup

# Access PostgreSQL
make db-shell
# atau: docker exec -it npm-postgres psql -U npm -d npm

# Access Redis
make redis-cli
# atau: docker exec -it npm-redis redis-cli -a your-password

# Check Redis info
make redis-info

# Update to latest version
make update

# Stop services
make down

# Remove everything (WARNING: data loss!)
make clean
```

## Troubleshooting

### Port already in use
```bash
# Check what's using the port
sudo lsof -i :80
sudo lsof -i :443

# Stop conflicting service atau change port di docker-compose.yaml
```

### Can't connect to database
```bash
# Check if PostgreSQL is running
docker ps | grep postgres

# Check logs
docker logs npm-postgres

# Test connection
docker exec npm-postgres psql -U npm -d npm -c "SELECT 1;"
```

### Can't connect to Redis
```bash
# Check if Redis is running
docker ps | grep redis

# Check logs
docker logs npm-redis

# Test connection
docker exec npm-redis redis-cli -a your-password PING
```

### Services won't start
```bash
# Check docker logs
docker-compose logs

# Check disk space
df -h

# Restart docker
sudo systemctl restart docker  # Linux
# atau restart Docker Desktop   # Mac/Windows
```

## Next Steps

1. Read full [README.md](README.md) for advanced configuration
2. Setup SSL certificates for your domains
3. Configure backup automation
4. Setup monitoring
5. Review security best practices

## Need Help?

- Check [README.md](README.md) for detailed documentation
- Check logs: `make logs`
- Check health: `make health`
