from pydantic import BaseModel, Field
from datetime import datetime
from typing import Optional


class TodoCreate(BaseModel):
    title: str = Field(..., max_length=255, description="TODO title")
    description: Optional[str] = Field(None, description="Optional description")
    completed: bool = Field(False, description="Completion status")


class TodoResponse(BaseModel):
    id: int
    title: str
    description: Optional[str]
    completed: bool
    created_at: datetime

    class Config:
        from_attributes = True


class TodoListResponse(BaseModel):
    todos: list[TodoResponse]
    count: int


class HealthResponse(BaseModel):
    status: str
    database: str


class ErrorResponse(BaseModel):
    error: str
    id: Optional[int] = None
