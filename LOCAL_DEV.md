# Local Development Guide

Run the TODO API locally without Kubernetes for development and testing.

## Prerequisites

- Python 3.11+
- Podman (for PostgreSQL)
- Make (optional, for shortcuts)

## Quick Setup

```bash
# One command setup
make setup

# Or use the script directly
./scripts/setup-local.sh
```

This will:
1. Create Python virtual environment
2. Install all dependencies
3. Start PostgreSQL with Podman
4. Create .env file

## Manual Setup

### 1. Create Virtual Environment

```bash
python3 -m venv venv
source venv/bin/activate  # On Windows: venv\Scripts\activate
```

### 2. Install Dependencies

```bash
pip install --upgrade pip
pip install -r requirements.txt
```

### 3. Start PostgreSQL with Podman

```bash
podman run -d \
  --name todo-postgres \
  -e POSTGRES_DB=todos_db \
  -e POSTGRES_USER=todouser \
  -e POSTGRES_PASSWORD=password \
  -p 5432:5432 \
  docker.io/library/postgres:15-alpine
```

Verify it's running:
```bash
podman ps | grep todo-postgres
```

### 4. Configure Environment

Create `.env` file:
```bash
cat > .env << 'EOF'
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=todos_db
DATABASE_USER=todouser
DATABASE_PASSWORD=password
API_PORT=8000
EOF
```

Or export variables:
```bash
export DATABASE_HOST=localhost
export DATABASE_PORT=5432
export DATABASE_NAME=todos_db
export DATABASE_USER=todouser
export DATABASE_PASSWORD=password
export API_PORT=8000
```

### 5. Run the Application

```bash
# Make sure venv is activated
source venv/bin/activate

# Run with auto-reload
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000

# Or use Make
make run-local
```

## Using Podman Compose (Recommended)

The easiest way for local development:

```bash
# Start everything (API + PostgreSQL)
make up
# or
podman compose up -d

# View logs
make logs
# or
podman compose logs -f

# Stop everything
make down
# or
podman compose down
```

This starts:
- PostgreSQL on port 5432
- API on port 8000

No manual setup required!

## Access Points

- **API Root:** http://localhost:8000/
- **Health Check:** http://localhost:8000/health
- **Swagger UI:** http://localhost:8000/docs
- **ReDoc:** http://localhost:8000/redoc

## Test the API

### Manual Testing

```bash
# Health check
curl http://localhost:8000/health

# Create TODO
curl -X POST http://localhost:8000/todos \
  -H "Content-Type: application/json" \
  -d '{"title": "Test TODO", "description": "Testing locally", "completed": false}'

# Get all TODOs
curl http://localhost:8000/todos

# Get specific TODO
curl http://localhost:8000/todos/1
```

### Using Test Script

```bash
# Set API URL for local development
export API_URL=http://localhost:8000
./test-api.sh
```

## Database Management

### Connect to PostgreSQL

```bash
# Using Podman
podman exec -it todo-postgres psql -U todouser -d todos_db

# Or use Make
make db-shell
```

### Useful SQL Commands

```sql
-- List all TODOs
SELECT * FROM todos;

-- Count TODOs
SELECT COUNT(*) FROM todos;

-- View table structure
\d todos

-- Clear all TODOs
TRUNCATE TABLE todos RESTART IDENTITY;

-- Exit
\q
```

### Database GUI Tools

You can use these tools to connect to the database:

- **pgAdmin:** http://localhost:5050 (if installed)
- **DBeaver:** Free multi-platform database tool
- **TablePlus:** macOS database client
- **Postico:** macOS PostgreSQL client

Connection details:
- Host: `localhost`
- Port: `5432`
- Database: `todos_db`
- Username: `todouser`
- Password: `password`

## Development Workflow

### Making Changes

1. Edit code in `app/` directory
2. Save the file (uvicorn auto-reloads with `--reload`)
3. Test the endpoint

### Using Make Commands

```bash
make help          # Show all commands
make setup         # Setup environment
make up            # Start services
make down          # Stop services
make logs          # View logs
make run-local     # Run API locally
make test          # Run tests
make format        # Format code
make lint          # Lint code
make db-shell      # Database shell
```

### Viewing Logs

The uvicorn server will print logs to stdout:
```
INFO:     Uvicorn running on http://0.0.0.0:8000
INFO:     Started reloader process
INFO:     Started server process
INFO:     Waiting for application startup.
INFO:     Application startup complete.
```

### Database Migrations

The app auto-creates tables on startup using:
```python
Base.metadata.create_all(bind=engine)
```

To reset the database:
```bash
# Stop and remove container
podman stop todo-postgres
podman rm todo-postgres

# Start fresh
podman run -d --name todo-postgres \
  -e POSTGRES_DB=todos_db \
  -e POSTGRES_USER=todouser \
  -e POSTGRES_PASSWORD=password \
  -p 5432:5432 \
  docker.io/library/postgres:15-alpine
```

## Interactive Development

### Python REPL

```bash
python
>>> from app.database import SessionLocal
>>> from app.models import Todo
>>> db = SessionLocal()
>>> todos = db.query(Todo).all()
>>> print(todos)
>>> db.close()
```

### IPython (Enhanced REPL)

```bash
pip install ipython
ipython

In [1]: from app.database import SessionLocal
In [2]: from app.models import Todo
In [3]: db = SessionLocal()
In [4]: todos = db.query(Todo).all()
In [5]: todos
```

## Common Issues

### Port Already in Use

If port 8000 or 5432 is taken:
```bash
# Check what's using the port
lsof -i :8000
lsof -i :5432

# Stop services
make down
```

### Database Connection Error

Check if PostgreSQL is running:
```bash
podman ps | grep todo-postgres

# View logs
podman logs todo-postgres

# Restart if needed
podman restart todo-postgres
```

### Podman Issues (macOS)

```bash
# Check podman machine
podman machine list

# Restart machine
podman machine stop
podman machine start

# Or recreate
podman machine rm podman-machine-default
podman machine init
podman machine start
```

### Module Not Found

Make sure you're in the project root and venv is activated:
```bash
pwd  # Should be: /path/to/todo-cr
which python  # Should show venv/bin/python
pip list  # Should show fastapi, sqlalchemy, etc.
```

## Hot Tips

### Auto-format Code
```bash
pip install black
black app/
```

### Type Checking
```bash
pip install mypy
mypy app/
```

### Linting
```bash
pip install ruff
ruff check app/
```

### Watch Mode for Tests
```bash
pip install pytest pytest-watch
ptw app/
```

## Cleanup

### Stop Development Environment

```bash
# Using Make
make clean-local

# Or manually
podman stop todo-postgres
podman rm todo-postgres
deactivate  # Exit venv
```

### Remove Everything

```bash
# Remove PostgreSQL container and data
podman stop todo-postgres
podman rm -v todo-postgres

# Remove virtual environment
rm -rf venv

# Remove .env file
rm .env
```

## Switching to Kubernetes

When ready to test on Kubernetes:

1. Stop local services:
   ```bash
   make down
   ```

2. Deploy to Kubernetes:
   ```bash
   make deploy
   ```

3. Switch back to local:
   ```bash
   make k8s-clean
   make up
   ```

## Next Steps

- ✅ Add more endpoints (UPDATE, DELETE)
- ✅ Write unit tests
- ✅ Add data validation
- ✅ Implement error handling
- ✅ Add logging
- ✅ Performance optimization

Happy coding! 🚀
