"""
Notification routes.
"""

from __future__ import annotations

from flask import Blueprint, current_app, request

from app.database.db import db
from app.models import Notification, User
from app.utils.helpers import error_response, handle_errors, success_response


notifications_bp = Blueprint("notifications", __name__, url_prefix="/api")


@notifications_bp.get("/notifications")
@handle_errors
def get_notifications():
    user_id = request.args.get("user_id", type=int)
    if not user_id:
        return error_response("Query param 'user_id' is required.", status_code=400)

    user = db.session.get(User, user_id)
    if not user:
        return error_response("User not found.", status_code=404)

    notifications = current_app.notification_service.list_notifications(user_id)
    return success_response("Notifications fetched successfully.", data={"notifications": notifications})


@notifications_bp.post("/notifications/<int:notification_id>/read")
@handle_errors
def mark_notification_read(notification_id: int):
    notification = db.session.get(Notification, notification_id)
    if not notification:
        return error_response("Notification not found.", status_code=404)

    notification.is_read = True
    db.session.commit()
    return success_response("Notification marked as read.", data=notification.to_dict())
