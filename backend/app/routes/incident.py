"""
Incident reporting routes.
"""

from __future__ import annotations

from flask import Blueprint, current_app, request

from app.database.db import db
from app.models import Incident, User
from app.utils.hash_utils import hash_evidence
from app.utils.helpers import error_response, handle_errors, require_json, success_response
from app.utils.validators import parse_location_payload, validate_required_fields


incident_bp = Blueprint("incident", __name__, url_prefix="/api")


@incident_bp.post("/report")
@require_json
@handle_errors
def report_incident():
    payload = request.get_json()
    is_valid, error = validate_required_fields(payload, ["description", "location"])
    if not is_valid:
        return error_response(error, status_code=400)

    user_id = payload.get("user_id")
    user = None
    if user_id is not None:
        user = db.session.get(User, user_id)
        if not user:
            return error_response("User not found.", status_code=404)

    parsed_location, error = parse_location_payload(payload["location"])
    if error:
        return error_response(error, status_code=400)

    evidence_payload = {
        "description": payload["description"],
        "media": payload.get("media", []),
        "location": parsed_location,
        "anonymous": bool(payload.get("anonymous", False)),
    }
    evidence_hash = hash_evidence(evidence_payload)

    incident = Incident(
        user_id=user.id if user else None,
        description=payload["description"].strip(),
        media=payload.get("media", []),
        location=parsed_location["address"] or f"{parsed_location['lat']}, {parsed_location['lng']}",
        latitude=parsed_location["lat"],
        longitude=parsed_location["lng"],
        evidence_hash=evidence_hash,
        anonymous=bool(payload.get("anonymous", False)),
    )
    db.session.add(incident)
    db.session.flush()

    chain_result = current_app.blockchain_service.store_evidence(incident.id, evidence_hash)
    incident.tx_hash = chain_result.get("tx_hash")

    if user and not incident.anonymous:
        current_app.notification_service.create_notification(
            user.id,
            title="Incident Report Received",
            message=f"Incident #{incident.id} has been recorded securely.",
            notification_type="info",
        )

    db.session.commit()
    return success_response(
        "Incident reported successfully.",
        data={"incident": incident.to_dict(), "blockchain": chain_result},
        status_code=201,
    )
