# Nginx Proxy Manager

Setup Nginx Proxy Manager dengan Docker Compose - simple, mudah, dan praktis untuk manage reverse proxy dengan GUI.

## Apa itu Nginx Proxy Manager?

Nginx Proxy Manager adalah tool berbasis GUI yang memudahkan konfigurasi Nginx sebagai reverse proxy tanpa perlu edit file config manual.

**Fitur utama:**
- ✅ Web-based GUI yang user-friendly
- ✅ Automatic SSL certificate (Let's Encrypt)
- ✅ Reverse proxy dengan mudah
- ✅ Manage multiple domains/subdomains
- ✅ Access control & authentication
- ✅ No manual config files

## Quick Start

### 1. Install Docker & Docker Compose

#### Ubuntu/Debian:
```bash
sudo apt update
sudo apt install -y docker.io docker-compose-plugin
sudo systemctl start docker
sudo systemctl enable docker
```

#### CentOS/RHEL:
```bash
sudo yum install -y docker docker-compose-plugin
sudo systemctl start docker
sudo systemctl enable docker
```

### 2. Clone atau Download Project

```bash
cd ~/
git clone <your-repo-url> docker-compose
cd docker-compose/proxy-manager
```

### 3. Start Nginx Proxy Manager

```bash
# Using make
make up

# Or directly with docker compose
docker compose up -d
```

### 4. Access Admin Panel

```
URL: http://your-server-ip:81

Default Login:
Email: admin@example.com
Password: changeme
```

⚠️ **PENTING**: Ganti password setelah login pertama kali!

## Cara Menggunakan

### 1. Setup Reverse Proxy untuk Website/App

1. Login ke Admin Panel (port 81)
2. Go to **Hosts** → **Proxy Hosts**
3. Click **Add Proxy Host**
4. Fill in:
   - **Domain Names**: `your-domain.com` atau `subdomain.domain.com`
   - **Scheme**: `http` (atau `https` jika backend pakai SSL)
   - **Forward Hostname/IP**: IP server backend atau container name
   - **Forward Port**: Port aplikasi backend (contoh: 3000)
   - ✅ Check **Block Common Exploits**
   - ✅ Check **Websockets Support** (jika diperlukan)

5. Go to **SSL** tab:
   - ✅ Check **Force SSL**
   - ✅ Check **HTTP/2 Support**
   - Click **Request a new SSL Certificate**
   - ✅ Agree to Let's Encrypt Terms
   - Enter your email
   - Click **Save**

### 2. Example: Proxy ke Aplikasi Docker

Jika aplikasi Anda running di Docker, tambahkan ke network yang sama:

```yaml
# your-app/docker-compose.yaml
version: '3.8'

services:
  my-app:
    image: your-app:latest
    container_name: my-app
    expose:
      - "3000"
    networks:
      - npm_network

networks:
  npm_network:
    external: true
```

Kemudian di NPM, forward ke `my-app:3000` (container name + port).

### 3. Multiple Subdomains

Anda bisa setup multiple subdomains dengan mudah:

```
app.domain.com → forward to → app-container:3000
api.domain.com → forward to → api-container:8080
admin.domain.com → forward to → admin-container:4000
```

Setiap subdomain bisa punya SSL certificate sendiri (gratis dari Let's Encrypt).

## DNS Configuration

Sebelum setup domain/subdomain, pastikan DNS sudah pointing ke server:

### Option 1: A Record per Subdomain
```
Type: A Record
Name: app
Value: YOUR_SERVER_IP

Type: A Record
Name: api
Value: YOUR_SERVER_IP
```

### Option 2: Wildcard (Recommended)
```
Type: A Record
Name: *
Value: YOUR_SERVER_IP
```

Dengan wildcard, semua subdomain otomatis pointing ke server Anda.

## Commands

```bash
# Start NPM
make up

# Stop NPM
make down

# Restart NPM
make restart

# View logs
make logs

# Remove all (including data)
make clean
```

Atau gunakan docker compose langsung:
```bash
docker compose up -d
docker compose down
docker compose logs -f
docker compose ps
```

## Folder Structure

```
proxy-manager/
├── docker-compose.yaml    # Main compose file
├── Makefile              # Helper commands
├── README.md             # This file
├── QUICKSTART.md         # Quick start guide
└── SUBDOMAIN-SETUP.md    # Detailed subdomain setup
```

## Data Persistence

Data disimpan di Docker volumes:
- `npm_data` - Configuration, database, logs
- `npm_letsencrypt` - SSL certificates

Volumes ini persistent, jadi data tidak hilang saat restart container.

## Ports

| Port | Service | Description |
|------|---------|-------------|
| 80 | HTTP | Public HTTP traffic |
| 443 | HTTPS | Public HTTPS traffic |
| 81 | Admin UI | Management interface |

## Troubleshooting

### Cannot access Admin UI
```bash
# Check if container is running
docker ps | grep nginx-proxy-manager

# Check logs
docker compose logs nginx-proxy-manager

# Restart
docker compose restart
```

### 502 Bad Gateway
- Backend container tidak running
- Salah container name atau IP
- Salah port
- Container tidak di network yang sama

```bash
# Check backend container
docker ps

# Check network
docker network inspect npm_network

# Connect container to network
docker network connect npm_network your-container
```

### SSL Certificate Error
- DNS belum propagate (tunggu 1-24 jam)
- Port 80/443 tidak bisa diakses dari internet
- Firewall blocking

```bash
# Check DNS
dig your-domain.com

# Check firewall
sudo ufw status
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

## Security Tips

1. **Ganti password default** setelah first login
2. **Enable 2FA** di user settings (recommended)
3. **Gunakan strong passwords**
4. **Restrict access** ke port 81 (admin UI) via firewall jika perlu
5. **Always enable SSL** untuk production
6. **Enable "Force SSL"** untuk redirect HTTP ke HTTPS
7. **Block Common Exploits** saat setup proxy host

## Backup & Restore

### Backup
```bash
# Backup NPM data
docker run --rm \
  -v npm_data:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/npm-backup-$(date +%Y%m%d).tar.gz /data

# Backup SSL certificates
docker run --rm \
  -v npm_letsencrypt:/letsencrypt \
  -v $(pwd):/backup \
  alpine tar czf /backup/npm-ssl-$(date +%Y%m%d).tar.gz /letsencrypt
```

### Restore
```bash
# Stop NPM first
docker compose down

# Restore data
docker run --rm \
  -v npm_data:/data \
  -v $(pwd):/backup \
  alpine tar xzf /backup/npm-backup-YYYYMMDD.tar.gz -C /

# Restore SSL
docker run --rm \
  -v npm_letsencrypt:/letsencrypt \
  -v $(pwd):/backup \
  alpine tar xzf /backup/npm-ssl-YYYYMMDD.tar.gz -C /

# Start NPM
docker compose up -d
```

## Resources

- Official Documentation: https://nginxproxymanager.com
- GitHub: https://github.com/NginxProxyManager/nginx-proxy-manager
- Let's Encrypt: https://letsencrypt.org

## Support

Untuk pertanyaan atau issue:
1. Check [QUICKSTART.md](QUICKSTART.md) untuk quick guide
2. Check [SUBDOMAIN-SETUP.md](SUBDOMAIN-SETUP.md) untuk setup subdomain
3. Check troubleshooting section di atas
4. Check logs: `docker compose logs nginx-proxy-manager`
