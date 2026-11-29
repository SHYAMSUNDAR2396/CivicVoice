from fastapi import HTTPException

from ..models import Complaint, ComplaintUpdate


def _move(db, c: Complaint, new: str, by: str, remarks: str | None = None):
    db.add(ComplaintUpdate(complaint_id=c.id, old_status=c.status, new_status=new, remarks=remarks, updated_by=by))
    c.status = new


def _bad(c, action):
    return HTTPException(409, f"Cannot {action} a complaint that is {c.status}")


def assign(db, c, officer):
    if c.status not in ("NEW", "ASSIGNED"):
        raise _bad(c, "assign")
    c.assigned_officer = officer
    _move(db, c, "ASSIGNED", officer, f"Assigned to {officer}")


def change_status(db, c, status, remarks, role):
    if (c.status, status) == ("ASSIGNED", "IN_PROGRESS"):
        pass
    elif (c.status, status) == ("IN_PROGRESS", "RESOLVED"):
        if not (remarks and remarks.strip()):
            raise HTTPException(409, "Resolution remarks are required to mark a complaint RESOLVED")
        c.resolution_remarks = remarks
    else:
        raise HTTPException(409, f"Invalid transition {c.status} -> {status}")
    _move(db, c, status, role, remarks)


def verify(db, c, accepted, remarks, role):
    if c.status != "RESOLVED":
        raise _bad(c, "verify")
    c.citizen_verified = accepted
    _move(db, c, "CITIZEN_VERIFIED" if accepted else "IN_PROGRESS", role, remarks)
