.PHONY: help setup clean build up down logs test deploy k8s-deploy k8s-clean run-local install

# Default target
.DEFAULT_GOAL := help

# Colors for output
BLUE := \033[0;34m
GREEN := \033[0;32m
YELLOW := \033[1;33m
NC := \033[0m # No Color

help: ## Show this help message
	@echo "$(BLUE)TODO API - Available Commands$(NC)"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "  $(GREEN)%-20s$(NC) %s\n", $$1, $$2}'
	@echo ""

# Local Development
setup: ## Setup local development environment (venv + dependencies)
	@./scripts/setup-local.sh

install: ## Install Python dependencies in venv
	@if [ ! -d "venv" ]; then \
		echo "Creating virtual environment with Python 3.12..."; \
		python3.12 -m venv venv; \
	fi
	@. venv/bin/activate && pip install -r requirements.txt
	@echo "$(GREEN)✓ Dependencies installed$(NC)"

run-local: ## Run API locally (requires setup first)
	@. venv/bin/activate && uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

clean-local: ## Clean up local development environment
	@./scripts/cleanup-local.sh

# Podman Compose
up: ## Start services with podman compose
	@echo "$(BLUE)Starting services with podman compose...$(NC)"
	@podman compose up -d
	@echo "$(GREEN)✓ Services started$(NC)"
	@echo "API: http://localhost:8000"
	@echo "Docs: http://localhost:8000/docs"

down: ## Stop services with podman compose
	@echo "$(BLUE)Stopping services...$(NC)"
	@podman compose down
	@echo "$(GREEN)✓ Services stopped$(NC)"

logs: ## Show logs from podman compose services
	@podman compose logs -f

restart: down up ## Restart all services

# Container Image Management
build: ## Build container image with podman
	@./scripts/build-image.sh

push: ## Push image to registry (set REGISTRY variable)
	@if [ -z "$(REGISTRY)" ]; then \
		echo "$(YELLOW)Error: REGISTRY not set. Usage: make push REGISTRY=your-registry.io/username$(NC)"; \
		exit 1; \
	fi
	@podman tag todo-api:latest $(REGISTRY)/todo-api:latest
	@podman push $(REGISTRY)/todo-api:latest
	@echo "$(GREEN)✓ Image pushed to $(REGISTRY)/todo-api:latest$(NC)"

# Kubernetes (KinD)
k8s-cluster: ## Create KinD cluster
	@if ! kind get clusters | grep -q "^todo-api$$"; then \
		echo "$(BLUE)Creating KinD cluster...$(NC)"; \
		kind create cluster --config kind-config.yaml; \
		echo "$(GREEN)✓ KinD cluster created$(NC)"; \
	else \
		echo "$(GREEN)✓ KinD cluster already exists$(NC)"; \
	fi

k8s-cluster-delete: ## Delete KinD cluster
	@if kind get clusters | grep -q "^todo-api$$"; then \
		echo "$(BLUE)Deleting KinD cluster...$(NC)"; \
		kind delete cluster --name todo-api; \
		echo "$(GREEN)✓ KinD cluster deleted$(NC)"; \
	else \
		echo "$(YELLOW)KinD cluster does not exist$(NC)"; \
	fi

deploy: k8s-cluster ## Deploy to Kubernetes (creates cluster if needed)
	@./scripts/deploy.sh

k8s-deploy: deploy ## Alias for deploy

k8s-clean: ## Clean up Kubernetes resources
	@./scripts/cleanup.sh

k8s-status: ## Show Kubernetes resources status
	@echo "$(BLUE)Pods:$(NC)"
	@kubectl get pods
	@echo ""
	@echo "$(BLUE)Services:$(NC)"
	@kubectl get services
	@echo ""
	@echo "$(BLUE)Deployments:$(NC)"
	@kubectl get deployments

k8s-logs: ## Show API logs from Kubernetes
	@kubectl logs -l app=todo-api -f

k8s-logs-db: ## Show PostgreSQL logs from Kubernetes
	@kubectl logs -l app=postgres -f

k8s-shell: ## Shell into API pod
	@kubectl exec -it deployment/todo-api -- sh

# Testing
test: ## Run API tests
	@export API_URL=${API_URL:-http://localhost:8000} && ./scripts/test-api.sh

test-k8s: ## Run API tests against Kubernetes deployment
	@export API_URL=http://localhost:30080 && ./scripts/test-api.sh

# Development Tools
format: ## Format Python code with black
	@if [ -d "venv" ]; then \
		. venv/bin/activate && pip install black && black app/; \
	else \
		pip install black && black app/; \
	fi
	@echo "$(GREEN)✓ Code formatted$(NC)"

lint: ## Lint Python code with ruff
	@if [ -d "venv" ]; then \
		. venv/bin/activate && pip install ruff && ruff check app/; \
	else \
		pip install ruff && ruff check app/; \
	fi

type-check: ## Type check with mypy
	@if [ -d "venv" ]; then \
		. venv/bin/activate && pip install mypy && mypy app/; \
	else \
		pip install mypy && mypy app/; \
	fi

# Database
db-shell: ## Connect to PostgreSQL (local)
	@podman exec -it todo-postgres psql -U todouser -d todos_db

db-shell-k8s: ## Connect to PostgreSQL (Kubernetes)
	@kubectl exec -it deployment/postgres -- psql -U todouser -d todos_db

# Cleanup
clean: down clean-local ## Clean everything (local + compose)

clean-all: clean k8s-clean k8s-cluster-delete ## Clean everything including KinD cluster
	@echo "$(GREEN)✓ All resources cleaned$(NC)"

# Development Workflow Shortcuts
dev: setup up ## Setup and start development environment
	@echo ""
	@echo "$(GREEN)✓ Development environment ready!$(NC)"
	@echo ""
	@echo "API: http://localhost:8000"
	@echo "Docs: http://localhost:8000/docs"

prod: build deploy test-k8s ## Build, deploy to K8s, and test
	@echo ""
	@echo "$(GREEN)✓ Deployment complete!$(NC)"
	@echo ""
	@echo "API: http://localhost:30080"
	@echo "Test: make test-k8s"
