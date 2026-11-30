import os
from contextlib import asynccontextmanager

from fastapi import APIRouter, Depends, FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from . import models  # noqa: F401  (registers tables)
from .database import Base, engine
from .routes import complaints, dashboard


@asynccontextmanager
async def lifespan(app):
    Base.metadata.create_all(engine)
    yield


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
