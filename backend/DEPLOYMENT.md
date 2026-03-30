# Suraksha Backend - Deployment Guide

Complete guide for deploying Suraksha backend to production.

## Pre-Deployment Checklist

### Security
- [ ] Change all SECRET_KEY and JWT_SECRET_KEY values
- [ ] Use strong database passwords
- [ ] Enable HTTPS with valid SSL certificates
- [ ] Configure restricted CORS origins (not *)
- [ ] Review and restrict API rate limits
- [ ] Enable request logging and monitoring
- [ ] Implement JWT authentication properly
- [ ] Review error handling (no sensitive data in responses)
- [ ] Set up WAF (Web Application Firewall)

### Database
- [ ] Migrate from SQLite to PostgreSQL
- [ ] Set up automated backups

- [ ] Configure connection pooling
- [ ] Enable database encryption
- [ ] Test database recovery process

### Infrastructure
- [ ] Acquire domain name
- [ ] Obtain SSL certificates (Let's Encrypt)
- [ ] Set up reverse proxy (Nginx or Apache)
- [ ] Configure firewall rules
- [ ] Set up CDN (optional)
- [ ] Configure DDoS protection

### Monitoring
- [ ] Set up error tracking (Sentry, Rollbar)
- [ ] Configure log aggregation (ELK Stack)
- [ ] Set up uptime monitoring
- [ ] Configure alerting
- [ ] Enable performance monitoring

## Deployment Options

### Option 1: Heroku (Easiest)

```bash
# 1. Install Heroku CLI
# https://devcenter.heroku.com/articles/heroku-cli

# 2. Create Procfile
echo "web: gunicorn -w 4 -b 0.0.0.0:\$PORT 'app:create_app()'" > Procfile

# 3. Create runtime.txt
echo "python-3.11.0" > runtime.txt

# 4. Deploy
heroku create suraksha-api
heroku addons:create heroku-postgresql:hobby-dev
heroku config:set FLASK_ENV=production
git push heroku main

# 5. Initialize database
heroku run python init.py
```

### Option 2: AWS (EC2 + RDS)

```bash
# 1. Launch EC2 instance
# - Ubuntu 22.04 LTS
# - t3.medium or larger
# - Security group: Allow 80, 443, 22

# 2. Connect to instance
ssh -i key.pem ubuntu@instance-ip

# 3. Install dependencies
sudo apt-get update
sudo apt-get install -y python3-pip python3-venv nginx postgresql-client git

# 4. Clone repository
git clone https://github.com/user/suraksha-backend.git
cd suraksha-backend

# 5. Set up virtual environment
python3 -m venv venv
source venv/bin/activate
pip install -r requirements.txt

# 6. Configure environment
cp .env.example .env
nano .env  # Edit with production values
echo "DATABASE_URL=postgresql://user:pass@rds-endpoint:5432/suraksha" >> .env

# 7. Initialize database
python init.py

# 8. Start Gunicorn
gunicorn -w 4 -b 127.0.0.1:8000 'app:create_app()'

# 9. Configure Nginx reverse proxy
# (See Nginx configuration below)

# 10. Set up SSL with Let's Encrypt
sudo apt-get install -y certbot python3-certbot-nginx
sudo certbot certonly --nginx -d api.suraksha.example.com
```

### Option 3: Docker + Kubernetes

```dockerfile
# Create Dockerfile
FROM python:3.11-slim

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . .

ENV FLASK_ENV=production
EXPOSE 5000

CMD ["gunicorn", "-w", "4", "-b", "0.0.0.0:5000", "app:create_app()"]
```

```bash
# Build and push to registry
docker build -t suraksha-api:1.0.0 .
docker tag suraksha-api:1.0.0 registry.example.com/suraksha-api:1.0.0
docker push registry.example.com/suraksha-api:1.0.0

# Deploy to Kubernetes
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
```

### Option 4: DigitalOcean App Platform

```yaml
# app.yaml
name: suraksha-api
services:
- name: api
  github:
    repo: user/suraksha-backend
    branch: main
  build_command: pip install -r requirements.txt && python init.py
  run_command: gunicorn -w 4 'app:create_app()'
  http_port: 5000
  envs:
  - key: FLASK_ENV
    value: production
  - key: DATABASE_URL
    scope: RUN_AND_BUILD_TIME
    value: ${db.connection_string}
databases:
- name: db
  engine: PG
  version: "14"
```

## Production Configuration

### Environment Variables

```bash
# .env (Production)
FLASK_ENV=production
FLASK_DEBUG=False
FLASK_HOST=0.0.0.0
FLASK_PORT=5000

# Database
DATABASE_URL=postgresql://user:password@db-host:5432/suraksha

# Security
SECRET_KEY=generate-with-secrets.token_urlsafe(32)
JWT_SECRET_KEY=generate-with-secrets.token_urlsafe(32)

# CORS - Restrict to your frontend domains
CORS_ORIGINS=https://app.example.com,https://web.example.com

# Twilio
TWILIO_ACCOUNT_SID=your-production-sid
TWILIO_AUTH_TOKEN=your-production-token
TWILIO_PHONE=+1234567890

# Blockchain
BLOCKCHAIN_PROVIDER=https://mainnet.infura.io/v3/YOUR-PROJECT-ID
CONTRACT_ADDRESS=0x...production-contract...
ETHEREUM_ACCOUNT=0x...production-account...
ETHEREUM_PRIVATE_KEY=0x...production-key...

# Logging
LOG_LEVEL=WARNING
LOG_FILE=/var/log/suraksha/app.log
```

### Nginx Configuration

```nginx
# /etc/nginx/sites-available/suraksha

upstream gunicorn {
    server 127.0.0.1:8000;
}

server {
    listen 80;
    server_name api.example.com;
    
    # Redirect to HTTPS
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name api.example.com;
    
    # SSL Certificates
    ssl_certificate /etc/letsencrypt/live/api.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/api.example.com/privkey.pem;
    
    # SSL Configuration
    ssl_protocols TLSv1.2 TLSv1.3;
    ssl_ciphers HIGH:!aNULL:!MD5;
    ssl_prefer_server_ciphers on;
    
    # Security Headers
    add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header X-Frame-Options "DENY" always;
    add_header X-XSS-Protection "1; mode=block" always;
    
    # Gzip Compression
    gzip on;
    gzip_types text/plain application/json;
    gzip_min_length 1000;
    
    # Proxy Settings
    client_max_body_size 50M;
    proxy_read_timeout 60s;
    proxy_connect_timeout 60s;
    
    location / {
        proxy_pass http://gunicorn;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
    
    # Logging
    access_log /var/log/nginx/suraksha_access.log;
    error_log /var/log/nginx/suraksha_error.log;
}
```

### Systemd Service File

```ini
# /etc/systemd/system/suraksha.service

[Unit]
Description=Suraksha Backend API
After=network.target

[Service]
User=suraksha
WorkingDirectory=/opt/suraksha/backend
Environment="PATH=/opt/suraksha/backend/venv/bin"
ExecStart=/opt/suraksha/backend/venv/bin/gunicorn \
    -w 4 \
    -b 127.0.0.1:8000 \
    --timeout 60 \
    --access-logfile /var/log/suraksha/access.log \
    --error-logfile /var/log/suraksha/error.log \
    'app:create_app()'

Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
```

Enable and start:
```bash
sudo systemctl enable suraksha
sudo systemctl start suraksha
sudo systemctl status suraksha
```

## Database Setup (PostgreSQL)

### Create Database

```sql
-- Connect as superuser
CREATE DATABASE suraksha OWNER suraksha;
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Grant privileges
GRANT ALL PRIVILEGES ON DATABASE suraksha TO suraksha;
\c suraksha
GRANT ALL PRIVILEGES ON SCHEMA public TO suraksha;
```

### Environment Variable

```bash
# Production DATABASE_URL
DATABASE_URL=postgresql://suraksha:password@localhost:5432/suraksha
```

## Performance Optimization

### 1. Enable Caching

```python
# Add Redis caching
from flask_caching import Cache

cache = Cache(app, config={'CACHE_TYPE': 'redis'})

@app.route('/api/safety/score')
@cache.cached(timeout=300)  # Cache for 5 minutes
def get_safety_score():
    ...
```

### 2. Enable Connection Pooling

```python
# In config.py
SQLALCHEMY_ENGINE_OPTIONS = {
    'pool_size': 20,
    'pool_recycle': 3600,
    'pool_pre_ping': True,
}
```

### 3. Database Optimization

```sql
-- Create indexes
CREATE INDEX idx_users_email ON users(email);
CREATE INDEX idx_incidents_user_id ON incidents(user_id);
CREATE INDEX idx_incidents_status ON incidents(status);
CREATE INDEX idx_sos_user_id ON sos_events(user_id);
CREATE INDEX idx_notifications_user_id ON notifications(user_id);
```

### 4. Async Tasks

```python
# Add Celery for background tasks
from celery import Celery

celery = Celery(app.name, broker='redis://localhost:6379')

@celery.task
def send_sms_async(phone, message):
    sms_service.send_sms(phone, message)

@celery.task
def store_on_blockchain_async(complaint_id, hash_value):
    blockchain_service.store_evidence(complaint_id, hash_value)
```

## Monitoring & Logging

### Sentry Integration

```python
# In app/__init__.py
import sentry_sdk
from sentry_sdk.integrations.flask import FlaskIntegration

if not app.debug:
    sentry_sdk.init(
        dsn="https://key@sentry.io/project-id",
        integrations=[FlaskIntegration()]
    )
```

### Log Aggregation (ELK Stack)

```python
# Configure logging to send to Logstash
import logging
from pythonjsonlogger import jsonlogger

logHandler = logging.StreamHandler()
formatter = jsonlogger.JsonFormatter()
logHandler.setFormatter(formatter)
logger = logging.getLogger()
logger.addHandler(logHandler)
```

## Backup Strategy

### Database Backups

```bash
#!/bin/bash
# backup_db.sh - Daily database backup

BACKUP_DIR="/backups/suraksha"
DATE=$(date +\%Y\%m\%d_\%H\%M\%S)

mkdir -p $BACKUP_DIR

pg_dump -h localhost -U suraksha suraksha | \
gzip > $BACKUP_DIR/suraksha_$DATE.sql.gz

# Keep only last 30 days
find $BACKUP_DIR -mtime +30 -delete
```

Add to crontab:
```bash
0 2 * * * /opt/suraksha/backup_db.sh
```

## Load Testing

```bash
# Using Apache Bench
ab -n 1000 -c 10 http://localhost:5000/api/

# Using Locust
pip install locust

# Create locustfile.py
from locust import HttpUser, task

class APIUser(HttpUser):
    @task
    def get_safety_score(self):
        self.client.get("/api/safety/score?latitude=28.6&longitude=77.2")

# Run test
locust -f locustfile.py --host=http://localhost:5000
```

## Continuous Integration/Deployment

### GitHub Actions Example

```yaml
# .github/workflows/deploy.yml
name: Deploy to Production

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v2
      
      - name: Set up Python
        uses: actions/setup-python@v2
        with:
          python-version: '3.11'
      
      - name: Install dependencies
        run: |
          pip install -r requirements.txt
          pip install -r requirements-dev.txt
      
      - name: Run tests
        run: pytest tests/
      
      - name: Deploy
        env:
          DEPLOY_KEY: ${{ secrets.DEPLOY_KEY }}
        run: |
          # Deploy steps
          ssh -i $DEPLOY_KEY user@host 'cd /opt/suraksha && git pull && systemctl restart suraksha'
```

## Health Checks

```python
# Add to your app
@app.route('/health')
def health_check():
    from app.database.db import db
    try:
        db.session.execute('SELECT 1')
        return {'status': 'healthy', 'database': 'ok'}, 200
    except:
        return {'status': 'unhealthy', 'database': 'error'}, 503
```

## Scaling

### Horizontal Scaling

1. **Load Balancer**: Use Nginx, HAProxy, or cloud load balancer
2. **Multiple Instances**: Run multiple Gunicorn processes
3. **Shared Database**: Use managed PostgreSQL service
4. **Shared Cache**: Use Redis cluster
5. **Static Files**: Use CDN for assets

### Example with HAProxy

```
global
    maxconn 4096

defaults
    mode http
    timeout connect 5000ms
    timeout client 50000ms
    timeout server 50000ms

frontend api_frontend
    bind *:80
    default_backend api_backend

backend api_backend
    balance roundrobin
    server api1 server1:8000 check
    server api2 server2:8000 check
    server api3 server3:8000 check
```

## Troubleshooting

### High Memory Usage
```bash
# Check process memory
ps aux | grep gunicorn

# Restart service
systemctl restart suraksha
```

### Database Connection Issues
```python
# Check connection pool
from flask import current_app
print(current_app.config['SQLALCHEMY_ENGINE_OPTIONS'])
```

### SSL Certificate Renewal
```bash
# Automatic renewal with certbot
sudo systemctl enable certbot-renew
sudo certbot renew --dry-run
```

## Maintenance Windows

```bash
#!/bin/bash
# maintenance.sh

# Enable maintenance mode
echo "1" > /var/www/maintenance_mode

# Backup database
pg_dump -h localhost -U suraksha suraksha > backup.sql

# Update code
git pull origin main
pip install -r requirements.txt

# Run migrations
python init.py

# Restart service
systemctl restart suraksha

# Disable maintenance mode
echo "0" > /var/www/maintenance_mode
```

## Security Checklist - Final

- [ ] All secrets stored in environment variables
- [ ] Database encrypted at rest
- [ ] HTTPS enabled with valid certificate
- [ ] Firewall configured (only allow 443, 80)
- [ ] Regular security updates applied
- [ ] SQL injection protection verified
- [ ] XSS protection enabled (headers)
- [ ] CSRF protection in place
- [ ] Rate limiting configured
- [ ] Monitoring and alerting active
- [ ] Backup system tested
- [ ] Incident response plan ready

---

**Your backend is now production-ready!** 🚀
