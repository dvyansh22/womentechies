# Suraksha Backend - Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Step 1: Install Dependencies
```bash
cd backend
python -m venv venv
source venv/bin/activate  # Windows: venv\Scripts\activate
pip install -r requirements.txt
```

### Step 2: Initialize Backend
```bash
python init.py
```

This will:
- Create database tables
- Initialize ML model
- Create sample test data
- Set up logs directory

### Step 3: Start Server
```bash
python run.py
```

The server will start at: **http://localhost:5000**

### Step 4: Test the API

#### Test Endpoint
```bash
curl http://localhost:5000/health
# Returns: {"status": "healthy"}
```

#### Register User
```bash
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "phone": "+1234567890",
    "name": "John Doe",
    "password": "password123"
  }'
```

#### Login
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{
    "email": "user@example.com",
    "password": "password123"
  }'
```

#### Get Safety Score
```bash
curl "http://localhost:5000/api/safety/score?latitude=28.6139&longitude=77.2090"
```

#### Trigger SOS
```bash
curl -X POST http://localhost:5000/api/sos \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": 1,
    "latitude": 28.6139,
    "longitude": 77.2090,
    "location_name": "Current Location"
  }'
```

## 📋 Sample Login Credentials

Created during initialization:
- **Email**: demo@example.com
- **Password**: demo123

## 🔧 Configuration

Create/edit `.env` file:

```bash
# Essential Settings
FLASK_ENV=development
FLASK_DEBUG=True
FLASK_PORT=5000

# Database (default: SQLite)
DATABASE_URL=sqlite:///suraksha.db

# Security Keys (change in production!)
SECRET_KEY=your-secret-key-here
JWT_SECRET_KEY=your-jwt-secret-here

# Optional: Twilio SMS
TWILIO_ACCOUNT_SID=your-account-sid
TWILIO_AUTH_TOKEN=your-auth-token

# Optional: Blockchain
BLOCKCHAIN_PROVIDER=https://rpc-mumbai.maticvigil.com
CONTRACT_ADDRESS=0x...
ETHEREUM_ACCOUNT=0x...
ETHEREUM_PRIVATE_KEY=0x...
```

## 📊 API Endpoints Overview

### Auth
- `POST /api/auth/register` - Create account
- `POST /api/auth/login` - Login
- `GET /api/auth/profile?user_id=1` - Get profile
- `PUT /api/auth/profile?user_id=1` - Update profile

### Emergency SOS
- `POST /api/sos` - Trigger emergency alert
- `POST /api/sos/{id}/resolve` - Resolve SOS
- `GET /api/sos/user/{user_id}` - Get SOS history
- `GET /api/sos/{id}` - Get SOS details

### Incident Reporting
- `POST /api/report` - Report incident
- `GET /api/report/{id}` - Get incident
- `GET /api/report/user/{user_id}` - Get incidents
- `PUT /api/report/{id}/status` - Update status

### Safety Scoring
- `GET /api/safety/score?latitude=X&longitude=Y` - Get score
- `GET /api/safety/scores/area?lat_min=X...` - Area scores
- `GET /api/safety/risk/level` - Risk statistics
- `GET /api/safety/high-risk-zones` - High-risk areas

### Contacts
- `POST /api/contacts` - Add contact
- `GET /api/contacts/user/{user_id}` - List contacts
- `PUT /api/contacts/{id}` - Update contact
- `DELETE /api/contacts/{id}` - Remove contact

### Notifications
- `GET /api/notifications/user/{user_id}` - Get notifications
- `POST /api/notifications/{id}/read` - Mark read
- `DELETE /api/notifications/{id}` - Delete

## 🧪 Testing with cURL

### Complete SOS Flow
```bash
# 1. Create user
USER_ID=$(curl -s -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{
    "email": "test@example.com",
    "phone": "+9876543210",
    "name": "Test User",
    "password": "test123"
  }' | jq -r '.data.user_id')

# 2. Add trusted contact
curl -X POST http://localhost:5000/api/contacts \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": '${USER_ID}',
    "name": "Emergency Contact",
    "phone": "+1111111111",
    "notify_on_sos": true
  }'

# 3. Trigger SOS
curl -X POST http://localhost:5000/api/sos \
  -H "Content-Type: application/json" \
  -d '{
    "user_id": '${USER_ID}',
    "latitude": 28.6139,
    "longitude": 77.2090,
    "location_name": "Emergency Location"
  }'

# 4. Check notifications
curl http://localhost:5000/api/notifications/user/${USER_ID}
```

## 📊 Project Statistics

### Code Files
- 6 API route modules
- 5 service modules  
- 6 database models
- 3 utility modules
- Full Flask application structure

### Features Implemented
✅ User Authentication
✅ SOS Emergency System
✅ Incident Reporting with Hashing
✅ ML Safety Scoring
✅ Blockchain Integration (Ethereum/Polygon)
✅ SMS Notifications (Twilio)
✅ Trusted Contacts Management
✅ Notification System
✅ Location Tracking
✅ Error Handling & Validation
✅ CORS Support
✅ Comprehensive Logging

### Database Models
- User (with location tracking)
- Incident (with blockchain fields)
- TrustedContact
- SafetyScore
- SOSEvent
- Notification

## 🐛 Troubleshooting

### "ModuleNotFoundError: No module named 'app'"
```bash
# Make sure you're in the backend directory
cd backend
python run.py
```

### Port Already in Use
```bash
# Change port in .env or run command
FLASK_PORT=8000 python run.py
```

### Database Error
```bash
# Reset database
rm suraksha.db
python init.py
```

### SMS/Blockchain Errors (Expected)
- SMS works in mock mode if Twilio creds not provided
- Blockchain works in mock mode if provider unavailable
- Check logs in `logs/suraksha.log`

## 📚 Documentation

- **README.md** - Full documentation
- **API.md** - Detailed API specs
- **DEPLOYMENT.md** - Production deployment

## 🔐 Security Notes

⚠️ **For Development Only:**
- Default SECRET_KEY is unsafe
- Password hashing uses SHA-256 (use bcrypt in production)
- Mock SMS/Blockchain fallback only for dev

✅ **Production Checklist:**
- [ ] Change all SECRET_KEY values
- [ ] Use strong database passwords
- [ ] Enable HTTPS/SSL
- [ ] Configure proper CORS origins
- [ ] Set up rate limiting
- [ ] Enable request logging
- [ ] Use Postgres for database
- [ ] Deploy behind reverse proxy
- [ ] Implement JWT authentication
- [ ] Set up monitoring/alerting

## 🚀 Next Steps

1. **Customize** - Update branding, messages, rules
2. **Test** - Run full test suite
3. **Integrate** - Connect Flutter frontend
4. **Deploy** - Use Gunicorn + Nginx
5. **Monitor** - Set up error tracking
6. **Scale** - Add caching, async tasks

## 📞 Support

Issues?
1. Check `logs/suraksha.log`
2. Review error response messages
3. Verify `.env` configuration
4. Check README.md documentation
5. Open an issue on GitHub

---

**Ready to go!** 🎉

Start the server: `python run.py`

Happy coding! 💪
