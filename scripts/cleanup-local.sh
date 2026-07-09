#!/bin/bash

set -e

echo "==================================="
echo "Cleaning up Local Development"
echo "==================================="
echo ""

# Stop and remove compose services
if command -v podman &> /dev/null; then
    echo "Stopping podman compose services..."
    podman compose down 2>/dev/null || true
    
    # Also clean up any standalone containers (legacy)
    if podman ps -a | grep -q todo-postgres; then
        echo "Removing standalone PostgreSQL container..."
        podman stop todo-postgres 2>/dev/null || true
        podman rm todo-postgres 2>/dev/null || true
    fi
    
    echo "✓ Services stopped and removed"
else
    echo "Skip: podman not available"
fi
echo ""

# Option to remove venv
read -p "Remove virtual environment? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    if [ -d "venv" ]; then
        echo "Removing virtual environment..."
        rm -rf venv
        echo "✓ Virtual environment removed"
    fi
fi

echo ""
echo "Cleanup complete! ✓"
