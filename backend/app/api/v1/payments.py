import stripe
from fastapi import APIRouter, Depends, HTTPException, Request
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from app.core.config import settings
from app.core.database import get_db
from app.core.dependencies import get_current_user
from app.models.user import User
from app.models.appointment import Appointment, AppointmentStatus
from app.models.profile import DoctorProfile

stripe.api_key = settings.STRIPE_SECRET_KEY

router = APIRouter(prefix="/payments", tags=["Payments"])


@router.post("/create-intent/{appointment_id}")
async def create_payment_intent(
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
    if appt.patient_id != current_user.id:
        raise HTTPException(status_code=403, detail="Only the patient can pay")
    if appt.is_paid:
        raise HTTPException(status_code=400, detail="Already paid")

    # Get the doctor's consultation fee
    doctor_profile_result = await db.execute(
        select(DoctorProfile).where(DoctorProfile.user_id == appt.doctor_id)
    )
    doctor_profile = doctor_profile_result.scalar_one_or_none()
    amount = doctor_profile.consultation_fee if doctor_profile else 5000  # default $50.00

    intent = stripe.PaymentIntent.create(
        amount=amount,
        currency="usd",
        metadata={"appointment_id": appointment_id, "patient_id": current_user.id},
    )

    # Store payment intent ID
    appt.payment_intent_id = intent.id
    db.add(appt)

    return {"client_secret": intent.client_secret, "amount": amount}


@router.post("/webhook")
async def stripe_webhook(request: Request, db: AsyncSession = Depends(get_db)):
    payload = await request.body()
    sig_header = request.headers.get("stripe-signature")

    try:
        event = stripe.Webhook.construct_event(
            payload, sig_header, settings.STRIPE_WEBHOOK_SECRET
        )
    except Exception:
        raise HTTPException(status_code=400, detail="Invalid webhook signature")

    if event["type"] == "payment_intent.succeeded":
        intent = event["data"]["object"]
        appointment_id = int(intent["metadata"].get("appointment_id", 0))

        result = await db.execute(
            select(Appointment).where(Appointment.id == appointment_id)
        )
        appt = result.scalar_one_or_none()
        if appt:
            appt.is_paid = 1
            appt.status = AppointmentStatus.confirmed
            db.add(appt)

    return {"status": "ok"}
