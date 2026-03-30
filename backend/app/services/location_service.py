"""
Location helpers.
"""

from __future__ import annotations

from app.database.db import db
from app.models import User


class LocationService:
    def update_user_location(self, user_id: int, address: str | None, lat: float | None, lng: float | None):
        user = db.session.get(User, user_id)
        if not user:
            return {"success": False, "error": "User not found"}

        user.last_known_location = address
        user.last_location_lat = lat
        user.last_location_lng = lng
        db.session.flush()
        return {"success": True}
