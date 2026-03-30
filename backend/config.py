"""
Application configuration for the Suraksha backend.
"""

from __future__ import annotations

import json
import os
from pathlib import Path


BASE_DIR = Path(__file__).resolve().parent


def _load_contract_metadata() -> dict:
    abi_path = BASE_DIR / "contracts" / "deployment.json"
    if not abi_path.exists():
        return {}

    try:
        with abi_path.open("r", encoding="utf-8") as file:
            return json.load(file)
    except (OSError, ValueError, TypeError):
        return {}


CONTRACT_METADATA = _load_contract_metadata()


class Config:
    DEBUG = False
    TESTING = False

    SECRET_KEY = os.getenv("SECRET_KEY", "suraksha-dev-secret")
    SQLALCHEMY_DATABASE_URI = os.getenv(
        "DATABASE_URL",
        f"sqlite:///{(BASE_DIR / 'instance' / 'suraksha.db').as_posix()}",
    )
    SQLALCHEMY_TRACK_MODIFICATIONS = False

    API_PREFIX = "/api"
    CORS_ORIGINS = [origin.strip() for origin in os.getenv("CORS_ORIGINS", "*").split(",")]
    LOG_LEVEL = os.getenv("LOG_LEVEL", "INFO")

    TWILIO_ACCOUNT_SID = os.getenv("TWILIO_ACCOUNT_SID", "")
    TWILIO_AUTH_TOKEN = os.getenv("TWILIO_AUTH_TOKEN", "")
    TWILIO_PHONE = os.getenv("TWILIO_PHONE", "")

    BLOCKCHAIN_NETWORK = os.getenv(
        "BLOCKCHAIN_NETWORK",
        CONTRACT_METADATA.get("network", "polygon-amoy"),
    )
    BLOCKCHAIN_PROVIDER = os.getenv(
        "BLOCKCHAIN_PROVIDER",
        CONTRACT_METADATA.get("rpc_url", "https://rpc-amoy.polygon.technology/"),
    )
    POLYGON_CHAIN_ID = int(os.getenv("POLYGON_CHAIN_ID", str(CONTRACT_METADATA.get("chain_id", 80002))))
    CONTRACT_ADDRESS = os.getenv("CONTRACT_ADDRESS", CONTRACT_METADATA.get("contract_address", ""))
    CONTRACT_ABI = CONTRACT_METADATA.get("abi", [])
    ETHEREUM_ACCOUNT = os.getenv("ETHEREUM_ACCOUNT", "")
    ETHEREUM_PRIVATE_KEY = os.getenv("ETHEREUM_PRIVATE_KEY", "")

    ML_MODEL_PATH = os.getenv(
        "ML_MODEL_PATH",
        str((BASE_DIR / "ml" / "model.pkl").resolve()),
    )
    SAFETY_CACHE_TTL_MINUTES = int(os.getenv("SAFETY_CACHE_TTL_MINUTES", "30"))
    SAFETY_INCIDENT_RADIUS_KM = float(os.getenv("SAFETY_INCIDENT_RADIUS_KM", "2.0"))


class DevelopmentConfig(Config):
    DEBUG = True


class TestingConfig(Config):
    TESTING = True
    SQLALCHEMY_DATABASE_URI = "sqlite:///:memory:"


class ProductionConfig(Config):
    pass


def get_config(config_name: str | None = None):
    env = (config_name or os.getenv("FLASK_ENV", "development")).lower()
    mapping = {
        "development": DevelopmentConfig,
        "testing": TestingConfig,
        "production": ProductionConfig,
    }
    return mapping.get(env, DevelopmentConfig)
