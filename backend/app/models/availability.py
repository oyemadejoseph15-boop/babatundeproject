from sqlalchemy import Column, Integer, String, Time, ForeignKey, Boolean
from sqlalchemy.orm import relationship

from app.core.database import Base


class DoctorAvailability(Base):
    """Recurring weekly availability slots for a doctor."""
    __tablename__ = "doctor_availabilities"

    id = Column(Integer, primary_key=True, index=True)
    doctor_profile_id = Column(Integer, ForeignKey("doctor_profiles.id"), nullable=False)

    # 0=Monday, 1=Tuesday, ..., 6=Sunday
    day_of_week = Column(Integer, nullable=False)
    start_time = Column(Time, nullable=False)
    end_time = Column(Time, nullable=False)
    is_active = Column(Boolean, default=True)

    doctor_profile = relationship("DoctorProfile", back_populates="availabilities")
