# Testing Guide

## Quick Reference

```bash
# Test local development (port 8000)
make test

# Test Kubernetes deployment (port 30080)
make test-k8s

# Or set custom URL
API_URL=http://localhost:3000 make test
```

## Local Testing (Default)

When running `make test`, it defaults to testing **local development** on port 8000:

```bash
# Start local services
make up

# Run tests
make test
```

Expected output:
```
Testing API at: http://localhost:8000
✓ Health check passed
✓ All tests passed!
```

## Kubernetes Testing

When running `make test-k8s`, it tests the **Kubernetes deployment** on port 30080:

```bash
# Deploy to K8s
make deploy

# Run tests
make test-k8s
```

Expected output:
```
Testing API at: http://localhost:30080
✓ Health check passed
✓ All tests passed!
```

## Custom URL

You can test any deployment by setting API_URL:

```bash
# Test different port
API_URL=http://localhost:3000 make test

# Test remote server
API_URL=https://api.example.com make test

# Or export it
export API_URL=http://localhost:9000
make test
```

## Troubleshooting

### "Connection refused" on port 8000
```bash
# Check if API is running
curl http://localhost:8000/health

# Start local services
make up

# Or run API directly
make run-local
```

### "Connection refused" on port 30080
```bash
# Check if K8s is deployed
kubectl get pods

# Deploy to K8s
make deploy

# Check service
kubectl get service todo-api-service
```

### Wrong port being tested
```bash
# Explicitly set the URL
API_URL=http://localhost:8000 make test

# Or use the right target
make test        # Local (8000)
make test-k8s    # K8s (30080)
```

## Test Workflow

### Development Workflow
```bash
1. make dev          # Setup and start local
2. make test         # Test local (port 8000)
3. # Make changes
4. make test         # Test again
```

### Production Workflow
```bash
1. make prod         # Build, deploy, test K8s
2. make test-k8s     # Test K8s (port 30080)
```

## What Tests Run

The test script performs:
1. ✅ Root endpoint (GET /)
2. ✅ Health check (GET /health)
3. ✅ Get all TODOs (GET /todos) - initial
4. ✅ Create TODO #1 (POST /todos)
5. ✅ Create TODO #2 (POST /todos)
6. ✅ Create TODO #3 (POST /todos)
7. ✅ Get all TODOs (GET /todos) - with data
8. ✅ Get single TODO (GET /todos/:id)
9. ✅ Get non-existent TODO (404 test)

All tests include JSON validation and response checking.
