# Nginx Proxy Manager with PostgreSQL & Redis

Setup Nginx Proxy Manager dengan Docker Compose lengkap dengan PostgreSQL database dan Redis cache, mengikuti best practices untuk production-ready deployment.

## Features

- **Easy SSL Management**: Automatic SSL certificates dengan Let's Encrypt
- **Web-based UI**: Manage proxies melalui web interface yang user-friendly
- **PostgreSQL Database**: Robust relational database untuk data persistence
- **Redis Cache**: High-performance caching layer
- **Access Control**: Built-in access lists dan authentication
- **Custom Nginx Config**: Support untuk custom Nginx configurations
- **Health Checks**: Automatic health monitoring untuk semua services
- **Management Tools**: pgAdmin untuk PostgreSQL, Redis Commander untuk Redis
- **Persistent Data**: Data disimpan di Docker volumes

## Architecture

```
Internet
    ↓
Port 80/443 → Nginx Proxy Manager → Backend Services
    ↓              ↓           ↓
Port 81     PostgreSQL    Redis Cache
Admin UI      (5432)        (6379)
                ↓             ↓
           pgAdmin (5050)  Redis Commander (8081)
```

## Services Overview

| Service | Port | Description |
|---------|------|-------------|
| Nginx Proxy Manager | 80, 443, 81 | Reverse proxy & SSL management |
| PostgreSQL | 5432 | Database server |
| Redis | 6379 | Cache & session store |
| pgAdmin | 5050 | PostgreSQL web UI |
| Redis Commander | 8081 | Redis web UI |

## Quick Start

### 1. Setup Environment Variables
```bash
cp .env.example .env
# Edit .env dan ubah password default
nano .env
```

**PENTING**: Ganti semua password default di `.env` file:
- `POSTGRES_PASSWORD` - PostgreSQL database password
- `REDIS_PASSWORD` - Redis password
- `PGADMIN_PASSWORD` - pgAdmin web UI password
- `REDIS_COMMANDER_PASSWORD` - Redis Commander password

### 2. Start Services
```bash
docker-compose up -d
```

### 3. Access Services

#### Nginx Proxy Manager
- URL: http://localhost:81
- Default credentials:
  - Email: `admin@example.com`
  - Password: `changeme`

**PENTING**: Segera ganti credentials setelah login pertama kali!

#### pgAdmin (PostgreSQL Management)
- URL: http://localhost:5050
- Credentials: sesuai `.env` (default: admin@admin.com / admin)
- Connect to PostgreSQL:
  - Host: `npm-postgres` atau `postgres`
  - Port: `5432`
  - Username: sesuai `POSTGRES_USER`
  - Password: sesuai `POSTGRES_PASSWORD`
  - Database: `npm`

#### Redis Commander (Redis Management)
- URL: http://localhost:8081
- Credentials: sesuai `.env` (default: admin / admin)
- Automatically connected to Redis instance

### 4. Configure Proxy Hosts

1. Login ke Admin UI
2. Go to "Proxy Hosts"
3. Click "Add Proxy Host"
4. Configure:
   - **Domain Names**: your-domain.com
   - **Scheme**: http atau https
   - **Forward Hostname/IP**: IP atau hostname backend service
   - **Forward Port**: Port backend service
   - **SSL**: Enable jika ingin SSL (Let's Encrypt)

## Best Practices Implementation

### 1. Security

**Headers** (sudah dikonfigurasi):
- X-Frame-Options: SAMEORIGIN
- X-Content-Type-Options: nosniff
- X-XSS-Protection: enabled

**Recommendations**:
- Ganti default password immediately
- Enable 2FA di user settings
- Gunakan strong passwords
- Limit access ke port 81 (admin UI) hanya dari trusted IPs

### 2. SSL/TLS

**Automatic SSL dengan Let's Encrypt**:
- Pilih "Request a new SSL Certificate" saat menambah proxy host
- Enable "Force SSL" untuk redirect HTTP ke HTTPS
- Enable "HTTP/2 Support" untuk better performance

**Custom SSL**:
- Upload custom certificates di "SSL Certificates" section

### 3. Database & Cache Configuration

#### PostgreSQL Optimizations
Setup sudah include performance tuning untuk production:
- Max connections: 200
- Shared buffers: 256MB
- Effective cache size: 1GB
- Work memory: 2MB
- WAL configuration untuk reliability

#### Redis Configuration
Redis dikonfigurasi untuk optimal caching:
- Max memory: 256MB dengan LRU eviction
- Persistence: AOF + RDB snapshots
- Password protection enabled
- Connection pooling ready

**Connection Strings**:
```bash
# PostgreSQL
postgresql://npm:password@npm-postgres:5432/npm

# Redis
redis://:password@npm-redis:6379/0
```

### 4. Performance Tuning

**Custom Nginx Config** (sudah ada di [config/custom-nginx.conf](config/custom-nginx.conf)):
- Client max body size: 100MB
- Optimized timeouts
- Buffer sizes optimization

**PostgreSQL Performance**:
```bash
# Check database performance
docker exec npm-postgres psql -U npm -c "SELECT * FROM pg_stat_database WHERE datname='npm';"

# Check slow queries
docker exec npm-postgres psql -U npm -c "SELECT * FROM pg_stat_statements ORDER BY total_time DESC LIMIT 10;"
```

**Redis Performance**:
```bash
# Check Redis info
docker exec npm-redis redis-cli -a your-password INFO

# Monitor Redis commands
docker exec npm-redis redis-cli -a your-password MONITOR
```

**Recommendations**:
- Enable caching untuk static content
- Use HTTP/2
- Enable gzip compression
- Use Redis untuk session storage
- Enable PostgreSQL query caching

**Backup Strategy**:
```bash
# Backup NPM data
docker run --rm \
  -v npm_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar czf /backup/npm-data-$(date +%Y%m%d).tar.gz /data

# Backup PostgreSQL database
docker exec npm-postgres pg_dump -U npm npm > backup-$(date +%Y%m%d).sql

# Backup PostgreSQL (compressed)
docker exec npm-postgres pg_dump -U npm npm | gzip > backup-$(date +%Y%m%d).sql.gz

# Backup Redis (RDB snapshot)
docker exec npm-redis redis-cli -a your-password SAVE
docker run --rm \
  -v redis_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar czf /backup/redis-data-$(date +%Y%m%d).tar.gz /data

# Atau gunakan Makefile
make backup
```

**Restore Database**:
```bash
# Restore PostgreSQL
cat backup-20240101.sql | docker exec -i npm-postgres psql -U npm npm

# Restore Redis
docker run --rm \
  -v redis_data:/data \
  -v $(pwd)/backups:/backup \
  alpine tar xzf /backup/redis-data-20240101.tar.gz -C /data
```

### 5. Monitoring & Logging

**Health Check**:
```bash
docker-compose ps  # Check container health
docker logs nginx-proxy-manager  # View NPM logs
docker logs npm-postgres  # View PostgreSQL logs
docker logs npm-redis  # View Redis logs
```

**PostgreSQL Monitoring**:
```bash
# Active connections
docker exec npm-postgres psql -U npm -c "SELECT count(*) FROM pg_stat_activity;"

# Database size
docker exec npm-postgres psql -U npm -c "SELECT pg_size_pretty(pg_database_size('npm'));"

# Table sizes
docker exec npm-postgres psql -U npm -c "SELECT schemaname, tablename, pg_size_pretty(pg_total_relation_size(schemaname||'.'||tablename)) FROM pg_tables ORDER BY pg_total_relation_size(schemaname||'.'||tablename) DESC LIMIT 10;"
```

**Redis Monitoring**:
```bash
# Redis info
docker exec npm-redis redis-cli -a your-password INFO stats

# Memory usage
docker exec npm-redis redis-cli -a your-password INFO memory

# Connected clients
docker exec npm-redis redis-cli -a your-password CLIENT LIST
```

**Access Logs**:
Nginx access logs tersimpan di container: `/data/logs/`

### 6. Network Isolation

Setup menggunakan custom network `proxy-network` dengan subnet dedicated:
- Subnet: 172.20.0.0/16
- Isolate dari network lain
- Bisa di-connect ke backend services

## Using PostgreSQL & Redis in Your Applications

### Connecting from Backend Services

#### PostgreSQL Connection
```bash
# Environment variables for your app
DATABASE_URL=postgresql://npm:changeme@npm-postgres:5432/npm
# or
DB_HOST=npm-postgres
DB_PORT=5432
DB_USER=npm
DB_PASSWORD=changeme
DB_NAME=npm
```

**Example Node.js (pg)**:
```javascript
const { Pool } = require('pg');
const pool = new Pool({
  host: 'npm-postgres',
  port: 5432,
  user: 'npm',
  password: process.env.POSTGRES_PASSWORD,
  database: 'npm'
});
```

**Example Python (psycopg2)**:
```python
import psycopg2
conn = psycopg2.connect(
    host="npm-postgres",
    port=5432,
    user="npm",
    password=os.getenv("POSTGRES_PASSWORD"),
    database="npm"
)
```

#### Redis Connection
```bash
# Environment variables for your app
REDIS_URL=redis://:changeme@npm-redis:6379/0
# or
REDIS_HOST=npm-redis
REDIS_PORT=6379
REDIS_PASSWORD=changeme
```

**Example Node.js (ioredis)**:
```javascript
const Redis = require('ioredis');
const redis = new Redis({
  host: 'npm-redis',
  port: 6379,
  password: process.env.REDIS_PASSWORD
});
```

**Example Python (redis-py)**:
```python
import redis
r = redis.Redis(
    host='npm-redis',
    port=6379,
    password=os.getenv('REDIS_PASSWORD'),
    decode_responses=True
)
```

### Use Cases

#### 1. Session Storage with Redis
```javascript
// Express.js with Redis session store
const session = require('express-session');
const RedisStore = require('connect-redis')(session);

app.use(session({
  store: new RedisStore({
    host: 'npm-redis',
    port: 6379,
    pass: process.env.REDIS_PASSWORD
  }),
  secret: 'your-secret-key',
  resave: false,
  saveUninitialized: false
}));
```

#### 2. Caching with Redis
```javascript
// Cache expensive database queries
async function getUser(userId) {
  const cacheKey = `user:${userId}`;

  // Try cache first
  let user = await redis.get(cacheKey);
  if (user) return JSON.parse(user);

  // Cache miss - query database
  user = await pool.query('SELECT * FROM users WHERE id = $1', [userId]);

  // Store in cache for 1 hour
  await redis.setex(cacheKey, 3600, JSON.stringify(user.rows[0]));

  return user.rows[0];
}
```

#### 3. Rate Limiting with PostgreSQL
```sql
-- Use the rate_limits table from init-db/01-init.sql
INSERT INTO rate_limits (ip_address, endpoint, request_count, window_start)
VALUES ($1, $2, 1, NOW())
ON CONFLICT (ip_address, endpoint, window_start)
DO UPDATE SET request_count = rate_limits.request_count + 1;
```

## Connecting Backend Services

### Method 1: Same Docker Compose File
```yaml
services:
  my-app:
    image: my-app:latest
    environment:
      DATABASE_URL: postgresql://npm:changeme@npm-postgres:5432/npm
      REDIS_URL: redis://:changeme@npm-redis:6379/0
    networks:
      - proxy-network
```

### Method 2: External Network
```bash
# Di docker-compose.yaml proxy-manager, set network sebagai external:
networks:
  proxy-network:
    external: true

# Create network
docker network create proxy-network

# Connect backend service
docker run --network proxy-network \
  -e DATABASE_URL=postgresql://npm:changeme@npm-postgres:5432/npm \
  -e REDIS_URL=redis://:changeme@npm-redis:6379/0 \
  my-app
```

### Method 3: Host Network
Gunakan IP host atau `host.docker.internal` untuk connect ke services di host.

## Common Configurations

### 1. Reverse Proxy untuk Web App
```
Domain: app.example.com
Forward: http://web-app:3000
SSL: Enable (Let's Encrypt)
Force SSL: Yes
HTTP/2: Yes
```

### 2. Reverse Proxy untuk API
```
Domain: api.example.com
Forward: http://api-server:8080
SSL: Enable
Cache Assets: Yes
WebSocket Support: Yes (if needed)
```

### 3. Load Balancing (Multiple Backends)
Gunakan "Custom Nginx Configuration" di Advanced tab:
```nginx
upstream backend {
    server backend1:8080;
    server backend2:8080;
    server backend3:8080;
}

location / {
    proxy_pass http://backend;
}
```

## Troubleshooting

### Port Already in Use
```bash
# Check what's using port 80/443
sudo lsof -i :80
sudo lsof -i :443

# Stop conflicting service atau ubah port di docker-compose.yaml
```

### SSL Certificate Issues
```bash
# Check Let's Encrypt rate limits
# Pastikan domain sudah pointing ke server IP
# Check DNS propagation: https://dnschecker.org

# View logs
docker logs nginx-proxy-manager
```

### Can't Access Backend Service
```bash
# Check network connectivity
docker exec nginx-proxy-manager ping backend-service

# Check if backend is on same network
docker network inspect proxy-network
```

### Permission Issues
```bash
# Check volume permissions
docker exec nginx-proxy-manager ls -la /data
```

## Maintenance

### Update to Latest Version
```bash
docker-compose pull
docker-compose up -d
```

### View Logs
```bash
docker-compose logs -f nginx-proxy-manager
```

### Restart Service
```bash
docker-compose restart nginx-proxy-manager
```

### Clean Up
```bash
# Stop and remove containers (data tetap tersimpan)
docker-compose down

# Remove everything including volumes (HATI-HATI!)
docker-compose down -v
```

## Advanced Configuration

### Custom Nginx Snippets
Di Proxy Host → Advanced, tambahkan custom config:
```nginx
# Rate limiting
limit_req zone=mylimit burst=20;

# Custom headers
add_header X-Custom-Header "value";

# IP whitelist
allow 192.168.1.0/24;
deny all;
```

### Wildcard SSL
Setup wildcard certificate untuk `*.example.com`:
1. SSL Certificates → Add SSL Certificate
2. Domain: `*.example.com`
3. Use DNS Challenge (required for wildcard)
4. Select DNS provider
5. Add API credentials

## Security Checklist

- [ ] Change default admin password
- [ ] Enable 2FA
- [ ] Limit admin UI access (port 81) to trusted IPs
- [ ] Use strong SSL/TLS settings
- [ ] Enable HTTP/2
- [ ] Set up regular backups
- [ ] Monitor logs regularly
- [ ] Keep image updated
- [ ] Use firewall rules
- [ ] Enable fail2ban (optional)

## Resources

- Official Documentation: https://nginxproxymanager.com
- GitHub: https://github.com/NginxProxyManager/nginx-proxy-manager
- Community Forum: https://github.com/NginxProxyManager/nginx-proxy-manager/discussions

## Port Reference

| Port | Service | Description |
|------|---------|-------------|
| 80 | HTTP | Public HTTP traffic |
| 443 | HTTPS | Public HTTPS traffic |
| 81 | Admin UI | Management interface |

## Volume Reference

| Volume | Purpose |
|--------|---------|
| npm_data | Application data, configs, logs |
| npm_letsencrypt | SSL certificates |
