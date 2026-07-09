#!/bin/bash

set -e

echo "==================================="
echo "Cleaning up TODO API Deployment"
echo "==================================="
echo ""

# Check if kubectl is available
if ! command -v kubectl &> /dev/null; then
    echo "Error: kubectl is not installed or not in PATH"
    exit 1
fi

echo "Deleting API resources..."
kubectl delete -f k8s/api-service.yaml --ignore-not-found=true
kubectl delete -f k8s/api-deployment.yaml --ignore-not-found=true
kubectl delete -f k8s/api-secret.yaml --ignore-not-found=true
kubectl delete -f k8s/api-configmap.yaml --ignore-not-found=true
echo "✓ API resources deleted"
echo ""

echo "Deleting PostgreSQL resources..."
kubectl delete -f k8s/postgres-service.yaml --ignore-not-found=true
kubectl delete -f k8s/postgres-deployment.yaml --ignore-not-found=true
kubectl delete -f k8s/postgres-pvc.yaml --ignore-not-found=true
kubectl delete -f k8s/postgres-secret.yaml --ignore-not-found=true
kubectl delete -f k8s/postgres-configmap.yaml --ignore-not-found=true
echo "✓ PostgreSQL resources deleted"
echo ""

echo "Cleanup complete! ✓"
