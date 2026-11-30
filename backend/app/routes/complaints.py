import os
import secrets
from datetime import datetime, timezone

from fastapi import APIRouter, Depends, Header, HTTPException
from sqlalchemy import func, select
from sqlalchemy.orm import Session

from .. import schemas
from ..database import get_db
from ..models import Complaint, ComplaintUpdate
from ..services import workflow
from ..services.classifier import analyze

router = APIRouter(prefix="/complaints")


def official_password(x_official_password: str = Header("")):
    # ponytail: one shared password, no attempt limit; per-user accounts if this ever holds real data
    expected = os.getenv("OFFICIAL_PASSWORD")
    if expected and not secrets.compare_digest(x_official_password.encode(), expected.encode()):
        raise HTTPException(401, "Wrong official password")


def role(*allowed):
    def check(x_demo_role: str | None = Header(None), x_official_password: str = Header("")):
        if x_demo_role == "official":
            official_password(x_official_password)
        if x_demo_role not in allowed:
            raise HTTPException(403, f"This action requires X-Demo-Role: {' or '.join(allowed)}")
        return x_demo_role
    return check


def get_or_404(db: Session, id: int) -> Complaint:
    c = db.get(Complaint, id)
    if not c:
        raise HTTPException(404, f"Complaint {id} not found")
    return c


@router.post("/analyze")
def analyze_text(body: schemas.AnalyzeIn):
    return analyze(body.text)


@router.post("", response_model=schemas.ComplaintOut, status_code=201)
def create(body: schemas.ComplaintIn, db: Session = Depends(get_db)):
    a = analyze(body.original_transcript)
    location = (body.location or "").strip() or a["location"]
    if not location:
        raise HTTPException(422, "Location is required: please tell us where the problem is")
    prefix = f"CV-{datetime.now(timezone.utc).year}-"
    n = db.scalar(select(func.count()).select_from(Complaint).where(Complaint.complaint_number.like(prefix + "%")))
    c = Complaint(
        complaint_number=f"{prefix}{n + 1:03d}",
        original_transcript=body.original_transcript,
        normalised_description=body.normalised_description or a["normalised_description"],
        category=a["category"], location=location, duration=a["duration"],
        department=a["department"], priority=a["priority"],
        preferred_language=body.preferred_language, status="NEW",
    )
    db.add(c)
    db.flush()
    db.add(ComplaintUpdate(complaint_id=c.id, old_status=None, new_status="NEW", remarks="Complaint registered", updated_by="citizen"))
    db.commit()
    return c


@router.get("", response_model=list[schemas.ComplaintOut])
def list_all(status: str | None = None, db: Session = Depends(get_db)):
    q = select(Complaint).order_by(Complaint.created_at.desc(), Complaint.id.desc())
    if status:
        q = q.where(Complaint.status == status)
    return db.scalars(q).all()


@router.get("/{id}", response_model=schemas.ComplaintOut)
def get_one(id: int, db: Session = Depends(get_db)):
    return get_or_404(db, id)


@router.get("/{id}/history", response_model=list[schemas.UpdateOut])
def history(id: int, db: Session = Depends(get_db)):
    get_or_404(db, id)
    return db.scalars(select(ComplaintUpdate).where(ComplaintUpdate.complaint_id == id).order_by(ComplaintUpdate.id)).all()


@router.patch("/{id}/assign", response_model=schemas.ComplaintOut)
def assign(id: int, body: schemas.AssignIn, db: Session = Depends(get_db), _=Depends(role("official"))):
    c = get_or_404(db, id)
    workflow.assign(db, c, body.officer)
    db.commit()
    return c


@router.patch("/{id}/status", response_model=schemas.ComplaintOut)
def set_status(id: int, body: schemas.StatusIn, db: Session = Depends(get_db), r=Depends(role("official"))):
    c = get_or_404(db, id)
    workflow.change_status(db, c, body.status, body.remarks, r)
    db.commit()
    return c


@router.patch("/{id}/verify", response_model=schemas.ComplaintOut)
def verify(id: int, body: schemas.VerifyIn, db: Session = Depends(get_db), r=Depends(role("citizen"))):
    c = get_or_404(db, id)
    workflow.verify(db, c, body.accepted, body.remarks, r)
    db.commit()
    return c
