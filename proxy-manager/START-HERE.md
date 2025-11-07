# 🚀 Quick Start - Proxy Manager

## Step 1: Install Docker & Docker Compose

### Automated Installation (Easiest)
```bash
sudo chmod +x install.sh
sudo ./install.sh
```

### Manual Installation (Ubuntu/Debian)
```bash
# Install Docker and Docker Compose
sudo apt update
sudo apt install -y docker.io docker-compose-plugin

# Start Docker
sudo systemctl start docker
sudo systemctl enable docker

# Add your user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Verify installation
docker --version
docker compose version
```

## Step 2: Setup Environment
```bash
# Copy environment file
cp .env.example .env

# Edit passwords (IMPORTANT!)
nano .env
```

⚠️ **Change all passwords in .env file!**

## Step 3: Start Services
```bash
# Using make (if available)
make up

# Or directly with docker compose
docker compose up -d
```

## Step 4: Access Services

| Service | URL | Default Login |
|---------|-----|---------------|
| **Nginx Proxy Manager** | http://YOUR-SERVER-IP:81 | admin@example.com / changeme |
| **pgAdmin** | http://YOUR-SERVER-IP:5050 | admin@admin.com / admin |
| **Redis Commander** | http://YOUR-SERVER-IP:8081 | admin / admin |

⚠️ **IMPORTANT**: Change default passwords after first login!

## Common Commands

```bash
# View logs
docker compose logs -f

# Check status
docker compose ps

# Stop services
docker compose down

# Restart services
docker compose restart

# Access PostgreSQL
docker exec -it npm-postgres psql -U npm -d npm

# Access Redis
docker exec -it npm-redis redis-cli -a changeme
```

## Troubleshooting

### "docker-compose: command not found"
```bash
# Use docker compose (with space) instead
docker compose up -d

# Or create an alias
echo 'alias docker-compose="docker compose"' >> ~/.bashrc
source ~/.bashrc
```

### Port already in use
```bash
# Check what's using the port
sudo lsof -i :80
sudo lsof -i :443

# Stop conflicting service
sudo systemctl stop apache2
sudo systemctl stop nginx
```

### Permission denied
```bash
# Add user to docker group
sudo usermod -aG docker $USER
newgrp docker

# Or run with sudo
sudo docker compose up -d
```

### Cannot connect to Docker daemon
```bash
# Start Docker service
sudo systemctl start docker
sudo systemctl status docker
```

## Next Steps

1. Configure your first proxy host in NPM (port 81)
2. Setup SSL certificate (Let's Encrypt)
3. Connect your backend applications
4. Setup regular backups

## Documentation

- **[QUICKSTART.md](QUICKSTART.md)** - Detailed quick start guide
- **[README.md](README.md)** - Complete documentation
- **[INSTALL.md](INSTALL.md)** - Detailed installation guide
- **[ARCHITECTURE.md](ARCHITECTURE.md)** - System architecture

## Getting Help

Check logs for errors:
```bash
docker compose logs -f nginx-proxy-manager
docker compose logs -f npm-postgres
docker compose logs -f npm-redis
```

## Security Checklist

- [ ] Change all default passwords in `.env`
- [ ] Change NPM admin password after first login
- [ ] Setup firewall rules (allow only necessary ports)
- [ ] Enable 2FA in NPM
- [ ] Setup regular backups
- [ ] Keep services updated

---

**Need help?** Check [README.md](README.md) or [QUICKSTART.md](QUICKSTART.md) for detailed instructions.
