#!/bin/bash

set -e

echo "==================================="
echo "Cleaning up Local Development"
echo "==================================="
echo ""

# Stop and remove PostgreSQL container
if command -v podman &> /dev/null; then
    if podman ps -a | grep -q todo-postgres; then
        echo "Stopping PostgreSQL container..."
        podman stop todo-postgres || true
        echo "Removing PostgreSQL container..."
        podman rm todo-postgres || true
        echo "✓ PostgreSQL container removed"
    else
        echo "✓ No PostgreSQL container found"
    fi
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
