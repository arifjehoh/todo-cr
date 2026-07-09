from fastapi import FastAPI, Depends, HTTPException, status
from sqlalchemy.orm import Session
from sqlalchemy import text
from app.database import get_db, engine, Base
from app.models import Todo
from app.schemas import TodoCreate, TodoResponse, TodoListResponse, HealthResponse, ErrorResponse
from app.config import settings

app = FastAPI(
    title="TODO API",
    description="Simple TODO API with Create and Read operations",
    version="1.0.0"
)


# Create tables on startup
@app.on_event("startup")
def startup_event():
    Base.metadata.create_all(bind=engine)


@app.post("/todos", response_model=TodoResponse, status_code=status.HTTP_201_CREATED)
def create_todo(todo: TodoCreate, db: Session = Depends(get_db)):
    """
    Create a new TODO item.
    
    - **title**: TODO title (required, max 255 chars)
    - **description**: Optional description
    - **completed**: Completion status (defaults to false)
    """
    db_todo = Todo(
        title=todo.title,
        description=todo.description,
        completed=todo.completed
    )
    db.add(db_todo)
    db.commit()
    db.refresh(db_todo)
    return db_todo


@app.get("/todos", response_model=TodoListResponse)
def get_all_todos(db: Session = Depends(get_db)):
    """
    Retrieve all TODO items.
    
    Returns a list of all TODOs with count.
    """
    todos = db.query(Todo).all()
    return TodoListResponse(todos=todos, count=len(todos))


@app.get("/todos/{todo_id}", response_model=TodoResponse, responses={404: {"model": ErrorResponse}})
def get_todo(todo_id: int, db: Session = Depends(get_db)):
    """
    Retrieve a single TODO item by ID.
    
    - **todo_id**: The ID of the TODO to retrieve
    
    Returns 404 if TODO not found.
    """
    todo = db.query(Todo).filter(Todo.id == todo_id).first()
    if todo is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND,
            detail={"error": "TODO not found", "id": todo_id}
        )
    return todo


@app.get("/health", response_model=HealthResponse)
def health_check(db: Session = Depends(get_db)):
    """
    Health check endpoint for Kubernetes probes.
    
    Verifies API and database connectivity.
    """
    try:
        # Test database connection
        db.execute(text("SELECT 1"))
        return HealthResponse(status="healthy", database="connected")
    except Exception as e:
        return HealthResponse(status="unhealthy", database=f"disconnected: {str(e)}")


@app.get("/")
def root():
    """Root endpoint with API information."""
    return {
        "name": "TODO API",
        "version": "1.0.0",
        "endpoints": {
            "POST /todos": "Create a new TODO",
            "GET /todos": "Get all TODOs",
            "GET /todos/{id}": "Get a single TODO",
            "GET /health": "Health check"
        }
    }
