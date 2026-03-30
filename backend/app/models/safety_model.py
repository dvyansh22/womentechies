"""
Safety score, SOS, and notification models.
"""

from __future__ import annotations

from app.database.db import TimestampMixin, db


class SafetyScore(db.Model, TimestampMixin):
    __tablename__ = "safety_scores"

    id = db.Column(db.Integer, primary_key=True)
    latitude = db.Column(db.Float, nullable=False, index=True)
    longitude = db.Column(db.Float, nullable=False, index=True)
    score = db.Column(db.Integer, nullable=False)
    risk_level = db.Column(db.String(20), nullable=False)
    historical_incidents = db.Column(db.Integer, nullable=False, default=0)
    source = db.Column(db.String(20), nullable=False, default="heuristic")

    def to_dict(self) -> dict:
        return {
            "id": self.id,
            "latitude": self.latitude,
            "longitude": self.longitude,
            "score": self.score,
            "risk_level": self.risk_level,
            "historical_incidents": self.historical_incidents,
            "source": self.source,
            "timestamp": self.created_at.isoformat(),
        }


class SOSEvent(db.Model, TimestampMixin):
    __tablename__ = "sos_events"

    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    location = db.Column(db.String(255), nullable=False)

    user = db.relationship("User", back_populates="sos_events")

    def to_dict(self) -> dict:
        return {
            "id": self.id,
            "user_id": self.user_id,
            "location": self.location,
            "timestamp": self.created_at.isoformat(),
        }


class Notification(db.Model, TimestampMixin):
    __tablename__ = "notifications"

    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    title = db.Column(db.String(120), nullable=False)
    message = db.Column(db.Text, nullable=False)
    type = db.Column(db.String(40), nullable=False, default="info")
    is_read = db.Column(db.Boolean, nullable=False, default=False)

    user = db.relationship("User", back_populates="notifications")

    def to_dict(self) -> dict:
        return {
            "id": self.id,
            "user_id": self.user_id,
            "title": self.title,
            "message": self.message,
            "type": self.type,
            "is_read": self.is_read,
            "timestamp": self.created_at.isoformat(),
        }
