from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import List, Optional
from pydantic import BaseModel

from app.core.database import get_db
from app.core.dependencies import get_current_user, get_current_doctor
from app.models.user import User
from app.models.profile import DoctorProfile
from app.models.availability import DoctorAvailability

router = APIRouter(prefix="/doctors", tags=["Doctors"])


class DoctorProfileUpdate(BaseModel):
    specialization: Optional[str] = None
    bio: Optional[str] = None
    consultation_fee: Optional[int] = None
    languages_spoken: Optional[str] = None
    is_available: Optional[int] = None


class DoctorPublicResponse(BaseModel):
    user_id: int
    full_name: str
    specialization: str
    bio: Optional[str]
    consultation_fee: int
    years_of_experience: int
    languages_spoken: Optional[str]
    is_available: int

    model_config = {"from_attributes": True}


class AvailabilityCreate(BaseModel):
    day_of_week: int   # 0=Mon ... 6=Sun
    start_time: str    # "09:00"
    end_time: str      # "17:00"


@router.get("/", response_model=List[DoctorPublicResponse])
async def list_doctors(
    specialization: Optional[str] = None,
    db: AsyncSession = Depends(get_db),
):
    query = (
        select(DoctorProfile, User)
        .join(User, DoctorProfile.user_id == User.id)
        .where(User.is_active == True)
    )
    if specialization:
        query = query.where(DoctorProfile.specialization.ilike(f"%{specialization}%"))

    result = await db.execute(query)
    rows = result.all()

    doctors = []
    for profile, user in rows:
        doctors.append(
            DoctorPublicResponse(
                user_id=user.id,
                full_name=user.full_name,
                specialization=profile.specialization,
                bio=profile.bio,
                consultation_fee=profile.consultation_fee,
                years_of_experience=profile.years_of_experience,
                languages_spoken=profile.languages_spoken,
                is_available=profile.is_available,
            )
        )
    return doctors


@router.get("/{doctor_id}", response_model=DoctorPublicResponse)
async def get_doctor(doctor_id: int, db: AsyncSession = Depends(get_db)):
    result = await db.execute(
        select(DoctorProfile, User)
        .join(User, DoctorProfile.user_id == User.id)
        .where(DoctorProfile.user_id == doctor_id)
    )
    row = result.first()
    if not row:
        raise HTTPException(status_code=404, detail="Doctor not found")
    profile, user = row
    return DoctorPublicResponse(
        user_id=user.id,
        full_name=user.full_name,
        specialization=profile.specialization,
        bio=profile.bio,
        consultation_fee=profile.consultation_fee,
        years_of_experience=profile.years_of_experience,
        languages_spoken=profile.languages_spoken,
        is_available=profile.is_available,
    )


@router.put("/me/profile")
async def update_my_profile(
    payload: DoctorProfileUpdate,
    doctor: User = Depends(get_current_doctor),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == doctor.id)
    )
    profile = result.scalar_one_or_none()
    if not profile:
        raise HTTPException(status_code=404, detail="Doctor profile not found")

    for field, value in payload.model_dump(exclude_none=True).items():
        setattr(profile, field, value)

    db.add(profile)
    return {"message": "Profile updated"}


@router.post("/me/availability", status_code=201)
async def set_availability(
    payload: AvailabilityCreate,
    doctor: User = Depends(get_current_doctor),
    db: AsyncSession = Depends(get_db),
):
    profile_result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == doctor.id)
    )
    profile = profile_result.scalar_one_or_none()
    if not profile:
        raise HTTPException(status_code=404, detail="Doctor profile not found")

    from datetime import time
    start = time.fromisoformat(payload.start_time)
    end = time.fromisoformat(payload.end_time)

    slot = DoctorAvailability(
        doctor_profile_id=profile.id,
        day_of_week=payload.day_of_week,
        start_time=start,
        end_time=end,
    )
    db.add(slot)
    return {"message": "Availability slot added"}
