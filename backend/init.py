#!/usr/bin/env python
"""
Initialization script for the Suraksha backend.
"""

from __future__ import annotations

import importlib.util
import os
import shutil
import sys
from pathlib import Path


BASE_DIR = Path(__file__).resolve().parent
sys.path.insert(0, str(BASE_DIR))


def _ensure_project_runtime():
    required_modules = ("flask", "flask_sqlalchemy", "pandas", "sklearn", "dotenv")
    missing = [module for module in required_modules if importlib.util.find_spec(module) is None]
    if not missing:
        return

    venv_python = BASE_DIR / "venv310" / "Scripts" / "python.exe"
    current_python = Path(sys.executable).resolve()
    if venv_python.exists() and current_python != venv_python.resolve():
        os.execv(str(venv_python), [str(venv_python), str(Path(__file__).resolve()), *sys.argv[1:]])


_ensure_project_runtime()


def init_database():
    print("[1/4] Initializing database...")
    from app import create_app
    from app.database.db import db

    app = create_app()
    with app.app_context():
        db.create_all()
    print("Database tables created.")


def init_ml_model():
    print("[2/4] Initializing ML model...")
    from ml.model import save_model, train_mock_model

    model = train_mock_model()
    save_model(model)
    print("ML model initialized.")


def create_sample_data():
    print("[3/4] Creating sample data...")
    from app import create_app
    from app.database.db import db
    from app.models import TrustedContact, User
    from app.utils.hash_utils import hash_password

    app = create_app()
    with app.app_context():
        existing_user = User.query.filter_by(phone="+1234567890").first()
        if existing_user:
            print("Sample data already exists, skipping.")
            return

        sample_user = User(
            name="Demo User",
            phone="+1234567890",
            email="demo@example.com",
            password_hash=hash_password("demo123"),
            is_active=True,
            last_known_location="Demo Address, City",
            last_location_lat=28.6139,
            last_location_lng=77.2090,
        )
        db.session.add(sample_user)
        db.session.flush()

        contact_one = TrustedContact(
            user_id=sample_user.id,
            contact_name="Contact 1",
            contact_phone="+1111111111",
        )
        contact_two = TrustedContact(
            user_id=sample_user.id,
            contact_name="Contact 2",
            contact_phone="+2222222222",
        )

        db.session.add(contact_one)
        db.session.add(contact_two)
        db.session.commit()

    print("Sample user and contacts created.")


def create_logs_directory():
    print("[0/4] Ensuring logs directory exists...")
    (BASE_DIR / "logs").mkdir(exist_ok=True)
    print("Logs directory ready.")


def ensure_env_file():
    env_path = BASE_DIR / ".env"
    example_path = BASE_DIR / ".env.example"

    if env_path.exists():
        return

    if example_path.exists():
        shutil.copy(example_path, env_path)
        print(".env created from .env.example.")


def print_startup_info():
    print("\n" + "=" * 60)
    print("Suraksha Backend - Ready to Run")
    print("=" * 60)
    print("Run: python backend/run.py")
    print("Health: http://localhost:5000/health")
    print("API root: http://localhost:5000/api")
    print("Main endpoints:")
    print("  POST /api/auth/register")
    print("  POST /api/sos")
    print("  POST /api/report")
    print("  GET  /api/safety-score?lat=...&lng=...")
    print("  POST /api/contacts")
    print("  GET  /api/notifications?user_id=...")
    print("=" * 60 + "\n")


def main():
    print("\nSuraksha Backend Initialization")
    print("=" * 60)

    try:
        ensure_env_file()

        from dotenv import load_dotenv

        load_dotenv(BASE_DIR / ".env")
        create_logs_directory()
        init_database()
        init_ml_model()
        create_sample_data()
        print_startup_info()
        print("Initialization complete.")
        return 0
    except Exception as exc:
        print(f"Initialization failed: {exc}")
        import traceback

        traceback.print_exc()
        return 1


if __name__ == "__main__":
    sys.exit(main())
