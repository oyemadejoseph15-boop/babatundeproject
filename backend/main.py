from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
import re

from app.core.config import settings
from app.api.router import api_router

app = FastAPI(
    title=settings.APP_NAME,
    description="Telemedicine Platform API",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc",
)

# Allow all localhost origins (any port) for development
class LocalhostCORSMiddleware:
    pass

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.BACKEND_CORS_ORIGINS,
    allow_origin_regex=r"http://localhost:\d+",  # allow any localhost port
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(api_router)


@app.get("/health")
async def health():
    return {"status": "ok", "service": settings.APP_NAME}
