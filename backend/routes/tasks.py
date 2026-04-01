import asyncio
from typing import Optional, List

from fastapi import APIRouter, Depends, HTTPException, Query
from sqlalchemy.orm import Session

from database import get_db
from models import Task
from schemas import TaskCreate, TaskUpdate, TaskResponse

router = APIRouter(prefix="/api/tasks", tags=["tasks"])


def _build_response(task: Task, db: Session) -> TaskResponse:
    """Build a TaskResponse with blocked-by information."""
    blocked_by_title = None
    is_blocked = False

    if task.blocked_by is not None:
        blocker = db.query(Task).filter(Task.id == task.blocked_by).first()
        if blocker:
            blocked_by_title = blocker.title
            is_blocked = blocker.status != "Done"

    return TaskResponse(
        id=task.id,
        title=task.title,
        description=task.description,
        due_date=task.due_date,
        status=task.status,
        blocked_by=task.blocked_by,
        blocked_by_title=blocked_by_title,
        is_blocked=is_blocked,
        created_at=task.created_at,
        updated_at=task.updated_at,
    )


@router.get("", response_model=List[TaskResponse])
def get_tasks(
    search: Optional[str] = Query(None, description="Search by title"),
    status: Optional[str] = Query(None, description="Filter by status"),
    db: Session = Depends(get_db),
):
    """Get all tasks with optional search and status filter."""
    query = db.query(Task)

    if search:
        query = query.filter(Task.title.ilike(f"%{search}%"))

    if status and status != "All":
        query = query.filter(Task.status == status)

    tasks = query.order_by(Task.created_at.desc()).all()
    return [_build_response(task, db) for task in tasks]


@router.get("/{task_id}", response_model=TaskResponse)
def get_task(task_id: int, db: Session = Depends(get_db)):
    """Get a single task by ID."""
    task = db.query(Task).filter(Task.id == task_id).first()
    if not task:
        raise HTTPException(status_code=404, detail="Task not found")
    return _build_response(task, db)


@router.post("", response_model=TaskResponse, status_code=201)
async def create_task(task_data: TaskCreate, db: Session = Depends(get_db)):
    """Create a new task with a simulated 2-second delay."""
    # Validate blocked_by reference exists
    if task_data.blocked_by is not None:
        blocker = db.query(Task).filter(Task.id == task_data.blocked_by).first()
        if not blocker:
            raise HTTPException(
                status_code=400, detail="Blocked-by task does not exist"
            )

    # Simulate 2-second processing delay
    await asyncio.sleep(2)

    db_task = Task(
        title=task_data.title,
        description=task_data.description,
        due_date=task_data.due_date,
        status=task_data.status,
        blocked_by=task_data.blocked_by,
    )
    db.add(db_task)
    db.commit()
    db.refresh(db_task)

    return _build_response(db_task, db)


@router.put("/{task_id}", response_model=TaskResponse)
async def update_task(
    task_id: int, task_data: TaskUpdate, db: Session = Depends(get_db)
):
    """Update an existing task with a simulated 2-second delay."""
    task = db.query(Task).filter(Task.id == task_id).first()
    if not task:
        raise HTTPException(status_code=404, detail="Task not found")

    # Validate blocked_by reference
    if task_data.blocked_by is not None:
        if task_data.blocked_by == task_id:
            raise HTTPException(
                status_code=400, detail="A task cannot block itself"
            )
        blocker = db.query(Task).filter(Task.id == task_data.blocked_by).first()
        if not blocker:
            raise HTTPException(
                status_code=400, detail="Blocked-by task does not exist"
            )

    # Simulate 2-second processing delay
    await asyncio.sleep(2)

    update_data = task_data.model_dump(exclude_unset=True)
    for key, value in update_data.items():
        setattr(task, key, value)

    db.commit()
    db.refresh(task)

    return _build_response(task, db)


@router.delete("/{task_id}", status_code=204)
def delete_task(task_id: int, db: Session = Depends(get_db)):
    """Delete a task."""
    task = db.query(Task).filter(Task.id == task_id).first()
    if not task:
        raise HTTPException(status_code=404, detail="Task not found")

    # Clear blocked_by references pointing to this task
    db.query(Task).filter(Task.blocked_by == task_id).update(
        {"blocked_by": None}
    )

    db.delete(task)
    db.commit()
    return None
