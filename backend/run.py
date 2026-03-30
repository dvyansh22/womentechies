#!/usr/bin/env python
"""
Run the Suraksha Flask backend.
"""

from __future__ import annotations

import importlib.util
import os
import sys
from pathlib import Path

from dotenv import load_dotenv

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
load_dotenv(BASE_DIR / ".env")

from app import create_app
from app.database.db import db
from app.models import Contact, Incident, Notification, SOSEvent, SafetyScore, User


app = create_app(os.getenv("FLASK_ENV"))


@app.shell_context_processor
def make_shell_context():
    return {
        "db": db,
        "User": User,
        "Incident": Incident,
        "Contact": Contact,
        "SOSEvent": SOSEvent,
        "SafetyScore": SafetyScore,
        "Notification": Notification,
    }


if __name__ == "__main__":
    app.run(
        host=os.getenv("FLASK_HOST", "0.0.0.0"),
        port=int(os.getenv("FLASK_PORT", "5000")),
        debug=os.getenv("FLASK_DEBUG", "true").lower() == "true",
    )
