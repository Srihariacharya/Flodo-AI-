from pydantic import BaseModel, field_validator
from typing import Optional
from datetime import datetime


class TaskCreate(BaseModel):
    title: str
    description: str
    due_date: str
    status: str = "To-Do"
    blocked_by: Optional[int] = None

    @field_validator("status")
    @classmethod
    def validate_status(cls, v):
        allowed = ["To-Do", "In Progress", "Done"]
        if v not in allowed:
            raise ValueError(f"Status must be one of {allowed}")
        return v

    @field_validator("title")
    @classmethod
    def validate_title(cls, v):
        if not v.strip():
            raise ValueError("Title cannot be empty")
        return v.strip()

    @field_validator("description")
    @classmethod
    def validate_description(cls, v):
        if not v.strip():
            raise ValueError("Description cannot be empty")
        return v.strip()


class TaskUpdate(BaseModel):
    title: Optional[str] = None
    description: Optional[str] = None
    due_date: Optional[str] = None
    status: Optional[str] = None
    blocked_by: Optional[int] = None

    @field_validator("status")
    @classmethod
    def validate_status(cls, v):
        if v is not None:
            allowed = ["To-Do", "In Progress", "Done"]
            if v not in allowed:
                raise ValueError(f"Status must be one of {allowed}")
        return v


class TaskResponse(BaseModel):
    id: int
    title: str
    description: str
    due_date: str
    status: str
    blocked_by: Optional[int] = None
    blocked_by_title: Optional[str] = None
    is_blocked: bool = False
    created_at: Optional[datetime] = None
    updated_at: Optional[datetime] = None

    model_config = {"from_attributes": True}
