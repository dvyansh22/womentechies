"""
Basic auth and user bootstrap routes.
"""

from __future__ import annotations

from flask import Blueprint, request
from sqlalchemy import or_

from app.database.db import db
from app.models import User
from app.utils.hash_utils import hash_password, verify_password
from app.utils.helpers import error_response, handle_errors, require_json, success_response
from app.utils.validators import validate_phone, validate_required_fields


auth_bp = Blueprint("auth", __name__, url_prefix="/api/auth")


@auth_bp.post("/register")
@require_json
@handle_errors
def register():
    payload = request.get_json()
    is_valid, error = validate_required_fields(payload, ["name", "phone"])
    if not is_valid:
        return error_response(error, status_code=400)

    is_valid, error = validate_phone(payload["phone"])
    if not is_valid:
        return error_response(error, status_code=400)

    filters = [User.phone == payload["phone"].strip()]
    if payload.get("email"):
        filters.append(User.email == payload["email"].strip())

    existing_user = User.query.filter(or_(*filters)).first()
    if existing_user:
        return success_response("User already exists.", data=existing_user.to_dict())

    user = User(
        name=payload["name"].strip(),
        phone=payload["phone"].strip(),
        email=payload.get("email"),
        password_hash=hash_password(payload["password"]) if payload.get("password") else None,
    )
    db.session.add(user)
    db.session.commit()
    return success_response("User created successfully.", data=user.to_dict(), status_code=201)


@auth_bp.post("/login")
@require_json
@handle_errors
def login():
    payload = request.get_json()
    identifier = payload.get("identifier") or payload.get("email") or payload.get("phone")
    password = payload.get("password")

    if not identifier or not password:
        return error_response("Fields 'identifier' and 'password' are required.", status_code=400)

    user = User.query.filter(
        or_(User.email == identifier.strip(), User.phone == identifier.strip())
    ).first()
    if not user:
        return error_response("Invalid credentials.", status_code=401)

    if not user.password_hash or not verify_password(password, user.password_hash):
        return error_response("Invalid credentials.", status_code=401)

    if not user.is_active:
        return error_response("User account is inactive.", status_code=403)

    return success_response("Login successful.", data=user.to_dict())
