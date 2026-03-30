"""
User model.
"""

from __future__ import annotations

from app.database.db import TimestampMixin, db


class User(db.Model, TimestampMixin):
    __tablename__ = "users"

    id = db.Column(db.Integer, primary_key=True)
    name = db.Column(db.String(120), nullable=False)
    phone = db.Column(db.String(20), nullable=False, unique=True, index=True)
    email = db.Column(db.String(255), nullable=True, unique=True, index=True)
    password_hash = db.Column(db.String(255), nullable=True)
    is_active = db.Column(db.Boolean, nullable=False, default=True)

    last_known_location = db.Column(db.String(255), nullable=True)
    last_location_lat = db.Column(db.Float, nullable=True)
    last_location_lng = db.Column(db.Float, nullable=True)

    contacts = db.relationship("Contact", back_populates="user", cascade="all, delete-orphan")
    incidents = db.relationship("Incident", back_populates="user", cascade="all, delete-orphan")
    sos_events = db.relationship("SOSEvent", back_populates="user", cascade="all, delete-orphan")
    notifications = db.relationship(
        "Notification", back_populates="user", cascade="all, delete-orphan"
    )

    def to_dict(self) -> dict:
        return {
            "id": self.id,
            "name": self.name,
            "phone": self.phone,
            "email": self.email,
            "is_active": self.is_active,
            "last_known_location": self.last_known_location,
            "last_location_lat": self.last_location_lat,
            "last_location_lng": self.last_location_lng,
            "created_at": self.created_at.isoformat(),
            "updated_at": self.updated_at.isoformat(),
        }
