# Quick Start - Nginx Proxy Manager

Panduan super cepat untuk setup Nginx Proxy Manager dalam 5 menit.

## Step 1: Install Docker (jika belum ada)

```bash
# Ubuntu/Debian
sudo apt update && sudo apt install -y docker.io docker-compose-plugin

# CentOS/RHEL
sudo yum install -y docker docker-compose-plugin

# Start Docker
sudo systemctl start docker && sudo systemctl enable docker
```

## Step 2: Start Nginx Proxy Manager

```bash
cd ~/docker-compose/proxy-manager

# Start
docker compose up -d

# Check status
docker compose ps
```

## Step 3: Login ke Admin Panel

```
URL: http://YOUR-SERVER-IP:81

Login:
Email: admin@example.com
Password: changeme
```

⚠️ Ganti password setelah login!

## Step 4: Setup Proxy Host

1. Klik **Hosts** → **Proxy Hosts** → **Add Proxy Host**
2. Fill in:
   ```
   Domain Names: app.yourdomain.com
   Scheme: http
   Forward Hostname: your-app (container name or IP)
   Forward Port: 3000 (your app port)
   ```
3. Tab **SSL**:
   - ✅ Force SSL
   - ✅ HTTP/2 Support
   - Request SSL Certificate (Let's Encrypt)
4. Click **Save**

## Done! 🎉

Your app now accessible at: `https://app.yourdomain.com` (no port needed!)

## Common Commands

```bash
# View logs
docker compose logs -f

# Restart
docker compose restart

# Stop
docker compose down

# Start
docker compose up -d
```

## Troubleshooting

**502 Bad Gateway?**
- Check if backend container is running: `docker ps`
- Check container network: `docker network ls`

**SSL Error?**
- Check DNS pointing to your server
- Wait for DNS propagation (up to 24 hours)
- Check ports 80/443 are open

**Can't access admin panel?**
- Check firewall: `sudo ufw allow 81`
- Check container: `docker ps | grep nginx-proxy-manager`

---

📖 Untuk detail lengkap, lihat [README.md](README.md)
