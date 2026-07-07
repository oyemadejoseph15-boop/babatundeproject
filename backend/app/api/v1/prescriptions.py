from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select
from typing import List

from app.core.database import get_db
from app.core.dependencies import get_current_user, get_current_doctor
from app.models.user import User
from app.models.appointment import Appointment, AppointmentStatus
from app.models.prescription import Prescription
from app.schemas.prescription import PrescriptionCreate, PrescriptionResponse

router = APIRouter(prefix="/prescriptions", tags=["Prescriptions"])


@router.post("/", response_model=PrescriptionResponse, status_code=201)
async def create_prescription(
    payload: PrescriptionCreate,
    doctor: User = Depends(get_current_doctor),
    db: AsyncSession = Depends(get_db),
):
    # Verify appointment belongs to this doctor and is completed
    result = await db.execute(
        select(Appointment).where(Appointment.id == payload.appointment_id)
    )
    appt = result.scalar_one_or_none()
    if not appt:
        raise HTTPException(status_code=404, detail="Appointment not found")
    if appt.doctor_id != doctor.id:
        raise HTTPException(status_code=403, detail="Not your appointment")
    if appt.status != AppointmentStatus.completed:
        raise HTTPException(status_code=400, detail="Can only prescribe after a completed consultation")

    # Prevent duplicate prescriptions
    existing = await db.execute(
        select(Prescription).where(Prescription.appointment_id == payload.appointment_id)
    )
    if existing.scalar_one_or_none():
        raise HTTPException(status_code=409, detail="Prescription already exists for this appointment")

    prescription = Prescription(
        appointment_id=payload.appointment_id,
        doctor_id=doctor.id,
        patient_id=appt.patient_id,
        diagnosis=payload.diagnosis,
        medications=[m.model_dump() for m in payload.medications],
        instructions=payload.instructions,
        follow_up_date=payload.follow_up_date,
    )
    db.add(prescription)
    await db.flush()
    await db.refresh(prescription)
    return prescription


@router.get("/my", response_model=List[PrescriptionResponse])
async def get_my_prescriptions(
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(Prescription).where(Prescription.patient_id == current_user.id)
    )
    return result.scalars().all()


@router.get("/{prescription_id}", response_model=PrescriptionResponse)
async def get_prescription(
    prescription_id: int,
    current_user: User = Depends(get_current_user),
    db: AsyncSession = Depends(get_db),
):
    result = await db.execute(
        select(Prescription).where(Prescription.id == prescription_id)
    )
    rx = result.scalar_one_or_none()
    if not rx:
        raise HTTPException(status_code=404, detail="Prescription not found")
    if rx.patient_id != current_user.id and rx.doctor_id != current_user.id:
        raise HTTPException(status_code=403, detail="Access denied")
    return rx
