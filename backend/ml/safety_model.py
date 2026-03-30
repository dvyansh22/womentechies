"""
Lightweight safety scoring model helpers.
"""

from __future__ import annotations

from pathlib import Path

import pandas as pd
from sklearn.linear_model import LinearRegression


DATA_PATH = Path(__file__).resolve().parent / "data.csv"
FEATURE_COLUMNS = ["incidents", "hour", "crowd", "lighting", "weekend"]
TARGET_COLUMN = "score"


def _load_training_frame() -> pd.DataFrame:
    data = pd.read_csv(DATA_PATH)

    for column in FEATURE_COLUMNS + [TARGET_COLUMN]:
        data[column] = pd.to_numeric(data[column], errors="coerce")

    data = data.dropna(subset=FEATURE_COLUMNS + [TARGET_COLUMN]).copy()
    for column in FEATURE_COLUMNS + [TARGET_COLUMN]:
        data[column] = data[column].astype(float)

    return data


def train_model():
    data = _load_training_frame()
    model = LinearRegression()
    model.fit(data[FEATURE_COLUMNS], data[TARGET_COLUMN])
    return model


MODEL = train_model()


def predict_safety(incidents, hour, crowd, lighting, weekend):
    input_data = pd.DataFrame(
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
    score = MODEL.predict(input_data)[0]
    return float(score)


def adjust_score(score, hour, incidents, lighting):
    if hour >= 21:
        score -= 10
    if incidents > 5:
        score -= 15
    if lighting == 0:
        score -= 10
    return max(0, min(100, score))


def get_risk_level(score):
    if score > 70:
        return "Safe"
    if score > 40:
        return "Moderate"
    return "High Risk"


def get_color(score):
    if score < 40:
        return "red"
    if score < 75:
        return "yellow"
    return "green"


def time_risk_pattern(hour, weekend):
    if weekend and hour >= 22:
        return "Very High Risk"
    if hour >= 21:
        return "High Risk"
    if hour >= 18:
        return "Moderate Risk"
    return "Low Risk"


def predict_future_risk(hour):
    if hour >= 21:
        return "High Risk Expected"
    return "Normal"


AREA_RISK_DB = {
    "bus_stop_A": 70,
    "station_B": 40,
    "market_area": 60,
    "residential_zone": 30,
}


def get_area_risk(area):
    return AREA_RISK_DB.get(area, 50)


def generate_advice(score):
    if score < 30:
        return "Avoid this route. Choose an alternative path."
    if score < 60:
        return "Stay alert. Prefer traveling with others."
    return "Safe to travel."


def get_full_safety_analysis(incidents, hour, crowd, lighting, weekend, area):
    base_score = predict_safety(incidents, hour, crowd, lighting, weekend)
    adjusted_score = adjust_score(base_score, hour, incidents, lighting)

    return {
        "score": int(adjusted_score),
        "risk": get_risk_level(adjusted_score),
        "color": get_color(adjusted_score),
        "time_pattern": time_risk_pattern(hour, weekend),
        "area_risk": get_area_risk(area),
        "prediction": predict_future_risk(hour),
        "advice": generate_advice(adjusted_score),
    }
