import os
import tempfile
import threading
import urllib.request

os.environ["DATABASE_URL"] = f"sqlite:///{tempfile.mkdtemp()}/test.db"

from fastapi.testclient import TestClient  # noqa: E402

from app.main import app, keep_awake  # noqa: E402
from app.services.classifier import analyze  # noqa: E402

DEMO = "Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu."
OFFICIAL = {"X-Demo-Role": "official"}
CITIZEN = {"X-Demo-Role": "citizen"}

client_cm = TestClient(app)
client_cm.__enter__()  # runs startup (create tables)
c = client_cm


def new(text=DEMO, location="Gandhi Nagar"):
    r = c.post("/api/complaints", json={"original_transcript": text, "location": location})
    assert r.status_code == 201, r.text
    return r.json()


def test_classifier_demo():
    a = analyze(DEMO)
    assert (a["category"], a["department"], a["duration"], a["location"], a["priority"]) == (
        "Garbage Collection", "Sanitation", "3 days", None, "High")
    assert a["missing_fields"] == ["location"]


def test_classifier_other_languages():
    a = analyze("There is a big pothole near Anna Nagar for 2 days")
    assert (a["category"], a["location"], a["duration"], a["priority"]) == ("Road Damage", "Anna Nagar", "2 days", "Normal")
    a = analyze("எங்கள் தெருவில் சாக்கடை அடைப்பு மூன்று நாட்களாக")
    assert (a["category"], a["duration"]) == ("Drainage", "3 days")
    assert analyze("street light not working at Main Road")["category"] == "Streetlight"
    assert analyze("hello there")["category"] == "Other"


def test_classifier_dictation_variants():
    for t in ("Anna, Enga Street La garbage collect pannala.", "garbage in Our Area", "garbage at My house"):
        assert analyze(t)["missing_fields"] == ["location"], t
    assert analyze("எங்க தெருவில் மூணு நாளா குப்பை எடுக்கல")["duration"] == "3 days"
    a = analyze("எங்க ஏரியாவில் ரெண்டு வாரமாக தண்ணி வரல")
    assert (a["category"], a["duration"]) == ("Water Supply", "2 weeks")
    assert analyze("Chromepet Gandhi Street.")["location"] == "Chromepet Gandhi Street"


def test_analyze_endpoint():
    assert c.post("/api/complaints/analyze", json={"text": DEMO}).json()["category"] == "Garbage Collection"


def test_lifecycle():
    x = new()
    id = x["id"]
    assert x["status"] == "NEW" and x["original_transcript"] == DEMO and x["location"] == "Gandhi Nagar"
    assert c.patch(f"/api/complaints/{id}/assign", json={"officer": "Ravi"}, headers=OFFICIAL).json()["status"] == "ASSIGNED"
    assert c.patch(f"/api/complaints/{id}/status", json={"status": "IN_PROGRESS"}, headers=OFFICIAL).status_code == 200
    r = c.patch(f"/api/complaints/{id}/status", json={"status": "RESOLVED"}, headers=OFFICIAL)
    assert r.status_code == 409  # remarks required
    r = c.patch(f"/api/complaints/{id}/status", json={"status": "RESOLVED", "remarks": "Cleared"}, headers=OFFICIAL)
    assert r.json()["resolution_remarks"] == "Cleared"
    r = c.patch(f"/api/complaints/{id}/verify", json={"accepted": True}, headers=CITIZEN).json()
    assert r["status"] == "CITIZEN_VERIFIED" and r["citizen_verified"] is True
    hist = c.get(f"/api/complaints/{id}/history").json()
    assert [h["new_status"] for h in hist] == ["NEW", "ASSIGNED", "IN_PROGRESS", "RESOLVED", "CITIZEN_VERIFIED"]
    assert c.get("/api/dashboard/stats").json()["citizen_verified"] >= 1
    assert c.get("/api/complaints?status=CITIZEN_VERIFIED").json()[0]["id"] == id


def test_reject_reopens():
    id = new()["id"]
    c.patch(f"/api/complaints/{id}/assign", json={"officer": "Ravi"}, headers=OFFICIAL)
    c.patch(f"/api/complaints/{id}/status", json={"status": "IN_PROGRESS"}, headers=OFFICIAL)
    c.patch(f"/api/complaints/{id}/status", json={"status": "RESOLVED", "remarks": "Done"}, headers=OFFICIAL)
    r = c.patch(f"/api/complaints/{id}/verify", json={"accepted": False, "remarks": "Still there"}, headers=CITIZEN).json()
    assert r["status"] == "IN_PROGRESS" and r["citizen_verified"] is False
    assert c.get(f"/api/complaints/{id}/history").json()[-1]["remarks"] == "Still there"


def test_invalid_transition_and_errors():
    id = new()["id"]
    assert c.patch(f"/api/complaints/{id}/status", json={"status": "RESOLVED", "remarks": "x"}, headers=OFFICIAL).status_code == 409
    assert c.patch(f"/api/complaints/{id}/verify", json={"accepted": True}, headers=CITIZEN).status_code == 409
    assert c.patch("/api/complaints/9999/assign", json={"officer": "R"}, headers=OFFICIAL).status_code == 404


def test_roles():
    id = new()["id"]
    assert c.patch(f"/api/complaints/{id}/assign", json={"officer": "R"}).status_code == 403
    assert c.patch(f"/api/complaints/{id}/assign", json={"officer": "R"}, headers=CITIZEN).status_code == 403
    assert c.patch(f"/api/complaints/{id}/verify", json={"accepted": True}, headers=OFFICIAL).status_code == 403


def test_reference_format_and_increment():
    a, b = new()["complaint_number"], new()["complaint_number"]
    pa, pb = a.rsplit("-", 1), b.rsplit("-", 1)
    assert pa[0] == pb[0] and pa[0].startswith("CV-20") and len(pa[1]) >= 3
    assert int(pb[1]) == int(pa[1]) + 1


def test_missing_location_422():
    r = c.post("/api/complaints", json={"original_transcript": DEMO})
    assert r.status_code == 422 and "Location" in r.json()["detail"]
    assert c.post("/api/complaints", json={"original_transcript": ""}).status_code == 422


def test_official_password(monkeypatch):
    id = new()["id"]
    assert c.post("/api/official/login").status_code == 200  # unset: open
    monkeypatch.setenv("OFFICIAL_PASSWORD", "test-only")
    assert c.post("/api/official/login").status_code == 401
    assign = lambda extra: c.patch(f"/api/complaints/{id}/assign", json={"officer": "Ravi Kumar"}, headers=OFFICIAL | extra)
    assert assign({"X-Official-Password": "wrong"}).status_code == 401
    assert assign({"X-Official-Password": "test-only"}).status_code == 200
    assert c.post("/api/official/login", headers={"X-Official-Password": "test-only"}).status_code == 200


def test_keep_awake_survives_failed_ping(monkeypatch):
    calls, stop = [], threading.Event()

    def fake(url, timeout):
        calls.append(url)
        if len(calls) == 2:
            stop.set()
        raise OSError("down")

    monkeypatch.setattr(urllib.request, "urlopen", fake)
    keep_awake("http://x/api/health", stop, every=0)
    assert calls == ["http://x/api/health"] * 2
