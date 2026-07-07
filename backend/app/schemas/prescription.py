from pydantic import BaseModel
from typing import Optional, List
from datetime import datetime


class Medication(BaseModel):
    name: str
    dosage: str
    frequency: str
    duration: str


class PrescriptionCreate(BaseModel):
    appointment_id: int
    diagnosis: str
    medications: List[Medication]
    instructions: Optional[str] = None
    follow_up_date: Optional[datetime] = None


class PrescriptionResponse(BaseModel):
    id: int
    appointment_id: int
    doctor_id: int
    patient_id: int
    diagnosis: str
    medications: List[Medication]
    instructions: Optional[str]
    follow_up_date: Optional[datetime]
    created_at: datetime

    model_config = {"from_attributes": True}
