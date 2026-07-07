# Import all models here so Alembic and SQLAlchemy can discover them
from app.models.user import User  # noqa
from app.models.profile import PatientProfile, DoctorProfile  # noqa
from app.models.appointment import Appointment  # noqa
from app.models.availability import DoctorAvailability  # noqa
from app.models.prescription import Prescription  # noqa
