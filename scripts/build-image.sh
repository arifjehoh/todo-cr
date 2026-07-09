#!/bin/bash

set -e

IMAGE_NAME="${1:-todo-api:latest}"

echo "==================================="
echo "Building Container Image with Podman"
echo "==================================="
echo ""
echo "Image: $IMAGE_NAME"
echo ""

if ! command -v podman &> /dev/null; then
    echo "Error: podman is not installed or not in PATH"
    echo "Install with: brew install podman (macOS)"
    exit 1
fi

echo "Building image..."
podman build -t "$IMAGE_NAME" .
echo "✓ Image built successfully"
echo ""

echo "Image details:"
podman images | grep -E "REPOSITORY|todo-api"
echo ""

echo "To run locally:"
echo "  podman compose up"
echo ""
echo "To load into KinD:"
echo "  kind load docker-image $IMAGE_NAME --name todo-api"
