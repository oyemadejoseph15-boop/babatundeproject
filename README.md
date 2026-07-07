# Telemedy — Telemedicine App

## Tech Stack
- **Frontend:** Flutter (Dart)
- **Backend:** Python FastAPI
- **Database:** PostgreSQL
- **Video:** Agora.io SDK
- **Auth:** OAuth2 + JWT with MFA
- **Payments:** Stripe

## Project Structure
```
telemedy/
├── backend/          # FastAPI Python backend
│   ├── app/
│   │   ├── api/      # Route handlers
│   │   ├── core/     # Config, security, dependencies
│   │   ├── models/   # SQLAlchemy DB models
│   │   ├── schemas/  # Pydantic request/response schemas
│   │   └── services/ # Business logic
│   ├── alembic/      # DB migrations
│   ├── requirements.txt
│   └── main.py
└── frontend/         # Flutter mobile app
    └── telemedy_app/
```

## Getting Started

### Backend
```bash
cd backend
python -m venv venv
venv\Scripts\activate        # Windows
pip install -r requirements.txt
uvicorn main:app --reload
```

### Frontend
```bash
cd frontend/telemedy_app
flutter pub get
flutter run
```
