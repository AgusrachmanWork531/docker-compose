# Setup Subdomain Tanpa Port

Panduan setup subdomain dengan Nginx Proxy Manager sehingga bisa diakses **tanpa perlu port** di URL.

## Konsep

Dengan NPM, Anda bisa akses aplikasi seperti ini:

```
✅ https://app.yourdomain.com
✅ https://api.yourdomain.com
✅ https://admin.yourdomain.com

❌ TIDAK PERLU: https://app.yourdomain.com:3000
```

NPM akan otomatis routing request ke backend yang sesuai.

## Setup DNS

Sebelum konfigurasi NPM, setup DNS terlebih dahulu.

### Option 1: Wildcard (Paling Mudah)

```
Type: A
Name: *
Value: YOUR_SERVER_IP
TTL: 3600
```

Semua subdomain otomatis pointing ke server Anda:
- `app.yourdomain.com` → YOUR_SERVER_IP
- `api.yourdomain.com` → YOUR_SERVER_IP
- `anything.yourdomain.com` → YOUR_SERVER_IP

### Option 2: Individual Records

```
Type: A
Name: app
Value: YOUR_SERVER_IP

Type: A
Name: api
Value: YOUR_SERVER_IP

Type: A
Name: admin
Value: YOUR_SERVER_IP
```

### Verify DNS

```bash
# Check if DNS sudah pointing
dig app.yourdomain.com

# Atau online: https://dnschecker.org
```

## Setup Backend Application

### Jika Backend di Docker

Pastikan backend container ada di network yang sama dengan NPM:

```yaml
# your-app/docker-compose.yaml
version: '3.8'

services:
  my-app:
    image: your-app:latest
    container_name: my-app
    restart: unless-stopped
    expose:
      - "3000"  # Internal port only
    networks:
      - npm_network

networks:
  npm_network:
    external: true  # Use NPM network
```

**PENTING**: Jangan expose port ke public (jangan pakai `ports:`), cukup `expose:`.

### Jika Backend di Server (Non-Docker)

Gunakan IP server atau `host.docker.internal`:
- IP Local: `192.168.1.x`
- Localhost dari container: `host.docker.internal`

## Konfigurasi di NPM

### 1. Login ke NPM Admin

```
URL: http://YOUR-SERVER-IP:81
Email: admin@example.com
Password: changeme
```

### 2. Add Proxy Host

1. Klik **Hosts** → **Proxy Hosts**
2. Klik **Add Proxy Host**

#### Tab Details:

```
Domain Names: app.yourdomain.com
Scheme: http
Forward Hostname/IP: my-app  (container name)
Forward Port: 3000           (internal port)

☑ Block Common Exploits
☑ Websockets Support (if needed)
☐ Cache Assets (disable for dynamic sites)
```

#### Tab SSL:

```
☑ Force SSL
☑ HTTP/2 Support
☑ HSTS Enabled

SSL Certificate: Request a new SSL Certificate
☑ Agree to Let's Encrypt Terms
Email: your-email@example.com
```

3. Klik **Save**

NPM akan otomatis:
- Request SSL certificate dari Let's Encrypt
- Setup redirect HTTP → HTTPS
- Configure reverse proxy

### 3. Test

```bash
# Test HTTP (akan redirect ke HTTPS)
curl -I http://app.yourdomain.com

# Test HTTPS
curl -I https://app.yourdomain.com

# Atau buka di browser
# https://app.yourdomain.com
```

## Multiple Subdomains

Setup untuk multiple apps:

### App 1: Frontend
```
Domain: app.yourdomain.com
Forward: frontend-app:3000
SSL: Enable
```

### App 2: Backend API
```
Domain: api.yourdomain.com
Forward: api-server:8080
SSL: Enable
```

### App 3: Admin Panel
```
Domain: admin.yourdomain.com
Forward: admin-panel:4000
SSL: Enable
Access List: (optional) Restrict by IP
```

## Example: Complete Setup

```yaml
# docker-compose.yaml for your apps
version: '3.8'

services:
  # Frontend
  frontend:
    image: your-frontend:latest
    container_name: frontend-app
    expose:
      - "3000"
    networks:
      - npm_network

  # Backend API
  api:
    image: your-api:latest
    container_name: api-server
    expose:
      - "8080"
    networks:
      - npm_network

  # Admin Panel
  admin:
    image: your-admin:latest
    container_name: admin-panel
    expose:
      - "4000"
    networks:
      - npm_network

networks:
  npm_network:
    external: true
```

Kemudian setup 3 proxy hosts di NPM:
1. `app.yourdomain.com` → `frontend-app:3000`
2. `api.yourdomain.com` → `api-server:8080`
3. `admin.yourdomain.com` → `admin-panel:4000`

## Request Flow

```
User Browser
    ↓
https://app.yourdomain.com (no port!)
    ↓
Internet (Port 443)
    ↓
Nginx Proxy Manager (Container)
    ↓
frontend-app:3000 (Internal - tidak terlihat public)
    ↓
Response ← User
```

## Troubleshooting

### 502 Bad Gateway

**Penyebab:**
- Backend container tidak running
- Salah container name/IP
- Container tidak di network yang sama

**Solusi:**
```bash
# Check backend running
docker ps | grep my-app

# Check network
docker network inspect npm_network

# Connect container to network
docker network connect npm_network my-app

# Check logs
docker logs my-app
docker logs nginx-proxy-manager
```

### SSL Certificate Error

**Penyebab:**
- DNS belum propagate
- Port 80/443 tidak accessible dari internet
- Let's Encrypt rate limit

**Solusi:**
```bash
# Check DNS
dig app.yourdomain.com

# Check ports
telnet YOUR_SERVER_IP 80
telnet YOUR_SERVER_IP 443

# Check firewall
sudo ufw status
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp

# Wait for DNS propagation (up to 24 hours)
```

### Cannot Access Subdomain

**Solusi:**
```bash
# Test from server
curl http://localhost:3000  # Test backend directly

# Check DNS
nslookup app.yourdomain.com

# Check NPM logs
docker logs nginx-proxy-manager -f

# Verify proxy host settings in NPM UI
```

## Security Tips

1. **Don't expose backend ports**
   ```yaml
   # ❌ BAD
   ports:
     - "3000:3000"

   # ✅ GOOD
   expose:
     - "3000"
   ```

2. **Always enable SSL**
   - Force SSL enabled
   - HTTP/2 enabled
   - HSTS enabled

3. **Use Access Lists for sensitive apps**
   - Admin panels
   - Development environments
   - Database tools

4. **Enable security features**
   - Block Common Exploits: ✅
   - Strong passwords
   - 2FA enabled

## Summary

✅ **Setup subdomain TANPA port:**
```
Access: https://app.yourdomain.com
NOT: https://app.yourdomain.com:3000
```

✅ **Key points:**
1. Setup DNS (A record or wildcard)
2. Container di network yang sama
3. Configure proxy host di NPM
4. Enable SSL (Let's Encrypt)
5. Don't expose backend ports

✅ **Benefits:**
- Clean URLs (no port numbers)
- Free SSL certificates
- Easy management via GUI
- Multiple apps on same server
- Professional appearance

---

📖 Detail lengkap: [README.md](README.md)
