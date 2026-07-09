# Quick Start Guide

Get the TODO API running in 5 minutes!

## Prerequisites

Install these tools:

```bash
# macOS
brew install python@3.11 podman kind kubectl

# Linux
# Install podman: https://podman.io/getting-started/installation
# Install kind: https://kind.sigs.k8s.io/docs/user/quick-start/
# Install kubectl: https://kubernetes.io/docs/tasks/tools/
```

## Option 1: Local Development (Podman Compose)

**Fastest way to get started:**

```bash
# 1. Setup everything
make dev

# 2. Access the API
curl http://localhost:8000/health
open http://localhost:8000/docs
```

That's it! The API is running with PostgreSQL.

### What just happened?
- Created Python virtual environment
- Installed dependencies
- Started PostgreSQL container
- Started API container
- Both services are talking to each other

### Useful commands:
```bash
make logs      # View logs
make test      # Run tests
make down      # Stop services
make up        # Start services again
```

## Option 2: Kubernetes (KinD)

**For learning Kubernetes:**

```bash
# 1. Deploy everything
make prod

# 2. Access the API
curl http://localhost:30080/health
```

### What just happened?
- Created KinD cluster
- Built container image
- Deployed PostgreSQL to K8s
- Deployed API to K8s (2 replicas)
- Exposed API on port 30080

### Useful commands:
```bash
make k8s-status    # Check status
make k8s-logs      # View API logs
make test-k8s      # Run tests
make k8s-clean     # Clean up
```

## All Available Commands

```bash
make help          # Show all commands

# Local Development
make setup         # Setup venv and dependencies
make up            # Start services (podman compose)
make down          # Stop services
make logs          # View logs
make run-local     # Run API locally
make test          # Run tests

# Kubernetes
make k8s-cluster   # Create KinD cluster
make deploy        # Deploy to K8s
make k8s-status    # Check status
make k8s-logs      # View logs
make test-k8s      # Run tests
make k8s-clean     # Clean up

# Development
make dev           # Setup + start local
make prod          # Build + deploy + test
make clean         # Clean local
make clean-all     # Clean everything
```

## Testing the API

### Local (port 8000)
```bash
# Health check
curl http://localhost:8000/health

# Create TODO
curl -X POST http://localhost:8000/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn Kubernetes", "completed": false}'

# Get all TODOs
curl http://localhost:8000/todos

# Get TODO by ID
curl http://localhost:8000/todos/1

# Run test suite
make test
```

### Kubernetes (port 30080)
```bash
# Health check
curl http://localhost:30080/health

# Create TODO
curl -X POST http://localhost:30080/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Learn Kubernetes", "completed": false}'

# Get all TODOs
curl http://localhost:30080/todos

# Run test suite
make test-k8s
```

## Interactive Documentation

- **Local:** http://localhost:8000/docs
- **Kubernetes:** http://localhost:30080/docs

## Troubleshooting

### Local Development

**Services won't start:**
```bash
# Check podman
podman ps
podman version

# Restart
make down
make up
```

**Port already in use:**
```bash
lsof -i :8000
make down
```

### Kubernetes

**Pods not starting:**
```bash
make k8s-status
kubectl describe pod -l app=todo-api
```

**Can't connect:**
```bash
kubectl get services
kubectl port-forward service/todo-api-service 8000:8000
```

**Start fresh:**
```bash
make clean-all
make prod
```

## Next Steps

1. ✅ Read the full README.md
2. ✅ Explore the code in `app/`
3. ✅ Check K8s manifests in `k8s/`
4. ✅ Try scaling: `kubectl scale deployment todo-api --replicas=3`
5. ✅ View logs: `make k8s-logs`

Happy coding! 🚀
