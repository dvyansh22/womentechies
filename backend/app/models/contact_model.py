"""
Trusted contact model.
"""

from __future__ import annotations

from app.database.db import TimestampMixin, db


class Contact(db.Model, TimestampMixin):
    __tablename__ = "contacts"

    id = db.Column(db.Integer, primary_key=True)
    user_id = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False, index=True)
    contact_name = db.Column(db.String(120), nullable=True)
    contact_phone = db.Column(db.String(20), nullable=False)

    user = db.relationship("User", back_populates="contacts")

    def to_dict(self) -> dict:
        return {
            "id": self.id,
            "user_id": self.user_id,
            "contact_name": self.contact_name,
            "contact_phone": self.contact_phone,
            "created_at": self.created_at.isoformat(),
        }


TrustedContact = Contact
