"""
Safety score routes.
"""

from __future__ import annotations

from datetime import datetime

from flask import Blueprint, current_app, request

from app.utils.helpers import error_response, handle_errors, require_json, success_response
from app.utils.validators import validate_location, validate_required_fields


safety_bp = Blueprint("safety", __name__, url_prefix="/api")


@safety_bp.get("/safety-score")
@handle_errors
def get_safety_score():
    lat = request.args.get("lat")
    lng = request.args.get("lng")
    if lat is None or lng is None:
        return error_response("Query params 'lat' and 'lng' are required.", status_code=400)

    is_valid, error = validate_location(lat, lng)
    if not is_valid:
        return error_response(error, status_code=400)

    timestamp = request.args.get("time")
    when = datetime.fromisoformat(timestamp) if timestamp else None
    score = current_app.ml_service.get_safety_score(float(lat), float(lng), when)
    return success_response("Safety score fetched successfully.", data=score)


@safety_bp.post("/safety-score/test")
@require_json
@handle_errors
def test_safety_score():
    payload = request.get_json()
    is_valid, error = validate_required_fields(
        payload,
        ["incidents", "hour", "crowd", "lighting", "weekend"],
    )
    if not is_valid:
        return error_response(error, status_code=400)

    result = current_app.ml_service.inference.predict(payload)
    return success_response("Test safety score fetched successfully.", data=result)
