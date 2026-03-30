"""Routes package."""
from .auth import auth_bp
from .sos import sos_bp
from .incident import incident_bp
from .safety import safety_bp
from .contacts import contacts_bp
from .notifications import notifications_bp

__all__ = [
    'auth_bp',
    'sos_bp',
    'incident_bp',
    'safety_bp',
    'contacts_bp',
    'notifications_bp',
]
