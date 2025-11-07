# Network Integration Guide

Panduan lengkap untuk mengintegrasikan aplikasi/container lain dengan Nginx Proxy Manager menggunakan network `npm_network`.

## Table of Contents
- [Konsep Dasar](#konsep-dasar)
- [Method 1: Docker Compose di File Sama](#method-1-docker-compose-di-file-sama)
- [Method 2: Docker Compose di File Berbeda](#method-2-docker-compose-di-file-berbeda)
- [Method 3: Container yang Sudah Running](#method-3-container-yang-sudah-running)
- [Method 4: Docker Run Command](#method-4-docker-run-command)
- [Examples: Real Applications](#examples-real-applications)
- [Troubleshooting](#troubleshooting)

---

## Konsep Dasar

### Network Flow

```
Internet
    ↓
http://app.domain.com (Port 80/443)
    ↓
Nginx Proxy Manager
    ↓
npm_network (Docker internal network)
    ↓
your-app-container:3000 (internal port)
    ↓
Response
```

### Key Points

1. **Tidak perlu expose port** ke public - NPM yang handle routing
2. **Gunakan container name** sebagai hostname di NPM
3. **Semua container harus di network yang sama**: `npm_network`
4. **Port internal** cukup untuk komunikasi antar container

---

## Method 1: Docker Compose di File Sama

Tambahkan aplikasi Anda ke file `docker-compose.yaml` yang sama dengan NPM.

### Example 1: Single Web Application

```yaml
version: '3.8'

services:
  # Nginx Proxy Manager (existing)
  nginx-proxy-manager:
    image: jc21/nginx-proxy-manager:latest
    container_name: nginx-proxy-manager
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "81:81"
    volumes:
      - npm_data:/data
      - npm_letsencrypt:/etc/letsencrypt
    environment:
      DISABLE_IPV6: 'true'
    networks:
      - npm_network

  # Your Web Application
  web-app:
    image: nginx:alpine  # atau image app Anda
    container_name: web-app
    restart: unless-stopped
    expose:
      - "80"  # Internal port only
    volumes:
      - ./web-app:/usr/share/nginx/html:ro
    networks:
      - npm_network  # Same network as NPM

volumes:
  npm_data:
  npm_letsencrypt:

networks:
  npm_network:
    driver: bridge
```

**Setup di NPM:**
- Domain: `app.yourdomain.com`
- Forward to: `web-app:80`
- SSL: Enable

### Example 2: Multiple Applications

```yaml
version: '3.8'

services:
  nginx-proxy-manager:
    image: jc21/nginx-proxy-manager:latest
    container_name: nginx-proxy-manager
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "81:81"
    volumes:
      - npm_data:/data
      - npm_letsencrypt:/etc/letsencrypt
    networks:
      - npm_network

  # Frontend Application
  frontend:
    image: node:18-alpine
    container_name: frontend-app
    restart: unless-stopped
    working_dir: /app
    command: npm start
    expose:
      - "3000"
    volumes:
      - ./frontend:/app
    environment:
      - NODE_ENV=production
      - API_URL=https://api.yourdomain.com
    networks:
      - npm_network

  # Backend API
  backend:
    image: node:18-alpine
    container_name: backend-api
    restart: unless-stopped
    working_dir: /app
    command: npm start
    expose:
      - "8080"
    volumes:
      - ./backend:/app
    environment:
      - NODE_ENV=production
      - DATABASE_URL=postgresql://user:pass@db:5432/dbname
    networks:
      - npm_network
    depends_on:
      - database

  # Database (not exposed to NPM, internal only)
  database:
    image: postgres:16-alpine
    container_name: postgres-db
    restart: unless-stopped
    expose:
      - "5432"
    volumes:
      - db_data:/var/lib/postgresql/data
    environment:
      POSTGRES_DB: mydb
      POSTGRES_USER: myuser
      POSTGRES_PASSWORD: mypassword
    networks:
      - npm_network

  # Redis Cache (internal only)
  redis:
    image: redis:7-alpine
    container_name: redis-cache
    restart: unless-stopped
    expose:
      - "6379"
    networks:
      - npm_network

volumes:
  npm_data:
  npm_letsencrypt:
  db_data:

networks:
  npm_network:
    driver: bridge
```

**Setup di NPM:**
1. Frontend: `app.yourdomain.com` → `frontend-app:3000`
2. Backend: `api.yourdomain.com` → `backend-api:8080`

---

## Method 2: Docker Compose di File Berbeda

Jika aplikasi Anda di folder terpisah dengan docker-compose sendiri.

### Step 1: Set Network sebagai External

Di `proxy-manager/docker-compose.yaml`:
```yaml
networks:
  npm_network:
    external: true  # Changed from 'driver: bridge'
```

### Step 2: Create Network (One Time)

```bash
docker network create npm_network
```

### Step 3: Connect Your App

Di `your-app/docker-compose.yaml`:
```yaml
version: '3.8'

services:
  my-app:
    image: your-app:latest
    container_name: my-app
    restart: unless-stopped
    expose:
      - "3000"
    networks:
      - npm_network

networks:
  npm_network:
    external: true  # Use existing network
```

### Complete Example

**File 1: `~/proxy-manager/docker-compose.yaml`**
```yaml
version: '3.8'

services:
  nginx-proxy-manager:
    image: jc21/nginx-proxy-manager:latest
    container_name: nginx-proxy-manager
    restart: unless-stopped
    ports:
      - "80:80"
      - "443:443"
      - "81:81"
    volumes:
      - npm_data:/data
      - npm_letsencrypt:/etc/letsencrypt
    networks:
      - npm_network

volumes:
  npm_data:
  npm_letsencrypt:

networks:
  npm_network:
    external: true
```

**File 2: `~/wordpress/docker-compose.yaml`**
```yaml
version: '3.8'

services:
  wordpress:
    image: wordpress:latest
    container_name: wordpress-site
    restart: unless-stopped
    expose:
      - "80"
    volumes:
      - ./wp-content:/var/www/html/wp-content
    environment:
      WORDPRESS_DB_HOST: mysql-db
      WORDPRESS_DB_NAME: wordpress
      WORDPRESS_DB_USER: wpuser
      WORDPRESS_DB_PASSWORD: wppassword
    networks:
      - npm_network
    depends_on:
      - mysql

  mysql:
    image: mysql:8
    container_name: mysql-db
    restart: unless-stopped
    expose:
      - "3306"
    volumes:
      - mysql_data:/var/lib/mysql
    environment:
      MYSQL_DATABASE: wordpress
      MYSQL_USER: wpuser
      MYSQL_PASSWORD: wppassword
      MYSQL_ROOT_PASSWORD: rootpassword
    networks:
      - npm_network

volumes:
  mysql_data:

networks:
  npm_network:
    external: true
```

**Setup:**
```bash
# 1. Create network
docker network create npm_network

# 2. Start NPM
cd ~/proxy-manager
docker compose up -d

# 3. Start WordPress
cd ~/wordpress
docker compose up -d

# 4. Configure in NPM
# Domain: blog.yourdomain.com
# Forward: wordpress-site:80
```

---

## Method 3: Container yang Sudah Running

Jika container sudah running, connect ke network `npm_network`.

### Connect Single Container

```bash
# Connect existing container to npm_network
docker network connect npm_network my-running-container

# Verify
docker network inspect npm_network
```

### Example: Connect Existing Containers

```bash
# List running containers
docker ps

# Connect containers to npm_network
docker network connect npm_network my-web-app
docker network connect npm_network my-api-server
docker network connect npm_network my-database

# Check connection
docker inspect my-web-app | grep -A 10 Networks
```

---

## Method 4: Docker Run Command

Saat menjalankan container dengan `docker run`, tambahkan `--network npm_network`.

### Example 1: Simple Web Server

```bash
docker run -d \
  --name simple-web \
  --network npm_network \
  --expose 8080 \
  --restart unless-stopped \
  nginx:alpine
```

**Setup di NPM:**
- Domain: `simple.yourdomain.com`
- Forward: `simple-web:80`

### Example 2: Node.js Application

```bash
docker run -d \
  --name nodejs-app \
  --network npm_network \
  --expose 3000 \
  --restart unless-stopped \
  -e NODE_ENV=production \
  node:18-alpine \
  node server.js
```

**Setup di NPM:**
- Domain: `app.yourdomain.com`
- Forward: `nodejs-app:3000`

### Example 3: Multiple Containers

```bash
# Database
docker run -d \
  --name postgres \
  --network npm_network \
  --expose 5432 \
  -e POSTGRES_PASSWORD=secret \
  postgres:16-alpine

# Backend API
docker run -d \
  --name api \
  --network npm_network \
  --expose 8080 \
  -e DATABASE_URL=postgresql://postgres:secret@postgres:5432/db \
  your-api:latest

# Frontend
docker run -d \
  --name frontend \
  --network npm_network \
  --expose 3000 \
  -e API_URL=https://api.yourdomain.com \
  your-frontend:latest
```

**Setup di NPM:**
1. API: `api.yourdomain.com` → `api:8080`
2. Frontend: `app.yourdomain.com` → `frontend:3000`

---

## Examples: Real Applications

### Example 1: WordPress + MySQL

```yaml
version: '3.8'

services:
  wordpress:
    image: wordpress:latest
    container_name: wordpress
    restart: unless-stopped
    expose:
      - "80"
    environment:
      WORDPRESS_DB_HOST: mysql
      WORDPRESS_DB_NAME: wordpress
      WORDPRESS_DB_USER: wpuser
      WORDPRESS_DB_PASSWORD: changeme
    volumes:
      - wordpress_data:/var/www/html
    networks:
      - npm_network

  mysql:
    image: mysql:8
    container_name: mysql
    restart: unless-stopped
    expose:
      - "3306"
    environment:
      MYSQL_DATABASE: wordpress
      MYSQL_USER: wpuser
      MYSQL_PASSWORD: changeme
      MYSQL_ROOT_PASSWORD: rootchangeme
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - npm_network

volumes:
  wordpress_data:
  mysql_data:

networks:
  npm_network:
    external: true
```

**NPM Config:**
- Domain: `blog.yourdomain.com`
- Forward: `wordpress:80`
- SSL: Enable

### Example 2: Next.js Frontend + Node.js API

```yaml
version: '3.8'

services:
  nextjs-frontend:
    build: ./frontend
    container_name: nextjs-app
    restart: unless-stopped
    expose:
      - "3000"
    environment:
      - NEXT_PUBLIC_API_URL=https://api.yourdomain.com
    networks:
      - npm_network

  nodejs-api:
    build: ./backend
    container_name: nodejs-api
    restart: unless-stopped
    expose:
      - "4000"
    environment:
      - NODE_ENV=production
      - DATABASE_URL=postgresql://user:pass@postgres:5432/mydb
      - REDIS_URL=redis://redis:6379
    networks:
      - npm_network
    depends_on:
      - postgres
      - redis

  postgres:
    image: postgres:16-alpine
    container_name: postgres
    restart: unless-stopped
    expose:
      - "5432"
    environment:
      POSTGRES_DB: mydb
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - npm_network

  redis:
    image: redis:7-alpine
    container_name: redis
    restart: unless-stopped
    expose:
      - "6379"
    networks:
      - npm_network

volumes:
  postgres_data:

networks:
  npm_network:
    external: true
```

**NPM Config:**
1. Frontend: `app.yourdomain.com` → `nextjs-app:3000`
2. API: `api.yourdomain.com` → `nodejs-api:4000`

### Example 3: PHP Application + MySQL

```yaml
version: '3.8'

services:
  php-app:
    image: php:8.2-fpm-alpine
    container_name: php-app
    restart: unless-stopped
    expose:
      - "9000"
    volumes:
      - ./src:/var/www/html
    networks:
      - npm_network

  nginx:
    image: nginx:alpine
    container_name: nginx-php
    restart: unless-stopped
    expose:
      - "80"
    volumes:
      - ./src:/var/www/html:ro
      - ./nginx.conf:/etc/nginx/conf.d/default.conf:ro
    networks:
      - npm_network
    depends_on:
      - php-app

  mysql:
    image: mysql:8
    container_name: mysql-php
    restart: unless-stopped
    expose:
      - "3306"
    environment:
      MYSQL_DATABASE: myapp
      MYSQL_USER: appuser
      MYSQL_PASSWORD: apppass
      MYSQL_ROOT_PASSWORD: rootpass
    volumes:
      - mysql_data:/var/lib/mysql
    networks:
      - npm_network

volumes:
  mysql_data:

networks:
  npm_network:
    external: true
```

**NPM Config:**
- Domain: `app.yourdomain.com`
- Forward: `nginx-php:80`
- SSL: Enable

### Example 4: Python Flask + PostgreSQL + Redis

```yaml
version: '3.8'

services:
  flask-app:
    build: .
    container_name: flask-app
    restart: unless-stopped
    expose:
      - "5000"
    command: gunicorn -w 4 -b 0.0.0.0:5000 app:app
    environment:
      - FLASK_ENV=production
      - DATABASE_URL=postgresql://user:pass@postgres:5432/flaskdb
      - REDIS_URL=redis://redis:6379/0
    networks:
      - npm_network
    depends_on:
      - postgres
      - redis

  postgres:
    image: postgres:16-alpine
    container_name: postgres-flask
    restart: unless-stopped
    expose:
      - "5432"
    environment:
      POSTGRES_DB: flaskdb
      POSTGRES_USER: user
      POSTGRES_PASSWORD: pass
    volumes:
      - postgres_data:/var/lib/postgresql/data
    networks:
      - npm_network

  redis:
    image: redis:7-alpine
    container_name: redis-flask
    restart: unless-stopped
    expose:
      - "6379"
    command: redis-server --requirepass redispass
    networks:
      - npm_network

volumes:
  postgres_data:

networks:
  npm_network:
    external: true
```

**NPM Config:**
- Domain: `app.yourdomain.com`
- Forward: `flask-app:5000`
- SSL: Enable

---

## Troubleshooting

### Issue 1: 502 Bad Gateway

**Penyebab:**
- Container tidak running
- Salah container name
- Container tidak di network yang sama

**Solusi:**
```bash
# Check container running
docker ps | grep my-app

# Check network membership
docker network inspect npm_network

# Connect container to network
docker network connect npm_network my-app

# Restart NPM
docker restart nginx-proxy-manager
```

### Issue 2: Cannot Resolve Container Name

**Penyebab:**
- Container name salah
- Network berbeda

**Solusi:**
```bash
# Test DNS resolution dari NPM
docker exec nginx-proxy-manager ping my-app

# Check container name
docker ps --format "table {{.Names}}\t{{.Networks}}"

# Ensure same network
docker network inspect npm_network | grep Name
```

### Issue 3: Connection Timeout

**Penyebab:**
- Port salah
- Aplikasi belum ready

**Solusi:**
```bash
# Check application logs
docker logs my-app

# Test connection from NPM container
docker exec nginx-proxy-manager curl http://my-app:3000

# Check if port is listening
docker exec my-app netstat -tuln | grep 3000
```

### Issue 4: Network Not Found

**Penyebab:**
- Network belum dibuat (jika external)

**Solusi:**
```bash
# Create network
docker network create npm_network

# Verify
docker network ls | grep npm_network
```

### Issue 5: Port Conflict

**Penyebab:**
- Port di-publish dan conflict

**Solusi:**
```yaml
# ❌ Don't use ports (publish to host)
ports:
  - "3000:3000"

# ✅ Use expose only (internal)
expose:
  - "3000"
```

---

## Best Practices

### 1. Don't Expose Ports to Host

```yaml
# ❌ BAD - Exposes to internet
ports:
  - "3000:3000"

# ✅ GOOD - Internal only
expose:
  - "3000"
```

### 2. Use Container Names as Hostnames

```yaml
# Container name
container_name: my-api

# In NPM, forward to:
# my-api:3000
```

### 3. Use Environment Variables

```yaml
services:
  app:
    environment:
      - API_URL=https://api.yourdomain.com
      - DATABASE_URL=postgresql://user:pass@postgres:5432/db
```

### 4. Use Dependencies

```yaml
services:
  app:
    depends_on:
      - database
      - redis
```

### 5. Use Health Checks

```yaml
services:
  app:
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:3000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
```

---

## Network Commands

```bash
# List networks
docker network ls

# Inspect network
docker network inspect npm_network

# List containers in network
docker network inspect npm_network | grep Name

# Create network
docker network create npm_network

# Connect container
docker network connect npm_network my-container

# Disconnect container
docker network disconnect npm_network my-container

# Remove network (must have no containers)
docker network rm npm_network
```

---

## Summary

✅ **Gunakan `npm_network` untuk semua aplikasi**
✅ **Jangan expose port ke host** (gunakan `expose` bukan `ports`)
✅ **Gunakan container name** sebagai hostname di NPM
✅ **Semua container harus di network yang sama**
✅ **Port internal cukup** untuk komunikasi antar container

**Setup Flow:**
1. Container di `npm_network`
2. Configure proxy di NPM (port 81)
3. Access via domain (no port needed!)

---

📖 Untuk panduan NPM, lihat [README.md](README.md)
