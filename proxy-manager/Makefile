.PHONY: help up down down-clean restart logs clean prune reset

help:
	@echo "Nginx Proxy Manager - Makefile Commands"
	@echo "========================================"
	@echo "  make up         - Start Nginx Proxy Manager"
	@echo "  make down       - Stop containers (keep volumes)"
	@echo "  make down-clean - Stop and remove EVERYTHING (volumes, images, cache)"
	@echo "  make restart    - Restart services"
	@echo "  make logs       - View logs"
	@echo "  make clean      - Same as down-clean (with confirmation)"
	@echo "  make prune      - Remove all unused Docker data"
	@echo "  make reset      - Factory reset - Remove EVERYTHING like fresh Docker install"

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
	@echo "Stopping containers (keeping volumes)..."
	docker compose down
	@echo "✓ Containers stopped. Volumes preserved."

down-clean:
	@echo "=================================="
	@echo "DEEP CLEAN - This will remove:"
	@echo "  - All containers"
	@echo "  - All volumes (data will be lost!)"
	@echo "  - NPM images"
	@echo "  - Build cache"
	@echo "  - Orphan containers"
	@echo "=================================="
	@echo ""
	@echo "Stopping and removing containers..."
	docker compose down -v --remove-orphans
	@echo ""
	@echo "Removing NPM images..."
	docker rmi jc21/nginx-proxy-manager:latest 2>/dev/null || true
	@echo ""
	@echo "Pruning build cache..."
	docker builder prune -f
	@echo ""
	@echo "Removing unused volumes..."
	docker volume prune -f
	@echo ""
	@echo "✓ Deep clean completed!"
	@echo ""
	@echo "To start fresh: make up"

restart:
	docker compose restart

logs:
	docker compose logs -f nginx-proxy-manager

clean:
	@echo "WARNING: This will remove ALL data (containers, volumes, images, cache)!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		$(MAKE) down-clean; \
	else \
		echo "Cancelled."; \
	fi

prune:
	@echo "WARNING: This will remove ALL unused Docker data system-wide!"
	@read -p "Are you sure? [y/N] " -n 1 -r; \
	echo; \
	if [[ $$REPLY =~ ^[Yy]$$ ]]; then \
		docker system prune -a --volumes -f; \
		echo "✓ System pruned!"; \
	else \
		echo "Cancelled."; \
	fi

reset:
	@echo "=========================================="
	@echo "🔥 FACTORY RESET - EXTREME WARNING! 🔥"
	@echo "=========================================="
	@echo ""
	@echo "This will COMPLETELY CLEAN Docker like fresh install:"
	@echo "  🗑️  Stop ALL running containers (not just NPM)"
	@echo "  🗑️  Remove ALL containers"
	@echo "  🗑️  Remove ALL images"
	@echo "  🗑️  Remove ALL volumes"
	@echo "  🗑️  Remove ALL networks"
	@echo "  🗑️  Remove ALL build cache"
	@echo "  🗑️  Remove ALL Docker data"
	@echo ""
	@echo "⚠️  YOU WILL LOSE ALL DATA FROM ALL DOCKER PROJECTS!"
	@echo ""
	@read -p "Type 'reset' to confirm: " input; \
	if [ "$$input" = "reset" ]; then \
		echo ""; \
		echo "Step 1: Stopping all containers..."; \
		docker stop $$(docker ps -aq) 2>/dev/null || true; \
		echo "✓ All containers stopped"; \
		echo ""; \
		echo "Step 2: Removing all containers..."; \
		docker rm -f $$(docker ps -aq) 2>/dev/null || true; \
		echo "✓ All containers removed"; \
		echo ""; \
		echo "Step 3: Removing all images..."; \
		docker rmi -f $$(docker images -aq) 2>/dev/null || true; \
		echo "✓ All images removed"; \
		echo ""; \
		echo "Step 4: Removing all volumes..."; \
		docker volume rm $$(docker volume ls -q) 2>/dev/null || true; \
		echo "✓ All volumes removed"; \
		echo ""; \
		echo "Step 5: Removing all networks..."; \
		docker network prune -f; \
		echo "✓ All custom networks removed"; \
		echo ""; \
		echo "Step 6: Removing all build cache..."; \
		docker builder prune -af; \
		echo "✓ All build cache removed"; \
		echo ""; \
		echo "Step 7: System prune..."; \
		docker system prune -af --volumes; \
		echo "✓ System cleaned"; \
		echo ""; \
		echo "========================================"; \
		echo "✅ FACTORY RESET COMPLETED!"; \
		echo "========================================"; \
		echo ""; \
		echo "Docker is now like freshly installed."; \
		echo "To start NPM: make up"; \
	else \
		echo "Reset cancelled. No changes made."; \
	fi
