"""
Trusted contact routes.
"""

from __future__ import annotations

from flask import Blueprint, request

from app.database.db import db
from app.models import Contact, User
from app.utils.helpers import error_response, handle_errors, require_json, success_response
from app.utils.validators import validate_phone, validate_required_fields


contacts_bp = Blueprint("contacts", __name__, url_prefix="/api")


@contacts_bp.post("/contacts")
@require_json
@handle_errors
def add_contact():
    payload = request.get_json()
    is_valid, error = validate_required_fields(payload, ["user_id", "contact_phone"])
    if not is_valid:
        return error_response(error, status_code=400)

    is_valid, error = validate_phone(payload["contact_phone"])
    if not is_valid:
        return error_response(error, status_code=400)

    user = db.session.get(User, payload["user_id"])
    if not user:
        return error_response("User not found.", status_code=404)

    existing = Contact.query.filter_by(user_id=user.id, contact_phone=payload["contact_phone"]).first()
    if existing:
        return success_response("Contact already exists.", data=existing.to_dict(), status_code=200)

    contact = Contact(
        user_id=user.id,
        contact_name=payload.get("contact_name") or payload.get("name"),
        contact_phone=payload["contact_phone"],
    )
    db.session.add(contact)
    db.session.commit()
    return success_response("Contact added successfully.", data=contact.to_dict(), status_code=201)


@contacts_bp.delete("/contacts/<int:contact_id>")
@handle_errors
def remove_contact(contact_id: int):
    contact = db.session.get(Contact, contact_id)
    if not contact:
        return error_response("Contact not found.", status_code=404)

    db.session.delete(contact)
    db.session.commit()
    return success_response("Contact removed successfully.", data={"contact_id": contact_id})
