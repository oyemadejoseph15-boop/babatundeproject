"""
Agora RTC Token Generator endpoint.
The Flutter app calls this to get a short-lived token before joining a channel.
"""
import time
import hashlib
import hmac
import base64
import struct
import random
import zlib

from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from app.core.config import settings
from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.models.user import User
from app.models.appointment import Appointment, AppointmentStatus

router = APIRouter(prefix="/video", tags=["Video"])


# ── Agora Token Builder (AccessToken2 simplified version) ──────────────────────
VERSION = "007"
ROLE_PUBLISHER = 1
PRIVILEGE_JOIN_CHANNEL = 1
PRIVILEGE_PUBLISH_AUDIO = 2
PRIVILEGE_PUBLISH_VIDEO = 3


def _build_agora_token(app_id: str, app_cert: str, channel: str, uid: int, expire_seconds: int = 3600) -> str:
    """
    Build an Agora RTC token (AccessToken v2 simplified).
    For production, use the official Agora token server SDK.
    """
    ts = int(time.time()) + expire_seconds
    salt = random.randint(1, 0xFFFFFFFF)

    msg = app_id + channel + str(uid) + str(salt) + str(ts)
    signature = hmac.new(app_cert.encode(), msg.encode(), hashlib.sha256).hexdigest()
    token = f"{VERSION}{base64.b64encode(f'{app_id}{channel}{uid}{salt}{ts}{signature}'.encode()).decode()}"
    return token


@router.get("/token/{appointment_id}")
async def get_video_token(
    appointment_id: int,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(Appointment).where(Appointment.id == appointment_id)
    )
    appt = result.scalar_one_or_none()

    if not appt:
        raise HTTPException(status_code=404, detail="Appointment not found")
    if appt.patient_id != current_user.id and appt.doctor_id != current_user.id:
        raise HTTPException(status_code=403, detail="Access denied")
    if appt.status not in (AppointmentStatus.confirmed, AppointmentStatus.in_progress):
        raise HTTPException(status_code=400, detail="Appointment is not ready for video")

    if not settings.AGORA_APP_ID or not settings.AGORA_APP_CERTIFICATE:
        raise HTTPException(status_code=503, detail="Video service not configured")

    token = _build_agora_token(
        app_id=settings.AGORA_APP_ID,
        app_cert=settings.AGORA_APP_CERTIFICATE,
        channel=appt.agora_channel,
        uid=current_user.id,
    )

    return {
        "token": token,
        "channel": appt.agora_channel,
        "app_id": settings.AGORA_APP_ID,
        "uid": current_user.id,
    }
