.PHONY: help up down restart logs backup restore clean health db-shell redis-cli

help:
	@echo "Available commands:"
	@echo "  make up         - Start all services"
	@echo "  make down       - Stop all services"
	@echo "  make restart    - Restart services"
	@echo "  make logs       - View logs"
	@echo "  make backup     - Backup data, database, and Redis"
	@echo "  make restore    - Restore from backup"
	@echo "  make clean      - Remove containers and volumes (WARNING: data loss)"
	@echo "  make health     - Check service health"
	@echo "  make update     - Update to latest version"
	@echo "  make db-shell   - Access PostgreSQL shell"
	@echo "  make redis-cli  - Access Redis CLI"
	@echo "  make db-backup  - Backup PostgreSQL database only"
	@echo "  make redis-info - Show Redis information"

up:
	docker compose up -d
	@echo "All services are starting..."
	@echo ""
	@echo "Services:"
	@echo "  Nginx Proxy Manager: http://localhost:81 (admin@example.com / changeme)"
	@echo "  pgAdmin:             http://localhost:5050"
	@echo "  Redis Commander:     http://localhost:8081"
	@echo ""
	@echo "Database connections:"
	@echo "  PostgreSQL: postgresql://npm:password@localhost:5432/npm"
	@echo "  Redis:      redis://:password@localhost:6379/0"

down:
	docker compose down

restart:
	docker compose restart

logs:
	docker compose logs -f

backup:
	@mkdir -p backups
	@echo "Backing up NPM data..."
	docker run --rm \
		-v npm_data:/data \
		-v $(PWD)/backups:/backup \
		alpine tar czf /backup/npm-data-$$(date +%Y%m%d-%H%M%S).tar.gz /data
	@echo "Backing up SSL certificates..."
	docker run --rm \
		-v npm_letsencrypt:/letsencrypt \
		-v $(PWD)/backups:/backup \
		alpine tar czf /backup/npm-ssl-$$(date +%Y%m%d-%H%M%S).tar.gz /letsencrypt
	@echo "Backing up PostgreSQL database..."
	docker exec npm-postgres pg_dump -U npm npm | gzip > backups/postgres-$$(date +%Y%m%d-%H%M%S).sql.gz
	@echo "Backing up Redis data..."
	docker exec npm-redis redis-cli -a $${REDIS_PASSWORD:-changeme} SAVE
	docker run --rm \
		-v redis_data:/data \
		-v $(PWD)/backups:/backup \
		alpine tar czf /backup/redis-$$(date +%Y%m%d-%H%M%S).tar.gz /data
	@echo "Backup completed in ./backups/"

restore:
	@echo "Available backups:"
	@ls -lh backups/npm-data-*.tar.gz 2>/dev/null || echo "No data backups found"
	@ls -lh backups/npm-ssl-*.tar.gz 2>/dev/null || echo "No SSL backups found"
	@echo ""
	@echo "To restore, run:"
	@echo "  docker run --rm -v npm_data:/data -v \$$(PWD)/backups:/backup alpine tar xzf /backup/npm-data-YYYYMMDD-HHMMSS.tar.gz -C /"
	@echo "  docker run --rm -v npm_letsencrypt:/letsencrypt -v \$$(PWD)/backups:/backup alpine tar xzf /backup/npm-ssl-YYYYMMDD-HHMMSS.tar.gz -C /"

clean:
	@echo "WARNING: This will remove all data!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker compose down -v; \
		echo "Cleaned up!"; \
	fi

health:
	@echo "Service Status:"
	@docker compose ps
	@echo ""
	@echo "Health Check:"
	@docker inspect --format='{{.State.Health.Status}}' nginx-proxy-manager 2>/dev/null || echo "Health check not available"

update:
	docker compose pull
	docker compose up -d
	@echo "Updated to latest version!"

db-shell:
	@echo "Accessing PostgreSQL shell..."
	docker exec -it npm-postgres psql -U npm -d npm

redis-cli:
	@echo "Accessing Redis CLI..."
	@echo "Password: check your .env file (REDIS_PASSWORD)"
	docker exec -it npm-redis redis-cli -a $${REDIS_PASSWORD:-changeme}

db-backup:
	@mkdir -p backups
	@echo "Backing up PostgreSQL database..."
	docker exec npm-postgres pg_dump -U npm npm | gzip > backups/postgres-$$(date +%Y%m%d-%H%M%S).sql.gz
	@echo "Backup completed: backups/postgres-$$(date +%Y%m%d-%H%M%S).sql.gz"

redis-info:
	@echo "Redis Information:"
	@echo "=================="
	docker exec npm-redis redis-cli -a $${REDIS_PASSWORD:-changeme} INFO server | grep -E "redis_version|uptime_in_days"
	@echo ""
	@echo "Memory Usage:"
	docker exec npm-redis redis-cli -a $${REDIS_PASSWORD:-changeme} INFO memory | grep -E "used_memory_human|maxmemory_human"
	@echo ""
	@echo "Connected Clients:"
	docker exec npm-redis redis-cli -a $${REDIS_PASSWORD:-changeme} INFO clients | grep connected_clients
	@echo ""
	@echo "Stats:"
	docker exec npm-redis redis-cli -a $${REDIS_PASSWORD:-changeme} INFO stats | grep -E "total_commands_processed|keyspace"
