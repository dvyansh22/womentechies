"""
SMS delivery service with Twilio fallback to mock mode.
"""

from __future__ import annotations

import hashlib
import logging


logger = logging.getLogger(__name__)


class SMSService:
    def __init__(self, config):
        self.account_sid = _cfg(config, "TWILIO_ACCOUNT_SID", "")
        self.auth_token = _cfg(config, "TWILIO_AUTH_TOKEN", "")
        self.from_phone = _cfg(config, "TWILIO_PHONE", "")
        self.client = None
        self.mock_mode = not (self.account_sid and self.auth_token and self.from_phone)

        if not self.mock_mode:
            try:
                from twilio.rest import Client

                self.client = Client(self.account_sid, self.auth_token)
            except Exception as exc:
                logger.warning("Twilio unavailable, switching to mock SMS mode: %s", exc)
                self.mock_mode = True

    def send_sms(self, phone: str, message: str) -> dict:
        if self.mock_mode:
            mock_id = hashlib.sha256(f"{phone}:{message}".encode("utf-8")).hexdigest()[:16]
            logger.info("[MOCK SMS] %s -> %s", phone, message)
            return {"success": True, "mock": True, "message_id": f"mock-{mock_id}"}

        try:
            response = self.client.messages.create(body=message, from_=self.from_phone, to=phone)
            return {"success": True, "mock": False, "message_id": response.sid}
        except Exception as exc:
            logger.exception("SMS delivery failed")
            return {"success": False, "mock": False, "error": str(exc)}


def _cfg(config, key: str, default=None):
    if hasattr(config, key):
        return getattr(config, key)
    return config.get(key, default)
