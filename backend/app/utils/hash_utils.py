"""
Hash helpers.
"""

from __future__ import annotations

import hashlib
import json
from typing import Any


def sha256_hash(payload: Any) -> str:
    if isinstance(payload, bytes):
        raw = payload
    elif isinstance(payload, str):
        raw = payload.encode("utf-8")
    else:
        raw = json.dumps(payload, sort_keys=True, default=str).encode("utf-8")
    return hashlib.sha256(raw).hexdigest()


def hash_evidence(payload: Any) -> str:
    return sha256_hash(payload)


def hash_password(password: str) -> str:
    return sha256_hash(password)


def verify_password(password: str, hashed: str) -> bool:
    return sha256_hash(password) == hashed
