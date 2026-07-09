# Copilot Instructions

## Build & Run Commands

### Local Development
```bash
make setup       # Create venv, install deps, start postgres via podman compose
make up          # Start API + PostgreSQL (podman compose)
make down        # Stop services
make run-local   # Run API directly (no container)
make logs        # View service logs
```

### Testing
```bash
make test        # Test local (port 8000)
make test-k8s    # Test Kubernetes (port 30080)

# Custom URL
API_URL=http://localhost:3000 make test
```

### Kubernetes (KinD)
```bash
make k8s-cluster        # Create KinD cluster
make deploy             # Build + deploy to K8s
make k8s-status         # Check pod/service status
make k8s-logs           # View API logs
make k8s-clean          # Delete K8s resources
make k8s-cluster-delete # Remove KinD cluster
```

### Code Quality
```bash
make format      # Black formatter
make lint        # Ruff linter
make type-check  # Mypy type checking
```

## Architecture

### Three-Layer FastAPI Application
1. **Config Layer** (`app/config.py`): Environment-based settings via pydantic-settings
2. **Database Layer** (`app/database.py`): SQLAlchemy engine, session factory, and dependency injection
3. **API Layer** (`app/main.py`): FastAPI routes with Pydantic schemas

### Database Pattern
- Tables auto-created on startup via `Base.metadata.create_all(bind=engine)`
- Session management through dependency injection: `db: Session = Depends(get_db)`
- Models in `app/models.py`, schemas in `app/schemas.py` (separation of DB and API concerns)

### Deployment Architecture
- **Local**: Podman Compose (API + PostgreSQL containers)
- **Kubernetes**: KinD with raw manifests (no Helm)
  - API: 2 replicas, NodePort 30080
  - PostgreSQL: StatefulSet with 1Gi PVC

## Key Conventions

### Python Version
- **Must use Python 3.12** for venv creation
- Python 3.14+ causes package build failures (psycopg, pydantic-core)
- Scripts enforce this: `python3.12 -m venv venv`

### Container Images
- Podman tags images with `localhost/` prefix
- K8s manifests reference: `localhost/todo-api:latest`
- ImagePullPolicy: `Never` (images pre-loaded into KinD)

### Podman Compose Usage
- All local services managed via `podman compose` (not standalone containers)
- `setup-local.sh` and `cleanup-local.sh` both use compose
- Container names: `todo-postgres`, `todo-api`

### Environment Configuration
Environment variables (local: `.env`, K8s: ConfigMap/Secret):
```
DATABASE_HOST=postgres      # "postgres" in compose, "postgres-service" in K8s
DATABASE_PORT=5432
DATABASE_NAME=todos_db
DATABASE_USER=todouser
DATABASE_PASSWORD=password
API_PORT=8000
```

### API Scope
- **Implements**: Create (POST) and Read (GET) only
- **Intentionally omitted**: Update (PUT/PATCH) and Delete per project spec
- Health endpoint at `/health` for K8s probes

### Testing Pattern
- Shell script (`scripts/test-api.sh`) with jq for JSON validation
- Tests all CRUD operations + 404 handling
- Defaults to local (8000), override with `API_URL` env var

### Makefile Targets
- Shortcuts compose underlying scripts (`./scripts/*.sh`)
- `make dev` = `setup` + `up` (one-command local start)
- `make prod` = `build` + `deploy` + `test-k8s` (full K8s flow)

### KinD Image Loading
- Images saved to tar: `podman save todo-api:latest -o /tmp/todo-api.tar`
- Loaded via: `kind load image-archive /tmp/todo-api.tar --name todo-api`
- Required because Podman's `localhost/` prefix doesn't work with `kind load docker-image`

## File Organization

```
app/               # Python application
├── config.py      # Settings (env vars)
├── database.py    # SQLAlchemy setup
├── models.py      # DB models
├── schemas.py     # Pydantic models
└── main.py        # FastAPI app + routes

k8s/               # Raw Kubernetes manifests (no Helm)
├── postgres-*     # 5 files: ConfigMap, Secret, PVC, Deployment, Service
└── api-*          # 4 files: ConfigMap, Secret, Deployment, Service

scripts/           # Shell automation
├── setup-local.sh    # Venv + compose startup
├── cleanup-local.sh  # Compose teardown
├── deploy.sh         # Build + load to KinD + kubectl apply
├── cleanup.sh        # Delete K8s resources
└── test-api.sh       # API integration tests
```
