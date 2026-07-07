from fastapi import APIRouter
from app.api.v1 import auth, appointments, prescriptions, payments, doctors, video

api_router = APIRouter(prefix="/api/v1")

api_router.include_router(auth.router)
api_router.include_router(doctors.router)
api_router.include_router(appointments.router)
api_router.include_router(prescriptions.router)
api_router.include_router(payments.router)
api_router.include_router(video.router)
