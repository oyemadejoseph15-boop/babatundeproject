from sqlalchemy import Column, Integer, String, Date, ForeignKey, Text, ARRAY
from sqlalchemy.orm import relationship

from app.core.database import Base


class PatientProfile(Base):
    __tablename__ = "patient_profiles"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), unique=True, nullable=False)
    date_of_birth = Column(Date, nullable=True)
    gender = Column(String(20), nullable=True)
    phone_number = Column(String(20), nullable=True)
    blood_type = Column(String(5), nullable=True)
    allergies = Column(Text, nullable=True)        # comma-separated or JSON string
    chronic_conditions = Column(Text, nullable=True)
    emergency_contact_name = Column(String(100), nullable=True)
    emergency_contact_phone = Column(String(20), nullable=True)

    user = relationship("User", back_populates="patient_profile")


class DoctorProfile(Base):
    __tablename__ = "doctor_profiles"

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), unique=True, nullable=False)
    license_number = Column(String(100), nullable=False)
    specialization = Column(String(100), nullable=False)
    years_of_experience = Column(Integer, default=0)
    bio = Column(Text, nullable=True)
    consultation_fee = Column(Integer, nullable=False, default=0)  # in cents
    languages_spoken = Column(Text, nullable=True)  # comma-separated
    is_available = Column(Integer, default=1)        # 1=available, 0=unavailable

    user = relationship("User", back_populates="doctor_profile")
    availabilities = relationship("DoctorAvailability", back_populates="doctor_profile")
