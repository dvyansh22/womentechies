"""
Validation helpers.
"""

from __future__ import annotations

import re


PHONE_PATTERN = re.compile(r"^\+?[1-9]\d{7,14}$")


def validate_required_fields(data: dict, required_fields: list[str]):
    if not isinstance(data, dict):
        return False, "Invalid JSON body."

    for field in required_fields:
        value = data.get(field)
        if value is None:
            return False, f"Field '{field}' is required."
        if isinstance(value, str) and not value.strip():
            return False, f"Field '{field}' is required."

    return True, None


def validate_phone(phone: str):
    if not isinstance(phone, str) or not PHONE_PATTERN.match(phone.strip()):
        return False, "Invalid phone number."
    return True, None


def validate_location(lat, lng):
    try:
        latitude = float(lat)
        longitude = float(lng)
    except (TypeError, ValueError):
        return False, "Latitude and longitude must be valid numbers."

    if latitude < -90 or latitude > 90:
        return False, "Latitude must be between -90 and 90."
    if longitude < -180 or longitude > 180:
        return False, "Longitude must be between -180 and 180."
    return True, None


def parse_location_payload(location):
    if isinstance(location, str) and location.strip():
        return {"address": location.strip(), "lat": None, "lng": None}, None

    if isinstance(location, dict):
        address = location.get("address") or location.get("name") or ""
        lat = location.get("lat", location.get("latitude"))
        lng = location.get("lng", location.get("longitude"))
        if lat is not None or lng is not None:
            is_valid, error = validate_location(lat, lng)
            if not is_valid:
                return None, error
        return (
            {
                "address": address.strip() if isinstance(address, str) else "",
                "lat": float(lat) if lat is not None else None,
                "lng": float(lng) if lng is not None else None,
            },
            None,
        )

    return None, "Field 'location' must be a string or an object."
