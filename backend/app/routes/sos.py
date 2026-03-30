"""
SOS routes.
"""

from __future__ import annotations

from flask import Blueprint, current_app, request

from app.database.db import db
from app.models import SOSEvent, User
from app.utils.helpers import error_response, handle_errors, require_json, success_response
from app.utils.validators import parse_location_payload, validate_required_fields


sos_bp = Blueprint("sos", __name__, url_prefix="/api")


@sos_bp.post("/sos")
@require_json
@handle_errors
def create_sos():
    payload = request.get_json()
    is_valid, error = validate_required_fields(payload, ["user_id", "location"])
    if not is_valid:
        return error_response(error, status_code=400)

    user = db.session.get(User, payload["user_id"])
    if not user:
        return error_response("User not found.", status_code=404)

    parsed_location, error = parse_location_payload(payload["location"])
    if error:
        return error_response(error, status_code=400)

    location_text = parsed_location["address"] or f"{parsed_location['lat']}, {parsed_location['lng']}"
    sos_event = SOSEvent(user_id=user.id, location=location_text)
    db.session.add(sos_event)

    current_app.location_service.update_user_location(
        user.id, location_text, parsed_location["lat"], parsed_location["lng"]
    )

    notify_result = current_app.notification_service.notify_contacts(
        user.id,
        f"SOS ALERT: {user.name} triggered an SOS from {location_text}.",
        title="SOS Alert",
    )
    db.session.commit()

    return success_response(
        "SOS created successfully.",
        data={"sos_event": sos_event.to_dict(), "notifications": notify_result},
        status_code=201,
    )
