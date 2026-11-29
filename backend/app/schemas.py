from datetime import datetime, timezone
from typing import Annotated, Literal

from pydantic import AfterValidator, BaseModel, ConfigDict, Field

# SQLite drops tzinfo; timestamps are stored as UTC, so re-attach it on output.
UTC = Annotated[datetime, AfterValidator(lambda d: d if d.tzinfo else d.replace(tzinfo=timezone.utc))]
Text = Annotated[str, Field(min_length=1)]


class AnalyzeIn(BaseModel):
    text: Text


class ComplaintIn(BaseModel):
    original_transcript: Text
    location: str | None = None
    preferred_language: Literal["ta", "en"] = "en"
    normalised_description: str | None = None


class AssignIn(BaseModel):
    officer: Text


class StatusIn(BaseModel):
    status: Text
    remarks: str | None = None


class VerifyIn(BaseModel):
    accepted: bool
    remarks: str | None = None


class ComplaintOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    complaint_number: str
    original_transcript: str
    normalised_description: str
    category: str
    location: str | None
    duration: str | None
    department: str
    priority: str
    assigned_officer: str | None
    status: str
    resolution_remarks: str | None
    citizen_verified: bool
    preferred_language: str
    created_at: UTC
    updated_at: UTC


class UpdateOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)
    id: int
    complaint_id: int
    old_status: str | None
    new_status: str
    remarks: str | None
    updated_by: str
    created_at: UTC
