# Architecture Overview

## System Diagram

```
┌─────────────────────────────────────────────────────────────────┐
│                          Internet                                │
└──────────────────────────┬──────────────────────────────────────┘
                           │
                           ▼
              ┌────────────────────────┐
              │  Nginx Proxy Manager   │
              │   Ports: 80, 443, 81   │
              └─────────────┬──────────┘
                            │
         ┌──────────────────┼──────────────────┐
         │                  │                  │
         ▼                  ▼                  ▼
  ┌──────────┐      ┌─────────────┐    ┌──────────┐
  │PostgreSQL│      │    Redis    │    │ Backend  │
  │   5432   │      │    6379     │    │ Services │
  └────┬─────┘      └──────┬──────┘    └──────────┘
       │                   │
       ▼                   ▼
  ┌─────────┐       ┌─────────────┐
  │ pgAdmin │       │   Redis     │
  │  5050   │       │ Commander   │
  └─────────┘       │    8081     │
                    └─────────────┘
```

## Container Communication

```
proxy-network (172.20.0.0/16)
├── nginx-proxy-manager (main proxy)
├── npm-postgres (database)
├── npm-redis (cache)
├── npm-pgadmin (PostgreSQL UI)
└── npm-redis-commander (Redis UI)
```

## Data Flow

### 1. HTTP/HTTPS Request Flow
```
Client Request
    │
    ├─→ Port 80/443 → NPM
    │                  │
    │                  ├─→ SSL Termination
    │                  ├─→ Routing Logic
    │                  ├─→ Security Checks
    │                  │
    │                  └─→ Backend Service
    │                       │
    │                       ├─→ Database Query (PostgreSQL)
    │                       └─→ Cache Check (Redis)
    │
    └─→ Response ← Backend ← NPM
```

### 2. Database Flow
```
Application
    │
    ├─→ Check Redis Cache
    │   └─→ Cache Hit? → Return Data
    │
    └─→ Cache Miss
        └─→ Query PostgreSQL
            └─→ Store in Redis Cache
                └─→ Return Data
```

## Service Dependencies

```mermaid
graph TD
    A[Nginx Proxy Manager] -->|depends on| B[PostgreSQL]
    A -->|depends on| C[Redis]
    D[pgAdmin] -->|manages| B
    E[Redis Commander] -->|manages| C
    F[Backend App] -->|connects to| B
    F -->|connects to| C
    A -->|proxies to| F
```

## Port Mapping

| Service | Internal Port | External Port | Purpose |
|---------|--------------|---------------|---------|
| NPM HTTP | 80 | 80 | Public HTTP traffic |
| NPM HTTPS | 443 | 443 | Public HTTPS traffic |
| NPM Admin | 81 | 81 | Management UI |
| PostgreSQL | 5432 | 5432 | Database connections |
| Redis | 6379 | 6379 | Cache connections |
| pgAdmin | 80 | 5050 | PostgreSQL web UI |
| Redis Commander | 8081 | 8081 | Redis web UI |

## Volume Mapping

| Volume | Mount Point | Purpose |
|--------|-------------|---------|
| npm_data | /data | NPM configuration & logs |
| npm_letsencrypt | /etc/letsencrypt | SSL certificates |
| postgres_data | /var/lib/postgresql/data | Database files |
| redis_data | /data | Redis persistence |
| pgadmin_data | /var/lib/pgadmin | pgAdmin settings |

## Network Configuration

### Subnet: 172.20.0.0/16
- Network Type: Bridge
- Driver: bridge
- Isolation: Container-to-container communication
- External Access: Via port mapping

### Container Hostnames
- `nginx-proxy-manager` or `npm-nginx-proxy-manager`
- `postgres` or `npm-postgres`
- `redis` or `npm-redis`
- `pgadmin` or `npm-pgadmin`
- `redis-commander` or `npm-redis-commander`

## Security Architecture

```
┌─────────────────────────────────────────┐
│         Security Layers                  │
├─────────────────────────────────────────┤
│ 1. TLS/SSL Encryption (Let's Encrypt)  │
│ 2. NPM Access Lists & Authentication   │
│ 3. Network Isolation (Docker Network)  │
│ 4. Database Password Protection         │
│ 5. Redis Password Authentication        │
│ 6. Admin UI Password Protection         │
└─────────────────────────────────────────┘
```

## High Availability Setup (Optional)

```
┌────────────────────────────────────────────┐
│          Load Balancer (Optional)          │
└──────────────┬─────────────────────────────┘
               │
    ┌──────────┼──────────┐
    ▼          ▼          ▼
  [NPM1]    [NPM2]    [NPM3]
    │          │          │
    └──────────┼──────────┘
               │
    ┌──────────┴──────────┐
    ▼                     ▼
[PostgreSQL Primary]  [PostgreSQL Replica]
    │
    ▼
[Redis Cluster]
```

## Backup Strategy

```
Backup Schedule
├── Hourly: Redis RDB snapshots (auto)
├── Daily: PostgreSQL incremental backups
├── Weekly: Full system backup
│   ├── npm_data volume
│   ├── npm_letsencrypt volume
│   ├── PostgreSQL dump
│   └── Redis RDB snapshot
└── Monthly: Archive to external storage
```

## Performance Optimization

### PostgreSQL Tuning
- Shared Buffers: 256MB
- Effective Cache Size: 1GB
- Max Connections: 200
- Work Memory: 2MB

### Redis Configuration
- Max Memory: 256MB
- Eviction Policy: allkeys-lru
- Persistence: AOF + RDB
- Max Memory Policy: LRU

### Nginx Configuration
- Client Max Body Size: 100MB
- Timeouts: 60s
- Buffer Sizes: Optimized
- HTTP/2: Enabled

## Monitoring Points

```
1. Health Checks
   ├── NPM: /bin/check-health (10s interval)
   ├── PostgreSQL: pg_isready (10s interval)
   └── Redis: redis-cli ping (10s interval)

2. Metrics to Monitor
   ├── Request rate (requests/sec)
   ├── Response time (ms)
   ├── Error rate (%)
   ├── Database connections (count)
   ├── Cache hit ratio (%)
   ├── Memory usage (MB)
   └── Disk usage (GB)

3. Logs
   ├── NPM Access Logs: /data/logs/
   ├── NPM Error Logs: docker logs
   ├── PostgreSQL Logs: docker logs
   └── Redis Logs: docker logs
```

## Scaling Considerations

### Horizontal Scaling
- Add multiple NPM instances behind load balancer
- Use PostgreSQL replication for read scaling
- Implement Redis Cluster for distributed caching

### Vertical Scaling
- Increase container memory limits
- Adjust PostgreSQL shared_buffers
- Increase Redis maxmemory
- Use larger VM/server

## Disaster Recovery

### Recovery Time Objective (RTO): < 1 hour
### Recovery Point Objective (RPO): < 24 hours

```
Disaster Recovery Steps
1. Stop all services
2. Restore volumes from backup
3. Restore PostgreSQL database
4. Restore Redis data (if needed)
5. Start services in order:
   a. PostgreSQL
   b. Redis
   c. NPM
   d. Management tools
6. Verify all services
7. Test proxy functionality
8. Monitor logs for errors
```
