"""
ML inference wrappers used by the backend service layer.
"""

from __future__ import annotations

from datetime import datetime

import pandas as pd

from ml.model import load_or_create_model


class SafetyScoreInference:
    def __init__(self, model_path: str | None = None):
        self.model_path = model_path
        self.model = load_or_create_model(model_path)

    def predict(self, *args):
        if len(args) == 1 and isinstance(args[0], dict):
            return self._predict_from_dict(args[0])

        if len(args) == 4:
            lat, lng, when, incident_count = args
            return self._predict_for_service(lat, lng, when, incident_count)

        raise TypeError("predict() expects either a data dict or (lat, lng, when, incident_count).")

    def _predict_from_dict(self, data: dict):
        hour = int(data.get("hour", datetime.utcnow().hour))
        incidents = int(data.get("incidents", 3))
        crowd = int(data.get("crowd", 5))
        lighting = int(data.get("lighting", 1))
        weekend = int(data.get("weekend", 0))
        area = data.get("area", "unknown")

        features = pd.DataFrame(
            [
                {
                    "incidents": incidents,
                    "hour": hour,
                    "crowd": crowd,
                    "lighting": lighting,
                    "weekend": weekend,
                }
            ]
        )
        score = self.model.predict(features)[0]

        adjusted = score
        if hour >= 21:
            adjusted -= 10
        if incidents > 5:
            adjusted -= 15
        if lighting == 0:
            adjusted -= 10

        adjusted = max(0, min(100, int(adjusted)))
        return {
            "score": adjusted,
            "risk": "Safe" if adjusted > 70 else "Moderate" if adjusted > 40 else "High Risk",
            "area": area,
            "source": "ml_model",
        }

    def _predict_for_service(self, lat: float, lng: float, when: datetime, incident_count: int):
        hour = when.hour
        crowd = 5
        lighting = 0 if hour >= 20 or hour <= 5 else 1
        weekend = 1 if when.weekday() >= 5 else 0

        features = pd.DataFrame(
            [
                {
                    "incidents": incident_count,
                    "hour": hour,
                    "crowd": crowd,
                    "lighting": lighting,
                    "weekend": weekend,
                }
            ]
        )
        score = self.model.predict(features)[0]

        if hour >= 21:
            score -= 10
        if incident_count > 5:
            score -= 15
        if lighting == 0:
            score -= 10

        return {
            "score": int(max(0, min(100, score))),
            "source": "ml_model",
            "lat": lat,
            "lng": lng,
        }
