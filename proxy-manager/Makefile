.PHONY: help up down restart logs clean

help:
	@echo "Nginx Proxy Manager - Makefile Commands"
	@echo "========================================"
	@echo "  make up       - Start Nginx Proxy Manager"
	@echo "  make down     - Stop Nginx Proxy Manager"
	@echo "  make restart  - Restart services"
	@echo "  make logs     - View logs"
	@echo "  make clean    - Remove all containers and data (WARNING!)"

up:
	docker compose up -d
	@echo ""
	@echo "✓ Nginx Proxy Manager is starting..."
	@echo ""
	@echo "Access Admin UI: http://localhost:81"
	@echo "Default login:"
	@echo "  Email: admin@example.com"
	@echo "  Password: changeme"
	@echo ""
	@echo "IMPORTANT: Change password after first login!"

down:
	docker compose down

restart:
	docker compose restart

logs:
	docker compose logs -f nginx-proxy-manager

clean:
	@echo "WARNING: This will remove all containers and data!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker compose down -v; \
		echo "✓ Cleaned up!"; \
	fi
