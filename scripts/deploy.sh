#!/bin/bash

set -e

echo "==================================="
echo "TODO API Kubernetes Deployment"
echo "==================================="
echo ""

# Check if kubectl is available
if ! command -v kubectl &>/dev/null; then
  echo "Error: kubectl is not installed or not in PATH"
  exit 1
fi

# Check if kind is available
if ! command -v kind &>/dev/null; then
  echo "Error: kind is not installed or not in PATH"
  echo "Install with: brew install kind (macOS) or see https://kind.sigs.k8s.io"
  exit 1
fi

# Check if podman is available
if ! command -v podman &>/dev/null; then
  echo "Error: podman is not installed or not in PATH"
  echo "Install with: brew install podman (macOS) or see https://podman.io"
  exit 1
fi

# Check if KinD cluster exists
if ! kind get clusters | grep -q "^todo-api$"; then
  echo "KinD cluster 'todo-api' not found. Creating..."
  kind create cluster --config kind-config.yaml
  echo "✓ KinD cluster created"
else
  echo "Using existing KinD cluster 'todo-api'"
fi
echo ""

# Build image with Podman
echo "Step 1: Building image with Podman..."
podman build -t todo-api:latest .
echo "✓ Image built successfully"
echo ""

# Load image into KinD
echo "Step 2: Loading image into KinD cluster..."
# Podman tags images with localhost/ prefix, need to handle this for KinD
echo "Saving image to tarball..."
podman save todo-api:latest -o /tmp/todo-api.tar
echo "Loading image into KinD..."
kind load image-archive /tmp/todo-api.tar --name todo-api
rm /tmp/todo-api.tar
echo "✓ Image loaded into KinD"
echo ""

# Deploy PostgreSQL
echo "Step 3: Deploying PostgreSQL..."
kubectl apply -f k8s/postgres-configmap.yaml
kubectl apply -f k8s/postgres-secret.yaml
kubectl apply -f k8s/postgres-pvc.yaml
kubectl apply -f k8s/postgres-deployment.yaml
kubectl apply -f k8s/postgres-service.yaml
echo "✓ PostgreSQL manifests applied"
echo ""

echo "Waiting for PostgreSQL to be ready..."
kubectl wait --for=condition=ready pod -l app=postgres --timeout=120s
echo "✓ PostgreSQL is ready"
echo ""

# Deploy API
echo "Step 4: Deploying TODO API..."
kubectl apply -f k8s/api-configmap.yaml
kubectl apply -f k8s/api-secret.yaml
kubectl apply -f k8s/api-deployment.yaml
kubectl apply -f k8s/api-service.yaml
echo "✓ API manifests applied"
echo ""

echo "Waiting for API to be ready..."
kubectl wait --for=condition=ready pod -l app=todo-api --timeout=120s
echo "✓ API is ready"
echo ""

# Display status
echo "==================================="
echo "Deployment Summary"
echo "==================================="
kubectl get pods
echo ""
kubectl get services
echo ""

# Show access information
echo "==================================="
echo "Access Information"
echo "==================================="
echo "API is available at: http://localhost:30080"
echo ""
echo "Test the API:"
echo "  curl http://localhost:30080/health"
echo "  curl http://localhost:30080/todos"
echo ""
echo "Or run the test script:"
echo "  ./scripts/test-api.sh"
echo ""
echo "View logs:"
echo "  kubectl logs -l app=todo-api -f"
echo ""
echo "Deployment complete! ✓"
