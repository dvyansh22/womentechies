"""
Flask application factory.
"""

from __future__ import annotations

import logging

from flask import Flask
from flask_cors import CORS

from app.database.db import init_db
from app.routes import auth_bp, contacts_bp, incident_bp, notifications_bp, safety_bp, sos_bp
from app.services import BlockchainService, LocationService, MLService, NotificationService, SMSService
from config import get_config


def create_app(config_name: str | None = None):
    app = Flask(__name__)
    app.config.from_object(get_config(config_name))

    _configure_logging(app)
    CORS(app, resources={r"/api/*": {"origins": app.config["CORS_ORIGINS"]}})
    init_db(app)
    _init_services(app)
    _register_blueprints(app)
    _register_error_handlers(app)

    @app.get("/health")
    def health():
        return {"status": "healthy", "service": "suraksha-backend"}, 200

    @app.get("/api")
    def api_root():
        return {
            "status": "success",
            "message": "Suraksha backend is running.",
            "data": {"name": "Suraksha API", "version": "1.0.0"},
        }, 200

    return app


def _init_services(app: Flask):
    app.sms_service = SMSService(app.config)
    app.notification_service = NotificationService(app.config, app.sms_service)
    app.location_service = LocationService()
    app.blockchain_service = BlockchainService(app.config)
    app.ml_service = MLService(app.config)


def _register_blueprints(app: Flask):
    for blueprint in [auth_bp, sos_bp, incident_bp, safety_bp, contacts_bp, notifications_bp]:
        app.register_blueprint(blueprint)


def _register_error_handlers(app: Flask):
    @app.errorhandler(404)
    def not_found(_error):
        return {"status": "error", "message": "Resource not found.", "data": None}, 404

    @app.errorhandler(500)
    def server_error(error):
        app.logger.exception("Unhandled server error: %s", error)
        return {"status": "error", "message": "Internal server error.", "data": None}, 500


def _configure_logging(app: Flask):
    level_name = str(app.config.get("LOG_LEVEL", "INFO")).upper()
    logging.basicConfig(
        level=getattr(logging, level_name, logging.INFO),
        format="%(asctime)s %(levelname)s %(name)s %(message)s",
    )
