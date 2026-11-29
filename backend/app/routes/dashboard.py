from fastapi import APIRouter, Depends
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from ..database import get_db
from ..models import Complaint

router = APIRouter(prefix="/dashboard")


@router.get("/stats")
def stats(db: Session = Depends(get_db)):
    counts = dict(db.execute(select(Complaint.status, func.count()).group_by(Complaint.status)).all())
    return {
        "total": sum(counts.values()),
        "new": counts.get("NEW", 0),
        "assigned": counts.get("ASSIGNED", 0),
        "in_progress": counts.get("IN_PROGRESS", 0),
        "resolved": counts.get("RESOLVED", 0),
        "citizen_verified": counts.get("CITIZEN_VERIFIED", 0),
    }
