"""
Shared response schemas and request examples for the Suraksha API.
"""

API_RESPONSE_SCHEMA = {
    "status": "success|error",
    "message": "Human readable message",
    "data": {},
}

SOS_REQUEST_FIELDS = ["user_id", "location"]
INCIDENT_REQUEST_FIELDS = ["description", "location"]
CONTACT_REQUEST_FIELDS = ["user_id", "contact_phone"]
