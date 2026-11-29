# CivicVoice backend

FastAPI + SQLite (SQLAlchemy). Tables are created on startup.

## Run

```bash
cd backend
source .venv/bin/activate        # Python 3.12 venv
pip install -r requirements.txt  # first time only
uvicorn app.main:app --reload --host 0.0.0.0 --port 8000
```

`DATABASE_URL` overrides the default `sqlite:///./civicvoice.db`. Docs at http://localhost:8000/docs.

## Test

```bash
.venv/bin/pytest -q
```

## Demo roles

No real auth. Send `X-Demo-Role: citizen` or `official`. `assign` and `status` need `official`, `verify` needs `citizen`; otherwise 403.

## Endpoints (prefix `/api`)

| Method | Path | Notes |
|---|---|---|
| GET | /health | |
| POST | /complaints/analyze | `{text}`; no save |
| POST | /complaints | `{original_transcript, location?, preferred_language?, normalised_description?}`; 422 if no location |
| GET | /complaints?status= | newest first |
| GET | /complaints/{id} | |
| GET | /complaints/{id}/history | |
| PATCH | /complaints/{id}/assign | official; `{officer}` |
| PATCH | /complaints/{id}/status | official; `{status, remarks?}`; ASSIGNED->IN_PROGRESS, IN_PROGRESS->RESOLVED (remarks required) |
| PATCH | /complaints/{id}/verify | citizen; `{accepted, remarks?}`; RESOLVED -> CITIZEN_VERIFIED or back to IN_PROGRESS |
| GET | /dashboard/stats | counts per status |

Invalid transitions return 409, unknown ids 404.

```bash
curl -X POST localhost:8000/api/complaints/analyze -H 'Content-Type: application/json' \
  -d '{"text":"Anna, enga street-la moonu naala garbage collect pannala. Romba smell varudhu."}'
curl -X POST localhost:8000/api/complaints -H 'Content-Type: application/json' \
  -d '{"original_transcript":"garbage not collected for 3 days","location":"Gandhi Nagar"}'
curl -X PATCH localhost:8000/api/complaints/1/assign -H 'Content-Type: application/json' \
  -H 'X-Demo-Role: official' -d '{"officer":"Ravi"}'
```
