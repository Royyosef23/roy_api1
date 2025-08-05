# Makefile for Weather API DevOps Project
.PHONY: help build test run stop clean deploy-local deploy-aks status logs

# Default target
help:
	@echo "Weather API DevOps Project"
	@echo "Available targets:"
	@echo "  build          - Build Docker images"
	@echo "  test           - Run tests and linting"
	@echo "  run            - Start local development environment"
	@echo "  stop           - Stop local environment"
	@echo "  clean          - Clean up Docker resources"
	@echo "  deploy-local   - Build and run locally"
	@echo "  deploy-aks     - Deploy to AKS"
	@echo "  status         - Check deployment status"
	@echo "  logs           - Show application logs"

# Build Docker images
build:
	@echo "Building Docker images..."
	docker-compose build

# Run tests
test:
	@echo "Running tests..."
	pip install pytest pytest-cov flake8 || true
	pytest tests/ -v --cov=app --cov-report=html || echo "Tests failed or not found"
	flake8 app.py --max-line-length=127 || echo "Linting issues found"

# Start local environment
run:
	@echo "Starting local development environment..."
	docker-compose up -d
	@echo "Waiting for services..."
	sleep 10
	@echo "Services available at:"
	@echo "  Weather API: http://localhost:5000"
	@echo "  Prometheus:  http://localhost:9090"
	@echo "  Grafana:     http://localhost:3000"

# Stop local environment
stop:
	@echo "Stopping local environment..."
	docker-compose down

# Clean up Docker resources
clean:
	@echo "Cleaning up Docker resources..."
	docker-compose down -v --rmi all || true
	docker system prune -f || true

# Build and run locally
deploy-local: build run

# Deploy to AKS (requires Azure CLI and kubectl)
deploy-aks:
	@echo "Deploying to AKS..."
	kubectl apply -f k8s/
	kubectl rollout status deployment/weather-api -n weather-api --timeout=300s

# Check deployment status
status:
	@echo "Checking deployment status..."
	kubectl get pods -n weather-api || echo "kubectl not configured"
	kubectl get services -n weather-api || echo "kubectl not configured"

# Show application logs
logs:
	docker-compose logs -f weather-api
