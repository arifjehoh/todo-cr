# TODO API - Kubernetes Learning Project

A simple TODO API built with FastAPI and PostgreSQL, deployed on local Kubernetes with KinD. This project implements **Create** and **Read** operations as part of a Kubernetes learning exercise.

## Tech Stack

- **Language:** Python 3.11+
- **Framework:** FastAPI
- **Database:** PostgreSQL 15+
- **ORM:** SQLAlchemy with psycopg2
- **Container:** Podman
- **Orchestration:** Kubernetes (KinD for local development)

## Features

- ✅ Create TODO items
- ✅ Read all TODO items
- ✅ Read single TODO by ID
- ✅ Health check endpoint
- ✅ PostgreSQL persistence
- ✅ Kubernetes deployment manifests
- ✅ Podman containerization
- ✅ KinD cluster configuration
- ✅ Makefile for automation
- ✅ Docker Compose for local development

## Prerequisites

- **Python 3.11+**
- **Podman** - `brew install podman` (macOS) or see [podman.io](https://podman.io)
- **KinD** - `brew install kind` (macOS) or see [kind.sigs.k8s.io](https://kind.sigs.k8s.io)
- **kubectl** - `brew install kubectl` (macOS)

## Project Structure

```
.
├── Makefile                   # Automation commands
├── docker-compose.yaml        # Podman Compose configuration
├── kind-config.yaml           # KinD cluster configuration
├── app/
│   ├── __init__.py
│   ├── config.py              # Environment configuration
│   ├── database.py            # Database connection and session
│   ├── models.py              # SQLAlchemy models
│   ├── schemas.py             # Pydantic schemas for validation
│   └── main.py                # FastAPI application and endpoints
├── k8s/
│   ├── postgres-*.yaml        # PostgreSQL K8s resources (5 files)
│   ├── api-*.yaml             # API K8s resources (4 files)
│   └── README.md              # Kubernetes deployment guide
├── scripts/
│   ├── deploy.sh              # Deploy to Kubernetes
│   ├── cleanup.sh             # Cleanup Kubernetes resources
│   ├── test-api.sh            # API test script
│   ├── setup-local.sh         # Setup local development
│   ├── cleanup-local.sh       # Cleanup local environment
│   └── build-image.sh         # Build container image
├── Dockerfile
├── requirements.txt
└── README.md
```

## Quick Start

### Using Makefile (Recommended)

```bash
# Setup and start local development (with podman compose)
make dev

# Or deploy to Kubernetes
make prod

# Show all available commands
make help
```

### Manual Setup

#### Option 1: Local Development with Podman Compose

```bash
# Setup environment and install dependencies
./scripts/setup-local.sh

# Start services (API + PostgreSQL)
podman compose up -d

# Test the API
curl http://localhost:8000/health
```

#### Option 2: Kubernetes Deployment with KinD

```bash
# Create KinD cluster and deploy
./scripts/deploy.sh

# Or use Makefile
make deploy

# Test the API
curl http://localhost:30080/health
```

## API Endpoints

### Root
```bash
GET /
```
Returns API information and available endpoints.

### Health Check
```bash
GET /health

Response:
{
  "status": "healthy",
  "database": "connected"
}
```

### Create TODO
```bash
POST /todos
Content-Type: application/json

{
  "title": "Buy groceries",
  "description": "Milk, eggs, bread",
  "completed": false
}

Response (201):
{
  "id": 1,
  "title": "Buy groceries",
  "description": "Milk, eggs, bread",
  "completed": false,
  "created_at": "2026-07-09T23:53:00Z"
}
```

### Get All TODOs
```bash
GET /todos

Response (200):
{
  "todos": [
    {
      "id": 1,
      "title": "Buy groceries",
      "description": "Milk, eggs, bread",
      "completed": false,
      "created_at": "2026-07-09T23:53:00Z"
    }
  ],
  "count": 1
}
```

### Get Single TODO
```bash
GET /todos/{id}

Response (200):
{
  "id": 1,
  "title": "Buy groceries",
  "description": "Milk, eggs, bread",
  "completed": false,
  "created_at": "2026-07-09T23:53:00Z"
}

Response (404):
{
  "error": "TODO not found",
  "id": 999
}
```

## Testing Examples

### Local Development (Podman Compose)
```bash
# Start services
make up

# Health check
curl http://localhost:8000/health

# Create a TODO
curl -X POST http://localhost:8000/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn Kubernetes", "description": "Deploy apps on K8s", "completed": false}'

# Get all TODOs
curl http://localhost:8000/todos

# Get specific TODO
curl http://localhost:8000/todos/1

# Run test script
make test
```

### Kubernetes (KinD)
```bash
# Deploy
make deploy

# Health check
curl http://localhost:30080/health

# Create a TODO
curl -X POST http://localhost:30080/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn Kubernetes", "description": "Deploy apps on K8s", "completed": false}'

# Get all TODOs
curl http://localhost:30080/todos

# Run test script
make test-k8s
```

## Development

### Quick Start Commands

```bash
# Show all available commands
make help

# Setup and run local development
make dev

# Build and deploy to Kubernetes
make prod

# Run tests
make test          # Local
make test-k8s      # Kubernetes

# View logs
make logs          # Local (podman compose)
make k8s-logs      # Kubernetes

# Cleanup
make clean         # Local
make k8s-clean     # Kubernetes
make clean-all     # Everything
```

### Local Development (without Kubernetes)

1. **Setup environment:**
   ```bash
   make setup
   # Or manually:
   ./scripts/setup-local.sh
   ```

2. **Start services with Podman Compose:**
   ```bash
   make up
   # Or:
   podman compose up -d
   ```

3. **Run the API:**
   ```bash
   make run-local
   # Or:
   source venv/bin/activate
   uvicorn app.main:app --reload
   ```

4. **Access the API:**
   - API: http://localhost:8000
   - Swagger UI: http://localhost:8000/docs
   - ReDoc: http://localhost:8000/redoc

### Interactive API Documentation

Once the API is running, access:
- Swagger UI: `http://localhost:8000/docs`
- ReDoc: `http://localhost:8000/redoc`

## Monitoring

```bash
# Local (Podman Compose)
make logs                    # All services
podman compose logs api      # API only
podman compose logs postgres # PostgreSQL only

# Kubernetes
make k8s-status              # Resource status
make k8s-logs                # API logs
make k8s-logs-db             # PostgreSQL logs
kubectl get pods             # Pod status
kubectl get services         # Service status
```

## Configuration

### Environment Variables

| Variable | Description | Default |
|----------|-------------|---------|
| `DATABASE_HOST` | PostgreSQL host | `localhost` |
| `DATABASE_PORT` | PostgreSQL port | `5432` |
| `DATABASE_NAME` | Database name | `todos_db` |
| `DATABASE_USER` | Database user | `todouser` |
| `DATABASE_PASSWORD` | Database password | `password` |
| `API_PORT` | API listening port | `8000` |

### Kubernetes Configuration

- **API Replicas:** 2 (configurable in `k8s/api-deployment.yaml`)
- **PostgreSQL Storage:** 1Gi PVC (configurable in `k8s/postgres-pvc.yaml`)
- **Service Type:** NodePort on 30080 (configurable in `k8s/api-service.yaml`)

## Architecture

### Local Development (Podman Compose)
```
┌─────────────────┐
│   API Client    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   API Container │ (Port 8000)
│   FastAPI       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│PostgreSQL       │ (Port 5432)
│   Container     │
└─────────────────┘
```

### Kubernetes (KinD)
```
┌─────────────────┐
│   API Client    │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  NodePort Svc   │ (Port 30080)
│ todo-api-service│
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│   API Pods      │ (2 replicas)
│   FastAPI       │
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ ClusterIP Svc   │
│ postgres-service│
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  PostgreSQL Pod │
│   + PVC (1Gi)   │
└─────────────────┘
```

## Database Schema

### Table: `todos`

| Column | Type | Constraints | Description |
|--------|------|-------------|-------------|
| `id` | INTEGER | PRIMARY KEY, AUTO | Unique identifier |
| `title` | VARCHAR(255) | NOT NULL | TODO title |
| `description` | TEXT | NULLABLE | Optional description |
| `created_at` | TIMESTAMP | DEFAULT NOW() | Creation timestamp |
| `completed` | BOOLEAN | DEFAULT FALSE | Completion status |

## Troubleshooting

### Local Development

**Port already in use:**
```bash
# Check what's using the port
lsof -i :8000
# Stop services
make down
```

**Podman issues:**
```bash
# Check podman status
podman ps
podman version

# Restart podman machine (macOS)
podman machine stop
podman machine start
```

### Kubernetes

**Pod not starting:**
```bash
make k8s-status
kubectl describe pod -l app=todo-api
kubectl logs -l app=todo-api
```

**Database connection issues:**
```bash
kubectl logs -l app=postgres
kubectl exec -it deployment/todo-api -- sh
```

**API not responding:**
```bash
kubectl port-forward service/todo-api-service 8000:8000
curl http://localhost:8000/health
```

**KinD cluster issues:**
```bash
# Recreate cluster
make k8s-cluster-delete
make k8s-cluster
```

## Learning Objectives

This project covers:
- ✅ FastAPI application structure
- ✅ SQLAlchemy ORM with PostgreSQL
- ✅ Podman containerization
- ✅ Podman Compose for local development
- ✅ KinD (Kubernetes in Docker) for local K8s
- ✅ Kubernetes Deployments and Services
- ✅ ConfigMaps and Secrets management
- ✅ PersistentVolumeClaims for stateful apps
- ✅ Health checks and probes
- ✅ Resource limits and requests
- ✅ Makefile automation
- ✅ Virtual environment management

## Future Enhancements

- [ ] Add UPDATE and DELETE operations
- [ ] Implement authentication and authorization
- [ ] Add pagination for GET /todos
- [ ] Add filtering and sorting
- [ ] Implement Ingress for external access
- [ ] Add Horizontal Pod Autoscaler
- [ ] Implement CI/CD pipeline
- [ ] Add comprehensive tests
- [ ] Add observability (Prometheus, Grafana)

## License

This is a learning project. Feel free to use and modify as needed.

## Author

Part of a Kubernetes learning project.
