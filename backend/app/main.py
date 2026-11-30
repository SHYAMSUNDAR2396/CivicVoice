import logging
import os
import threading
import urllib.request
from contextlib import asynccontextmanager

from fastapi import APIRouter, Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from . import models  # noqa: F401  (registers tables)
from .database import Base, engine
from .routes import complaints, dashboard


def keep_awake(url, stop, every=600):
    # ponytail: self-ping so Render's free plan doesn't idle out; cannot wake a stopped service.
    # Use a paid instance or an outside monitor if this stops being enough.
    while not stop.wait(every):
        try:
            urllib.request.urlopen(url, timeout=30).close()
        except OSError as e:
            logging.getLogger("uvicorn.error").warning("keep-awake ping failed: %s", e)


@asynccontextmanager
async def lifespan(app):
    Base.metadata.create_all(engine)
    stop = threading.Event()
    # Render sets RENDER_EXTERNAL_URL; elsewhere this stays off.
    if url := os.getenv("RENDER_EXTERNAL_URL"):
        threading.Thread(target=keep_awake, args=(f"{url}/api/health", stop), daemon=True).start()
    yield
    stop.set()


app = FastAPI(title="CivicVoice", lifespan=lifespan)
app.add_middleware(CORSMiddleware, allow_origins=["*"], allow_methods=["*"], allow_headers=["*"])  # demo only

api = APIRouter(prefix="/api")


@api.get("/health")
def health():
    return {"status": "ok"}


@api.post("/official/login", dependencies=[Depends(complaints.official_password)])
def official_login():
    return {"status": "ok"}


api.include_router(complaints.router)
api.include_router(dashboard.router)
app.include_router(api)

# Docker sets STATIC_DIR to the built Flutter web app. Mounted last so /api wins.
if static_dir := os.getenv("STATIC_DIR"):
    app.mount("/", StaticFiles(directory=static_dir, html=True), name="web")
