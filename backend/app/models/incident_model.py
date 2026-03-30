"""
Incident reporting model.
"""

from __future__ import annotations

from app.database.db import TimestampMixin, db


class Incident(db.Model, TimestampMixin):
    __tablename__ = "incidents"

    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=True, index=True)
    description = db.Column(db.Text, nullable=False)
    media = db.Column(db.JSON, nullable=True)
    location = db.Column(db.String(255), nullable=False)
    latitude = db.Column(db.Float, nullable=True)
    longitude = db.Column(db.Float, nullable=True)
    evidence_hash = db.Column(db.String(64), nullable=False, unique=True, index=True)
    tx_hash = db.Column(db.String(255), nullable=True, index=True)
    anonymous = db.Column(db.Boolean, nullable=False, default=False)

    user = db.relationship("User", back_populates="incidents")

    def to_dict(self) -> dict:
        return {
            "id": self.id,
            "user_id": self.user_id,
            "description": self.description,
            "media": self.media or [],
            "location": self.location,
            "latitude": self.latitude,
            "longitude": self.longitude,
            "hash": self.evidence_hash,
            "tx_hash": self.tx_hash,
            "anonymous": self.anonymous,
            "timestamp": self.created_at.isoformat(),
        }
