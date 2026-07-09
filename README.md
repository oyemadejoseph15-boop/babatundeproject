# Telemedy — Telemedicine App

A full-stack telemedicine platform built with **Flutter** (frontend) and **FastAPI** (backend).

---

## What You Need to Install First

Before running anything, install these on your machine:

| Tool | Download |
|------|----------|
| Python 3.12 | https://www.python.org/ftp/python/3.12.9/python-3.12.9-amd64.exe |
| Flutter 3.44+ | https://docs.flutter.dev/get-started/install/windows |
| PostgreSQL 16+ | https://www.postgresql.org/download/windows |
| Git | https://git-scm.com/download/win |

---

## Getting Started

### 1. Clone the repo
```bash
git clone https://github.com/oyemadejoseph15-boop/opay_clone.git
cd opay_clone
```

---

### 2. Backend Setup

```bash
cd backend

# Create a virtual environment with Python 3.12
py -3.12 -m venv venv

# Activate it (Windows)
.\venv\Scripts\Activate.ps1

# Install all Python packages
pip install -r requirements.txt
```

#### Create the database
Open psql or pgAdmin and run:
```sql
CREATE USER telemedy WITH PASSWORD 'telemedy_pass';
CREATE DATABASE telemedy OWNER telemedy;
```

#### Create your .env file
```bash
copy .env.example .env
```
Then open `.env` and fill in:
```
DATABASE_URL=postgresql+asyncpg://telemedy:telemedy_pass@localhost:5432/telemedy
SECRET_KEY=any-long-random-string-here
```

#### Run database migrations
```bash
alembic upgrade head
```

#### Start the backend server
```bash
uvicorn main:app --reload
```
Backend will be running at **http://localhost:8000**  
API docs at **http://localhost:8000/docs**

---

### 3. Frontend Setup

```bash
cd frontend/telemedy_app

# Download all Flutter packages
flutter pub get

# Generate required code files
dart run build_runner build --delete-conflicting-outputs

# Run the app (choose one)
flutter run -d chrome       # browser
flutter run -d windows      # desktop app
flutter run                 # connected Android/iOS device
```

---

## Project Structure

```
telemedy/
├── backend/                  # FastAPI Python backend
│   ├── app/
│   │   ├── api/v1/           # Route handlers (auth, doctors, appointments...)
│   │   ├── core/             # Config, security, database, dependencies
│   │   ├── models/           # SQLAlchemy database models
│   │   ├── schemas/          # Pydantic request/response schemas
│   │   └── services/         # Business logic
│   ├── alembic/              # Database migrations
│   ├── requirements.txt      # Python dependencies
│   └── main.py               # App entry point
│
└── frontend/telemedy_app/    # Flutter mobile/web/desktop app
    └── lib/
        ├── core/             # Theme, router, auth, network client
        └── features/         # Auth, Doctors, Appointments, Video, Prescriptions
```

## Features Built
- Patient & Doctor registration / login with MFA support
- Doctor listing and search by specialization
- Appointment booking with calendar
- Video consultation (Agora RTC)
- Digital prescriptions
- Stripe payment integration
