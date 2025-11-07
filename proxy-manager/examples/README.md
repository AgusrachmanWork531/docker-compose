# Integration Examples

Contoh-contoh lengkap integrasi aplikasi dengan Nginx Proxy Manager menggunakan network `npm_network`.

## Prerequisites

Sebelum menggunakan contoh-contoh ini, pastikan:

1. **NPM sudah running:**
   ```bash
   cd ~/docker-compose/proxy-manager
   docker compose up -d
   ```

2. **Network npm_network sudah dibuat:**
   ```bash
   docker network create npm_network
   ```

   Atau ubah di `docker-compose.yaml` NPM:
   ```yaml
   networks:
     npm_network:
       external: true
   ```

## Available Examples

### 1. WordPress
**Path:** `examples/wordpress/`

Setup WordPress dengan MySQL database.

```bash
cd examples/wordpress
docker compose up -d
```

**NPM Configuration:**
- Domain: `blog.yourdomain.com`
- Forward to: `wordpress:80`
- SSL: Enable (Let's Encrypt)

**Access:**
- http://blog.yourdomain.com (akan redirect ke HTTPS)
- WordPress admin: https://blog.yourdomain.com/wp-admin

### 2. Node.js API
**Path:** `examples/nodejs-api/`

REST API dengan PostgreSQL dan Redis.

**Requirements:**
- Buat folder `app/` dengan Node.js application
- Buat `app/Dockerfile`

```bash
cd examples/nodejs-api
docker compose up -d
```

**NPM Configuration:**
- Domain: `api.yourdomain.com`
- Forward to: `nodejs-api:3000`
- SSL: Enable

**Environment Variables:**
```env
DATABASE_URL=postgresql://apiuser:apipass@postgres:5432/apidb
REDIS_URL=redis://:redispass@redis:6379
```

### 3. Next.js Full Stack
**Path:** `examples/nextjs-fullstack/`

Complete full-stack application:
- Next.js Frontend (port 3000)
- Node.js Backend API (port 4000)
- PostgreSQL Database
- Redis Cache

**Requirements:**
- `frontend/` folder with Next.js app
- `backend/` folder with Node.js API
- Both with Dockerfiles

```bash
cd examples/nextjs-fullstack
docker compose up -d
```

**NPM Configuration:**

Frontend:
- Domain: `app.yourdomain.com`
- Forward to: `nextjs-frontend:3000`
- SSL: Enable

Backend:
- Domain: `api.yourdomain.com`
- Forward to: `nodejs-backend:4000`
- SSL: Enable

### 4. Python Flask
**Path:** `examples/python-flask/`

Flask application dengan PostgreSQL dan Redis.

**Requirements:**
- Buat folder `app/` dengan Flask application
- Buat `app/Dockerfile`
- Buat `app/wsgi.py`

```bash
cd examples/python-flask
docker compose up -d
```

**NPM Configuration:**
- Domain: `app.yourdomain.com`
- Forward to: `flask-app:5000`
- SSL: Enable

## General Setup Flow

Untuk semua examples:

### Step 1: Prepare Network
```bash
# Check if network exists
docker network ls | grep npm_network

# If not exists, create it
docker network create npm_network
```

### Step 2: Start Your Application
```bash
cd examples/your-chosen-example
docker compose up -d
```

### Step 3: Configure DNS
Point your domain to server IP:
```
Type: A
Name: app (or subdomain)
Value: YOUR_SERVER_IP
```

### Step 4: Configure in NPM
1. Login to NPM: http://YOUR_SERVER_IP:81
2. Go to **Hosts** → **Proxy Hosts**
3. Click **Add Proxy Host**
4. Fill in:
   - Domain Names: your-domain.com
   - Forward Hostname/IP: container-name
   - Forward Port: internal-port
   - Block Common Exploits: ✅
5. Go to **SSL** tab:
   - Force SSL: ✅
   - HTTP/2 Support: ✅
   - Request SSL Certificate: ✅
6. Click **Save**

### Step 5: Test
```bash
# Test HTTP (should redirect to HTTPS)
curl -I http://your-domain.com

# Test HTTPS
curl -I https://your-domain.com

# Or open in browser
open https://your-domain.com
```

## Customization

### Change Ports
Edit `expose` in docker-compose.yaml:
```yaml
services:
  my-app:
    expose:
      - "8080"  # Change to your app port
```

### Change Passwords
Edit environment variables:
```yaml
environment:
  POSTGRES_PASSWORD: your-secure-password
  REDIS_PASSWORD: your-redis-password
```

### Add More Services
Add to docker-compose.yaml:
```yaml
services:
  new-service:
    image: your-image:latest
    container_name: new-service
    expose:
      - "port"
    networks:
      - npm_network
```

## Troubleshooting

### 502 Bad Gateway
```bash
# Check if container is running
docker ps | grep your-container

# Check logs
docker logs your-container

# Check network
docker network inspect npm_network
```

### Cannot Connect to Database
```bash
# Check if database is ready
docker logs postgres-container

# Test connection from app container
docker exec app-container ping postgres
```

### SSL Certificate Error
```bash
# Check DNS
dig your-domain.com

# Wait for DNS propagation (up to 24 hours)
# Check: https://dnschecker.org
```

## Additional Resources

- Main Documentation: [../README.md](../README.md)
- Network Integration Guide: [../NETWORK-INTEGRATION.md](../NETWORK-INTEGRATION.md)
- Subdomain Setup: [../SUBDOMAIN-SETUP.md](../SUBDOMAIN-SETUP.md)

## Tips

1. **Always use `expose` instead of `ports`** - keeps internal only
2. **Use container names** as hostnames in NPM config
3. **Enable SSL** for all production deployments
4. **Use strong passwords** in environment variables
5. **Backup your volumes** regularly

## Need Help?

Check the main documentation or create an issue.
