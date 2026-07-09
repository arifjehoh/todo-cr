#!/bin/bash

set -e

echo "==================================="
echo "TODO API Local Development Setup"
echo "==================================="
echo ""

# Use Python 3.12 explicitly (3.14 has package compatibility issues)
PYTHON_CMD="python3.12"

# Check if Python 3.12 is available
if ! command -v "$PYTHON_CMD" &>/dev/null; then
  echo "Error: python3.12 is not installed"
  echo "Install with: brew install python@3.12"
  echo ""
  echo "Note: Python 3.14 is too new and many packages lack support."
  echo "Python 3.12 is recommended for stability."
  exit 1
fi

PYTHON_VERSION=$($PYTHON_CMD -c 'import sys; print(".".join(map(str, sys.version_info[:2])))')

echo "✓ Python $PYTHON_VERSION detected"
echo ""

# Create virtual environment if it doesn't exist
if [ ! -d "venv" ]; then
  echo "Creating virtual environment with $PYTHON_CMD..."
  $PYTHON_CMD -m venv venv
  echo "✓ Virtual environment created"
else
  # Check if existing venv is using correct Python version
  VENV_PYTHON=$(./venv/bin/python -c 'import sys; print(".".join(map(str, sys.version_info[:2])))' 2>/dev/null || echo "unknown")
  if [ "$VENV_PYTHON" != "3.12" ]; then
    echo "Existing venv uses Python $VENV_PYTHON, recreating with Python 3.12..."
    rm -rf venv
    $PYTHON_CMD -m venv venv
    echo "✓ Virtual environment recreated with Python 3.12"
  else
    echo "✓ Virtual environment already exists (Python 3.12)"
  fi
fi
echo ""

# Activate virtual environment
echo "Activating virtual environment..."
source venv/bin/activate
echo "✓ Virtual environment activated"
echo ""

# Install dependencies
echo "Installing dependencies..."
pip install --upgrade pip
pip install -r requirements.txt
echo "✓ Dependencies installed"
echo ""

# Check if podman is available
if ! command -v podman &>/dev/null; then
  echo "Warning: podman is not installed"
  echo "Install with: brew install podman (macOS)"
  echo ""
fi

# Start PostgreSQL with Podman Compose
echo "==================================="
echo "Starting PostgreSQL..."
echo "==================================="
if command -v podman &>/dev/null; then
  if ! podman ps | grep -q todo-postgres; then
    echo "Starting PostgreSQL container..."
    podman run -d \
      --name todo-postgres \
      -e POSTGRES_DB=todos_db \
      -e POSTGRES_USER=todouser \
      -e POSTGRES_PASSWORD=password \
      -p 5432:5432 \
      docker.io/library/postgres:15-alpine

    echo "Waiting for PostgreSQL to be ready..."
    sleep 5
    echo "✓ PostgreSQL started"
  else
    echo "✓ PostgreSQL already running"
  fi
else
  echo "Skip: podman not available"
fi
echo ""

# Create .env file if it doesn't exist
if [ ! -f ".env" ]; then
  echo "Creating .env file..."
  cat >.env <<'ENVFILE'
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=todos_db
DATABASE_USER=todouser
DATABASE_PASSWORD=password
API_PORT=8000
ENVFILE
  echo "✓ .env file created"
else
  echo "✓ .env file already exists"
fi
echo ""

echo "==================================="
echo "Setup Complete!"
echo "==================================="
echo ""
echo "To activate the virtual environment:"
echo "  source venv/bin/activate"
echo ""
echo "To start the API:"
echo "  uvicorn app.main:app --reload"
echo ""
echo "Or use the Makefile:"
echo "  make run-local"
echo ""
echo "Access the API at:"
echo "  http://localhost:8000"
echo "  http://localhost:8000/docs (Swagger UI)"
echo ""
