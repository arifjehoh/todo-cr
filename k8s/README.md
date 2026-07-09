# Kubernetes Deployment Guide

This directory contains Kubernetes manifests for deploying the TODO API with PostgreSQL.

## Prerequisites

- Kubernetes cluster (minikube, kind, or k3s for local development)
- kubectl configured
- Docker for building the API image

## Quick Start

### 1. Build the Docker Image

```bash
# From the project root directory
docker build -t todo-api:latest .
```

For minikube:
```bash
eval $(minikube docker-env)
docker build -t todo-api:latest .
```

### 2. Deploy PostgreSQL

```bash
kubectl apply -f k8s/postgres-configmap.yaml
kubectl apply -f k8s/postgres-secret.yaml
kubectl apply -f k8s/postgres-pvc.yaml
kubectl apply -f k8s/postgres-deployment.yaml
kubectl apply -f k8s/postgres-service.yaml
```

Wait for PostgreSQL to be ready:
```bash
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s
```

### 3. Deploy the API

```bash
kubectl apply -f k8s/api-configmap.yaml
kubectl apply -f k8s/api-secret.yaml
kubectl apply -f k8s/api-deployment.yaml
kubectl apply -f k8s/api-service.yaml
```

Wait for the API to be ready:
```bash
kubectl wait --for=condition=ready pod -l app=todo-api --timeout=120s
```

### 4. Access the API

For minikube:
```bash
minikube service todo-api-service --url
```

For other local clusters:
```bash
# The service is exposed on NodePort 30080
curl http://localhost:30080/health
```

## Deploy Everything at Once

```bash
kubectl apply -f k8s/
```

## Testing the API

### Health Check
```bash
curl http://localhost:30080/health
```

### Create a TODO
```bash
curl -X POST http://localhost:30080/todos \
  -H "Content-Type: application/json" \
  -d '{
    "title": "Test TODO",
    "description": "This is a test",
    "completed": false
  }'
```

### Get All TODOs
```bash
curl http://localhost:30080/todos
```

### Get Single TODO
```bash
curl http://localhost:30080/todos/1
```

## Viewing Logs

```bash
# API logs
kubectl logs -l app=todo-api -f

# PostgreSQL logs
kubectl logs -l app=postgres -f
```

## Monitoring

```bash
# Check deployments
kubectl get deployments

# Check pods
kubectl get pods

# Check services
kubectl get services

# Describe API pod
kubectl describe pod -l app=todo-api

# Describe PostgreSQL pod
kubectl describe pod -l app=postgres
```

## Cleanup

```bash
kubectl delete -f k8s/
```

Or delete individually:
```bash
kubectl delete service todo-api-service postgres-service
kubectl delete deployment todo-api postgres
kubectl delete configmap api-config postgres-config
kubectl delete secret api-secret postgres-secret
kubectl delete pvc postgres-pvc
```

## Customization

### Change Database Password

Edit `k8s/postgres-secret.yaml` and `k8s/api-secret.yaml` to change the password.

### Scale API Replicas

```bash
kubectl scale deployment todo-api --replicas=3
```

Or edit `k8s/api-deployment.yaml` and change the `replicas` field.

### Change Service Port

Edit `k8s/api-service.yaml` and modify the `nodePort` value (must be between 30000-32767).

## Troubleshooting

### Pod not starting
```bash
kubectl describe pod -l app=todo-api
kubectl logs -l app=todo-api
```

### Database connection issues
```bash
# Check if PostgreSQL is running
kubectl get pods -l app=postgres

# Check PostgreSQL logs
kubectl logs -l app=postgres

# Test database connection from API pod
kubectl exec -it deployment/todo-api -- sh
# Inside the pod:
# apt-get update && apt-get install -y postgresql-client
# psql -h postgres-service -U todouser -d todos_db
```

### API not responding
```bash
# Port forward to access directly
kubectl port-forward service/todo-api-service 8000:8000

# Test locally
curl http://localhost:8000/health
```
