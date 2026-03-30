# Suraksha Backend - Women's Safety Platform

A production-ready Flask backend for Suraksha, a comprehensive women's safety platform integrating real-time location tracking, emergency alerts, incident reporting, ML-powered safety scoring, and blockchain-based evidence storage.

## Features

### Core Features
- **User Management**: Registration, login, profile management
- **SOS System**: Emergency alerts to trusted contacts with SMS notifications
- **Incident Reporting**: Detailed incident reports with SHA-256 hashing and blockchain storage
- **Safety Scoring**: ML/heuristic-based location safety assessment
- **Trusted Contacts**: Manage emergency contacts for alerts
- **Notifications**: Real-time alerts and updates
- **Location Services**: User location tracking and updates

### Advanced Features
- **Blockchain Integration**: Immutable evidence storage on Ethereum/Polygon
- **ML Safety Scoring**: Location and time-based safety assessment
- **SMS Integration**: Twilio for real-time alerts (mockable)
- **Comprehensive Logging**: Detailed operation logs
- **Error Handling**: Robust error handling and validation
- **CORS Enabled**: Ready for Flutter frontend integration

## Technology Stack

- **Backend**: Python 3.8+ with Flask
- **Database**: SQLAlchemy ORM (SQLite/PostgreSQL)
- **ML**: scikit-learn for safety scoring
- **Blockchain**: Web3.py (Ethereum/Polygon)
- **SMS**: Twilio API (with mock fallback)
- **Security**: SHA-256 hashing, password security
- **API**: RESTful JSON API

## Project Structure

```
backend/
├── app/
│   ├── __init__.py              # Application factory
│   ├── routes/                  # API endpoints
│   │   ├── auth.py             # User authentication
│   │   ├── sos.py              # Emergency SOS
│   │   ├── incident.py         # Incident reporting
│   │   ├── safety.py           # Safety scoring
│   │   ├── contacts.py         # Contact management
│   │   └── notifications.py    # Notifications
│   ├── services/                # Business logic
│   │   ├── blockchain_service.py
│   │   ├── ml_service.py
│   │   ├── sms_service.py
│   │   ├── notification_service.py
│   │   └── location_service.py
│   ├── models/                  # Database models
│   │   ├── user_model.py
│   │   ├── incident_model.py
│   │   ├── contact_model.py
│   │   └── safety_model.py
│   ├── utils/                   # Utilities
│   │   ├── hash_utils.py
│   │   ├── validators.py
│   │   └── helpers.py
│   └── database/
│       └── db.py                # Database initialization
├── ml/
│   ├── model.py                 # ML model training
│   └── inference.py             # ML inference
├── contracts/
│   ├── Suraksha.sol            # Smart contract
│   └── deploy.py                # Deployment script
├── config.py                    # Configuration
├── run.py                       # Entry point
└── requirements.txt             # Dependencies
```

## Setup Instructions

### Prerequisites
- Python 3.8 or higher
- pip package manager
- Virtual environment (recommended)

### Installation

1. **Clone the repository**
   ```bash
   cd backend
   ```

2. **Create virtual environment**
   ```bash
   python -m venv venv
   source venv/bin/activate  # On Windows: venv\Scripts\activate
   ```

3. **Install dependencies**
   ```bash
   pip install -r requirements.txt
   ```

4. **Configure environment**
   ```bash
   cp .env.example .env
   # Edit .env with your configuration
   ```

5. **Initialize database**
   ```bash
   python -c "from app import create_app; app = create_app(); print('Database initialized')"
   ```

6. **Run the application**
   ```bash
   python run.py
   ```

The API will be available at `http://localhost:5000/api`

## Configuration

### Environment Variables

```bash
# Flask
FLASK_ENV=development
FLASK_DEBUG=True
FLASK_PORT=5000

# Database
DATABASE_URL=sqlite:///suraksha.db

# Security
SECRET_KEY=your-secret-key
JWT_SECRET_KEY=your-jwt-secret

# Twilio (optional)
TWILIO_ACCOUNT_SID=your-sid
TWILIO_AUTH_TOKEN=your-token

# Blockchain
BLOCKCHAIN_PROVIDER=https://rpc-mumbai.maticvigil.com
CONTRACT_ADDRESS=your-contract-address
ETHEREUM_ACCOUNT=your-account
ETHEREUM_PRIVATE_KEY=your-key
```

## API Endpoints

### Authentication
- `POST /api/auth/register` - Register new user
- `POST /api/auth/login` - User login
- `GET /api/auth/profile?user_id=<id>` - Get user profile
- `PUT /api/auth/profile?user_id=<id>` - Update profile

### SOS (Emergency)
- `POST /api/sos` - Trigger SOS alert
- `POST /api/sos/<id>/resolve` - Resolve SOS event
- `GET /api/sos/user/<user_id>` - Get user's SOS events
- `GET /api/sos/<id>` - Get SOS event details

### Incident Reporting
- `POST /api/report` - Report incident
- `GET /api/report/<id>` - Get incident details
- `GET /api/report/user/<user_id>` - Get user's incidents
- `PUT /api/report/<id>/status` - Update incident status
- `GET /api/report/<id>/verify` - Verify on blockchain

### Safety Scoring
- `GET /api/safety/score?latitude=<lat>&longitude=<lng>` - Get safety score
- `GET /api/safety/scores/area?lat_min=...&lat_max=...` - Get area scores
- `GET /api/safety/risk/level?hours=24` - Get risk statistics
- `GET /api/safety/high-risk-zones` - Get high-risk zones

### Trusted Contacts
- `POST /api/contacts` - Add contact
- `GET /api/contacts/user/<user_id>` - Get user's contacts
- `GET /api/contacts/<id>` - Get contact details
- `PUT /api/contacts/<id>` - Update contact
- `DELETE /api/contacts/<id>` - Remove contact
- `POST /api/contacts/<id>/verify` - Verify contact

### Notifications
- `GET /api/notifications/user/<user_id>` - Get notifications
- `GET /api/notifications/<id>` - Get notification details
- `POST /api/notifications/<id>/read` - Mark as read
- `POST /api/notifications/user/<user_id>/read-all` - Mark all as read
- `DELETE /api/notifications/<id>` - Delete notification
- `GET /api/notifications/user/<user_id>/unread-count` - Get unread count

## Request/Response Format

### Standard Response Format
```json
{
  "status": "success|error",
  "message": "Operation message",
  "data": {
    // Response data
  }
}
```

### Example: Register User
**Request:**
```bash
POST /api/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "phone": "+1234567890",
  "name": "User Name",
  "password": "password123"
}
```

**Response:**
```json
{
  "status": "success",
  "message": "User registered successfully",
  "data": {
    "user_id": 1,
    "email": "user@example.com",
    "phone": "+1234567890",
    "name": "User Name"
  }
}
```

### Example: Trigger SOS
**Request:**
```bash
POST /api/sos
Content-Type: application/json

{
  "user_id": 1,
  "latitude": 28.6139,
  "longitude": 77.2090,
  "location_name": "Street Name"
}
```

**Response:**
```json
{
  "status": "success",
  "message": "SOS alert triggered",
  "data": {
    "sos_id": 1,
    "user_id": 1,
    "location_lat": 28.6139,
    "location_lng": 77.2090,
    "status": "active",
    "notifications_sent": 2
  }
}
```

### Example: Get Safety Score
**Request:**
```bash
GET /api/safety/score?latitude=28.6139&longitude=77.2090
```

**Response:**
```json
{
  "status": "success",
  "message": "Safety score retrieved",
  "data": {
    "score": 72,
    "risk_level": "moderate",
    "latitude": 28.6139,
    "longitude": 77.2090,
    "factors": {
      "is_night": false,
      "incident_count_7d": 2,
      "incident_count_30d": 5
    }
  }
}
```

## Database Models

### User
- id, email, phone, name, password_hash
- date_of_birth, address, emergency_contact
- is_active, is_verified
- last_location_lat, last_location_lng

### Incident
- id, user_id, title, description
- location_lat, location_lng
- evidence_hash, blockchain_tx_hash, blockchain_stored
- status, severity, is_anonymous

### TrustedContact
- id, user_id, name, phone, email
- relationship, is_active, is_verified
- notify_on_sos, notify_on_incident

### SafetyScore
- id, location_lat, location_lng
- score, risk_level
- incident_count_7d, incident_count_30d
- is_night, hour_of_day

### SOSEvent
- id, user_id, location_lat, location_lng
- status, notifications_sent
- contacted_police, resolved_at

### Notification
- id, user_id, title, message
- notification_type, is_read, is_sent
- sent_via, delivery_timestamp

## Blockchain Integration

### Smart Contract Features
- Store evidence hashes on Ethereum/Polygon
- Immutable record of incidents
- Access control with authorization
- Event logging for verification

### Deployment
```bash
# Configure blockchain in .env
# Then run:
python contracts/deploy.py
```

## ML Safety Scoring

The ML service provides location-based safety scores:

- **Score Range**: 0-100
- **Risk Levels**: safe (80-100), moderate (60-80), risky (40-60), critical (0-40)
- **Factors**: Time of day, historical incidents, location characteristics
- **Fallback**: Heuristic scoring if ML model unavailable

### Training Custom Model
```python
from ml.model import train_mock_model, save_model

model = train_mock_model()  # Replace with your training code
save_model(model)
```

## Testing

Unit tests can be added for each module:
```bash
pytest tests/
pytest tests/ --cov=app  # With coverage
```

## Production Deployment

1. **Set environment to production**:
   ```bash
   FLASK_ENV=production
   ```

2. **Use PostgreSQL** for production database

3. **Run with Gunicorn**:
   ```bash
   gunicorn -w 4 -b 0.0.0.0:5000 "app:create_app()"
   ```

4. **Set up reverse proxy** (Nginx/Apache)

5. **Enable SSL/TLS** certificates

6. **Configure proper logging** and monitoring

7. **Set strong security keys** and secrets

## Security Considerations

- ✅ Password hashing and validation
- ✅ Input validation on all endpoints
- ✅ CORS configuration for frontend
- ✅ SHA-256 hashing for evidence
- ✅ Blockchain immutability for records
- ✅ Error handling without sensitive data exposure
- ⚠️ TODO: Implement JWT authentication tokens
- ⚠️ TODO: Add rate limiting
- ⚠️ TODO: Implement request signing for blockchain operations

## Performance Optimization

- Caching of safety scores
- Database indexing on frequently queried fields
- Connection pooling for database
- Lazy loading of relationships
- Pagination for list endpoints

## Troubleshooting

### "Module not found" errors
```bash
pip install -r requirements.txt
```

### Database issues
```bash
# Reset database
rm suraksha.db
python run.py  # Reinitialize
```

### Blockchain connection failed
- Check BLOCKCHAIN_PROVIDER URL
- Service will fallback to mock mode
- Check network connectivity

### SMS not sending
- Service uses mock SMS if credentials missing
- Check Twilio account and tokens
- Verify phone number format

## Contributing

Guidelines for contribution:
1. Follow PEP 8 style guide
2. Write docstrings for functions
3. Add error handling
4. Test changes thoroughly
5. Update documentation

## License

MIT License - See LICENSE file for details

## Support

For issues and questions:
1. Check logs in `logs/app.log`
2. Review error messages in API responses
3. Check documentation
4. Open an issue with detailed information

## Future Enhancements

- [ ] JWT token-based authentication
- [ ] WebSocket for real-time notifications
- [ ] Advanced ML models with training pipelines
- [ ] Multi-language support
- [ ] Video evidence storage
- [ ] Analytics dashboard
- [ ] Admin panel
- [ ] Advanced threat detection
- [ ] Integration with law enforcement APIs
- [ ] Decentralized storage (IPFS)

## Changelog

### Version 1.0.0 (Initial Release)
- Complete Flask backend
- All core features implemented
- ML safety scoring
- Blockchain integration
- SMS notifications
- Database models
- API documentation

---

**Status**: Production Ready ✓
**Last Updated**: 2024
**Maintainers**: Suraksha Team
