"""
Notification orchestration service.
"""

from __future__ import annotations

from app.database.db import db
from app.models import Contact, Notification, User


class NotificationService:
    def __init__(self, config, sms_service):
        self.config = config
        self.sms_service = sms_service

    def create_notification(self, user_id: int, title: str, message: str, notification_type: str = "info"):
        notification = Notification(user_id=user_id, title=title, message=message, type=notification_type)
        db.session.add(notification)
        db.session.flush()
        return notification

    def notify_contacts(self, user_id: int, message: str, title: str = "Suraksha Alert"):
        user = db.session.get(User, user_id)
        if not user:
            return {"count": 0, "deliveries": [], "error": "User not found"}

        deliveries = []
        contacts = Contact.query.filter_by(user_id=user_id).all()
        for contact in contacts:
            sms_result = self.sms_service.send_sms(contact.contact_phone, message)
            deliveries.append(
                {
                    "contact_id": contact.id,
                    "contact_phone": contact.contact_phone,
                    "success": sms_result.get("success", False),
                    "message_id": sms_result.get("message_id"),
                    "mock": sms_result.get("mock", False),
                }
            )

        self.create_notification(user_id, title=title, message=message, notification_type="alert")
        return {"count": len(deliveries), "deliveries": deliveries}

    def list_notifications(self, user_id: int):
        return [
            notification.to_dict()
            for notification in Notification.query.filter_by(user_id=user_id)
            .order_by(Notification.created_at.desc())
            .all()
        ]
