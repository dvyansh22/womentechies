"""
API helper utilities.
"""

from __future__ import annotations

import logging
from functools import wraps

from flask import jsonify, request


logger = logging.getLogger(__name__)


def create_response(status: str, message: str, data=None, status_code: int = 200):
    payload = {"status": status, "message": message, "data": data}
    return jsonify(payload), status_code


def success_response(message: str, data=None, status_code: int = 200):
    return create_response("success", message, data=data, status_code=status_code)


def error_response(message: str, data=None, status_code: int = 400):
    return create_response("error", message, data=data, status_code=status_code)


def require_json(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        if not request.is_json:
            return error_response("Request body must be JSON.", status_code=415)
        return func(*args, **kwargs)

    return wrapper


def handle_errors(func):
    @wraps(func)
    def wrapper(*args, **kwargs):
        try:
            return func(*args, **kwargs)
        except ValueError as exc:
            return error_response(str(exc), status_code=400)
        except Exception as exc:
            logger.exception("Unhandled application error")
            return error_response("Internal server error", data={"detail": str(exc)}, status_code=500)

    return wrapper
