"""
Safety score service with ML and heuristic fallback.
"""

from __future__ import annotations

from datetime import datetime, timedelta

from app.database.db import db
from app.models import Incident, SafetyScore
from ml.inference import SafetyScoreInference


class MLService:
    def __init__(self, config):
        self.config = config
        self.model_path = _cfg(config, "ML_MODEL_PATH")
        self.cache_ttl_minutes = int(_cfg(config, "SAFETY_CACHE_TTL_MINUTES", 30))
        self.radius_km = float(_cfg(config, "SAFETY_INCIDENT_RADIUS_KM", 2.0))
        self.inference = SafetyScoreInference(self.model_path)

    def get_safety_score(self, lat: float, lng: float, when: datetime | None = None) -> dict:
        when = when or datetime.utcnow()
        cached = self._get_cached(lat, lng)
        if cached:
            return cached

        incident_count = self._historical_incident_count(lat, lng)
        ml_result = self.inference.predict(lat, lng, when, incident_count)
        score = max(0, min(100, int(ml_result["score"])))
        risk_level = _risk_level(score)

        record = SafetyScore(
            latitude=lat,
            longitude=lng,
            score=score,
            risk_level=risk_level,
            historical_incidents=incident_count,
            source=ml_result["source"],
        )
        db.session.add(record)
        db.session.commit()

        return {
            "score": score,
            "risk_level": risk_level,
            "lat": lat,
            "lng": lng,
            "time": when.isoformat(),
            "historical_incidents": incident_count,
            "source": ml_result["source"],
        }

    def _get_cached(self, lat: float, lng: float):
        cutoff = datetime.utcnow() - timedelta(minutes=self.cache_ttl_minutes)
        cached = (
            SafetyScore.query.filter(SafetyScore.created_at >= cutoff)
            .order_by(SafetyScore.created_at.desc())
            .all()
        )
        for item in cached:
            if _distance_km(lat, lng, item.latitude, item.longitude) <= 0.25:
                return {
                    "score": item.score,
                    "risk_level": item.risk_level,
                    "lat": lat,
                    "lng": lng,
                    "time": datetime.utcnow().isoformat(),
                    "historical_incidents": item.historical_incidents,
                    "source": f"{item.source}_cache",
                }
        return None

    def _historical_incident_count(self, lat: float, lng: float) -> int:
        incidents = Incident.query.all()
        count = 0
        for incident in incidents:
            if incident.latitude is None or incident.longitude is None:
                continue
            if _distance_km(lat, lng, incident.latitude, incident.longitude) <= self.radius_km:
                count += 1
        return count


def _risk_level(score: int) -> str:
    if score >= 80:
        return "low"
    if score >= 60:
        return "moderate"
    if score >= 40:
        return "high"
    return "critical"


def _distance_km(lat1: float, lng1: float, lat2: float, lng2: float) -> float:
    from math import atan2, cos, radians, sin, sqrt

    earth_radius_km = 6371
    d_lat = radians(lat2 - lat1)
    d_lng = radians(lng2 - lng1)
    a = sin(d_lat / 2) ** 2 + cos(radians(lat1)) * cos(radians(lat2)) * sin(d_lng / 2) ** 2
    return 2 * earth_radius_km * atan2(sqrt(a), sqrt(1 - a))


def _cfg(config, key: str, default=None):
    if hasattr(config, key):
        return getattr(config, key)
    return config.get(key, default)
