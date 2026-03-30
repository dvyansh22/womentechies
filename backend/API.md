# Suraksha API Documentation

Complete REST API reference for the Suraksha backend.

## Base URL
```
http://localhost:5000/api
```

## Response Format

All responses follow this standard format:

```json
{
  "status": "success|error",
  "message": "Operation message",
  "data": {}  // Optional, present on success
}
```

## Status Codes
- `200` - Success (GET, PUT)
- `201` - Created (POST)
- `400` - Bad Request
- `401` - Unauthorized
- `403` - Forbidden
- `404` - Not Found
- `409` - Conflict
- `500` - Internal Server Error

---

## Authentication Routes `/api/auth`

### Register User
**Endpoint:** `POST /api/auth/register`

Register a new user account.

**Request:**
```json
{
  "email": "user@example.com",
  "phone": "+1234567890",
  "name": "John Doe",
  "password": "password123"
}
```

**Response (201):**
```json
{
  "status": "success",
  "message": "User registered successfully",
  "data": {
    "user_id": 1,
    "email": "user@example.com",
    "phone": "+1234567890",
    "name": "John Doe"
  }
}
```

**Validations:**
- Email: Valid format required
- Phone: International format (e.g., +1234567890)
- Password: Minimum 6 characters
- Name: Required

---

### Login
**Endpoint:** `POST /api/auth/login`

Authenticate user and get session.

**Request:**
```json
{
  "email": "user@example.com",
  "password": "password123"
}
```

**Response (200):**
```json
{
  "status": "success",
  "message": "Login successful",
  "data": {
    "user_id": 1,
    "email": "user@example.com",
    "phone": "+1234567890",
    "name": "John Doe",
    "is_verified": true
  }
}
```

---

### Get User Profile
**Endpoint:** `GET /api/auth/profile?user_id=<id>`

Retrieve user profile information.

**Query Parameters:**
- `user_id` (required): User ID

**Response (200):**
```json
{
  "status": "success",
  "message": "User profile retrieved",
  "data": {
    "id": 1,
    "email": "user@example.com",
    "phone": "+1234567890",
    "name": "John Doe",
    "date_of_birth": "1990-01-15",
    "address": "123 Main St, City",
    "emergency_contact": "+1111111111",
    "is_active": true,
    "is_verified": true,
    "last_location_lat": 28.6139,
    "last_location_lng": 77.2090
  }
}
```

---

### Update User Profile
**Endpoint:** `PUT /api/auth/profile?user_id=<id>`

Update user profile information.

**Query Parameters:**
- `user_id` (required): User ID

**Request:**
```json
{
  "name": "Jane Doe",
  "date_of_birth": "1990-01-15",
  "address": "456 Oak Ave, City",
  "emergency_contact": "+2222222222"
}
```

**Response (200):**
```json
{
  "status": "success",
  "message": "Profile updated successfully",
  "data": { /* Updated profile */ }
}
```

---

## SOS Routes `/api/sos`

### Trigger SOS Emergency Alert
**Endpoint:** `POST /api/sos`

Trigger emergency alert to all trusted contacts.

**Request:**
```json
{
  "user_id": 1,
  "latitude": 28.6139,
  "longitude": 77.2090,
  "location_name": "Connaught Place, Delhi"
}
```

**Response (201):**
```json
{
  "status": "success",
  "message": "SOS alert triggered",
  "data": {
    "sos_id": 1,
    "user_id": 1,
    "location_lat": 28.6139,
    "location_lng": 77.2090,
    "location_name": "Connaught Place, Delhi",
    "status": "active",
    "notifications_sent": 3,
    "timestamp": "2024-01-15T10:30:00"
  }
}
```

**Validations:**
- Latitude: -90 to 90
- Longitude: -180 to 180
- User must exist

**Behavior:**
- Notifies all active trusted contacts
- Sends SMS alerts
- Creates notification records
- Updates user's last known location

---

### Resolve SOS Event
**Endpoint:** `POST /api/sos/<id>/resolve`

Mark SOS event as resolved.

**Request:**
```json
{
  "user_id": 1,
  "resolution_notes": "User is safe and returned home"
}
```

**Response (200):**
```json
{
  "status": "success",
  "message": "SOS event resolved",
  "data": {
    "id": 1,
    "user_id": 1,
    "status": "resolved",
    "notifications_sent": 3,
    "resolved_at": "2024-01-15T10:45:00"
  }
}
```

---

### Get User's SOS Events
**Endpoint:** `GET /api/sos/user/<user_id>`

Retrieve all SOS events for a user.

**Query Parameters:**
- `status` (optional): Filter by status (active, resolved, cancelled)
- `limit` (optional): Result limit (default: 20)

**Response (200):**
```json
{
  "status": "success",
  "message": "SOS events retrieved",
  "data": {
    "count": 5,
    "events": [
      {
        "id": 1,
        "user_id": 1,
        "location_lat": 28.6139,
        "location_lng": 77.2090,
        "status": "active",
        "notifications_sent": 3,
        "contacted_police": false,
        "created_at": "2024-01-15T10:30:00"
      }
    ]
  }
}
```

---

### Get SOS Event Details
**Endpoint:** `GET /api/sos/<id>`

Get details of a specific SOS event.

**Response (200):**
```json
{
  "status": "success",
  "message": "SOS event retrieved",
  "data": {
    "id": 1,
    "user_id": 1,
    "location_lat": 28.6139,
    "location_lng": 77.2090,
    "location_name": "Connaught Place, Delhi",
    "status": "active",
    "notifications_sent": 3,
    "created_at": "2024-01-15T10:30:00"
  }
}
```

---

## Incident Reporting Routes `/api/report`

### Report Incident
**Endpoint:** `POST /api/report`

Report a safety incident with optional evidence.

**Request:**
```json
{
  "user_id": 1,
  "title": "Street Harassment",
  "description": "Detailed description of incident...",
  "incident_type": "harassment",
  "latitude": 28.6139,
  "longitude": 77.2090,
  "location_name": "Main Street",
  "evidence_file_urls": ["https://example.com/photo1.jpg"],
  "is_anonymous": false,
  "contact_phone": "+1234567890",
  "contact_email": "user@example.com",
  "severity": "high"
}
```

**Response (201):**
```json
{
  "status": "success",
  "message": "Incident reported successfully",
  "data": {
    "incident_id": 1,
    "user_id": 1,
    "title": "Street Harassment",
    "evidence_hash": "abc123def456...",
    "blockchain_tx_hash": "0xabc123...",
    "blockchain_stored": true,
    "status": "reported",
    "timestamp": "2024-01-15T11:00:00"
  }
}
```

**Features:**
- Generates SHA-256 hash of evidence
- Stores hash on blockchain (if configured)
- Notifies trusted contacts
- Supports anonymous reporting

---

### Get Incident Details
**Endpoint:** `GET /api/report/<id>`

Get details of a reported incident.

**Response (200):**
```json
{
  "status": "success",
  "message": "Incident retrieved",
  "data": {
    "id": 1,
    "user_id": 1,
    "title": "Street Harassment",
    "description": "...",
    "incident_type": "harassment",
    "location_lat": 28.6139,
    "location_lng": 77.2090,
    "evidence_hash": "abc123...",
    "blockchain_tx_hash": "0x...",
    "blockchain_stored": true,
    "status": "reported",
    "severity": "high",
    "is_anonymous": false,
    "created_at": "2024-01-15T11:00:00"
  }
}
```

---

### Get User's Incidents
**Endpoint:** `GET /api/report/user/<user_id>`

Get all incidents reported by a user.

**Query Parameters:**
- `status` (optional): Filter by status
- `limit` (optional): Result limit (default: 20)

**Response (200):**
```json
{
  "status": "success",
  "message": "Incidents retrieved",
  "data": {
    "count": 3,
    "incidents": [/* incident objects */]
  }
}
```

---

### Update Incident Status
**Endpoint:** `PUT /api/report/<id>/status`

Update the status of an incident.

**Request:**
```json
{
  "status": "investigating",
  "notes": "Being actively investigated"
}
```

**Valid Statuses:** `reported`, `investigating`, `resolved`, `closed`

**Response (200):**
```json
{
  "status": "success",
  "message": "Incident status updated",
  "data": {
    "id": 1,
    "status": "investigating"
  }
}
```

---

### Verify Incident on Blockchain
**Endpoint:** `GET /api/report/<id>/verify`

Verify that incident evidence matches blockchain record.

**Response (200):**
```json
{
  "status": "success",
  "message": "Blockchain verification complete",
  "data": {
    "incident_id": 1,
    "is_verified": true,
    "blockchain_tx_hash": "0x...",
    "evidence_hash": "abc123..."
  }
}
```

---

## Safety Scoring Routes `/api/safety`

### Get Safety Score
**Endpoint:** `GET /api/safety/score?latitude=<lat>&longitude=<lng>`

Get safety score for a location.

**Query Parameters:**
- `latitude` (required): Location latitude
- `longitude` (required): Location longitude
- `timestamp` (optional): ISO format timestamp

**Response (200):**
```json
{
  "status": "success",
  "message": "Safety score retrieved",
  "data": {
    "score": 72,
    "risk_level": "moderate",
    "latitude": 28.6139,
    "longitude": 77.2090,
    "timestamp": "2024-01-15T14:00:00",
    "factors": {
      "is_night": false,
      "incident_count_7d": 2,
      "incident_count_30d": 5,
      "method": "ml_model"
    },
    "source": "ml_model"
  }
}
```

**Risk Levels:**
- `safe` (80-100)
- `moderate` (60-80)
- `risky` (40-60)
- `critical` (0-40)

---

### Get Area Safety Scores
**Endpoint:** `GET /api/safety/scores/area?lat_min=X&lat_max=Y&lng_min=A&lng_max=B`

Get safety scores for a geographical area.

**Query Parameters:**
- `lat_min`, `lat_max`: Latitude range
- `lng_min`, `lng_max`: Longitude range

**Response (200):**
```json
{
  "status": "success",
  "message": "Area safety scores retrieved",
  "data": {
    "count": 15,
    "area": {
      "lat_min": 28.5,
      "lat_max": 28.7,
      "lng_min": 77.0,
      "lng_max": 77.3
    },
    "scores": [/* safety score objects */]
  }
}
```

---

### Get Risk Statistics
**Endpoint:** `GET /api/safety/risk/level?hours=24`

Get risk distribution statistics.

**Query Parameters:**
- `hours` (optional): Time period (default: 24)

**Response (200):**
```json
{
  "status": "success",
  "message": "Risk level statistics retrieved",
  "data": {
    "timeframe_hours": 24,
    "total_locations": 150,
    "by_risk_level": {
      "safe": 80,
      "moderate": 45,
      "risky": 20,
      "critical": 5
    }
  }
}
```

---

### Get High-Risk Zones
**Endpoint:** `GET /api/safety/high-risk-zones?limit=50`

Get list of high-risk areas.

**Query Parameters:**
- `limit` (optional): Maximum zones (default: 50)

**Response (200):**
```json
{
  "status": "success",
  "message": "High-risk zones retrieved",
  "data": {
    "count": 12,
    "zones": [
      {
        "id": 1,
        "location_lat": 28.5,
        "location_lng": 77.1,
        "score": 25,
        "risk_level": "critical",
        "incident_count_7d": 8
      }
    ]
  }
}
```

---

## Trusted Contacts Routes `/api/contacts`

### Add Trusted Contact
**Endpoint:** `POST /api/contacts`

Add a new trusted contact.

**Request:**
```json
{
  "user_id": 1,
  "name": "Emergency Contact Name",
  "phone": "+1234567890",
  "email": "contact@example.com",
  "relationship": "friend",
  "notify_on_sos": true,
  "notify_on_incident": false
}
```

**Response (201):**
```json
{
  "status": "success",
  "message": "Contact added successfully",
  "data": {
    "id": 1,
    "user_id": 1,
    "name": "Emergency Contact Name",
    "phone": "+1234567890",
    "email": "contact@example.com",
    "is_verified": false,
    "created_at": "2024-01-15T12:00:00"
  }
}
```

---

### Get User's Contacts
**Endpoint:** `GET /api/contacts/user/<user_id>`

Get all trusted contacts for a user.

**Response (200):**
```json
{
  "status": "success",
  "message": "Contacts retrieved",
  "data": {
    "count": 3,
    "contacts": [/* contact objects */]
  }
}
```

---

### Update Contact
**Endpoint:** `PUT /api/contacts/<id>`

Update a trusted contact.

**Request:**
```json
{
  "name": "Updated Name",
  "email": "newemail@example.com",
  "notify_on_sos": true,
  "notify_on_incident": true
}
```

**Response (200):**
```json
{
  "status": "success",
  "message": "Contact updated",
  "data": { /* updated contact */ }
}
```

---

### Delete Contact
**Endpoint:** `DELETE /api/contacts/<id>`

Remove a trusted contact.

**Response (200):**
```json
{
  "status": "success",
  "message": "Contact removed"
}
```

---

### Verify Contact
**Endpoint:** `POST /api/contacts/<id>/verify`

Mark a contact as verified.

**Response (200):**
```json
{
  "status": "success",
  "message": "Contact verified",
  "data": { /* contact with is_verified: true */ }
}
```

---

## Notifications Routes `/api/notifications`

### Get User Notifications
**Endpoint:** `GET /api/notifications/user/<user_id>`

Get all notifications for a user.

**Query Parameters:**
- `unread_only` (optional): Only unread (default: false)
- `limit` (optional): Result limit (default: 20)

**Response (200):**
```json
{
  "status": "success",
  "message": "Notifications retrieved",
  "data": {
    "count": 5,
    "unread_count": 2,
    "notifications": [
      {
        "id": 1,
        "title": "SOS Alert",
        "message": "Emergency alert triggered",
        "notification_type": "alert",
        "is_read": false,
        "created_at": "2024-01-15T14:30:00"
      }
    ]
  }
}
```

---

### Mark Notification as Read
**Endpoint:** `POST /api/notifications/<id>/read`

Mark a notification as read.

**Response (200):**
```json
{
  "status": "success",
  "message": "Notification marked as read",
  "data": { /* notification with is_read: true */ }
}
```

---

### Delete Notification
**Endpoint:** `DELETE /api/notifications/<id>`

Delete a notification.

**Response (200):**
```json
{
  "status": "success",
  "message": "Notification deleted"
}
```

---

### Get Unread Count
**Endpoint:** `GET /api/notifications/user/<user_id>/unread-count`

Get count of unread notifications.

**Response (200):**
```json
{
  "status": "success",
  "message": "Unread count retrieved",
  "data": {
    "unread_count": 3,
    "user_id": 1
  }
}
```

---

## Error Responses

### Bad Request (400)
```json
{
  "status": "error",
  "message": "Field 'email' is required"
}
```

### Not Found (404)
```json
{
  "status": "error",
  "message": "User not found"
}
```

### Conflict (409)
```json
{
  "status": "error",
  "message": "Email or phone already registered"
}
```

### Server Error (500)
```json
{
  "status": "error",
  "message": "Internal server error"
}
```

---

## Rate Limiting

Currently no rate limiting. Recommended for production:
- 100 requests/minute per IP for public endpoints
- 1000 requests/minute per user for authenticated endpoints

---

## Authentication

Current implementation uses user_id in query parameters.

**Production Implementation Should:**
- Use JWT tokens
- Bearer token in Authorization header
- Token expiration and refresh

Example (future):
```
Authorization: Bearer eyJhbGc...
```

---

## Pagination

List endpoints support pagination:
- `?limit=20` - Results per page
- Implement `?page=2` for offset pagination

---

## Status Codes Reference

| Code | Meaning |
|------|---------|
| 200 | OK - Success |
| 201 | Created - Resource created |
| 400 | Bad Request - Invalid input |
| 401 | Unauthorized - Authentication required |
| 403 | Forbidden - Access denied |
| 404 | Not Found - Resource not found |
| 409 | Conflict - Resource already exists |
| 500 | Server Error - Internal error |

---

Last Updated: 2024
API Version: 1.0.0
