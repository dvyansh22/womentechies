"""
ML model compatibility helpers.
"""

from __future__ import annotations

import pickle
from pathlib import Path

from ml.safety_model import get_full_safety_analysis, train_model


def train_mock_model():
    return train_model()


def save_model(model, path: str | None = None):
    if model is None:
        return

    if path is None:
        path = Path(__file__).resolve().parent / "model.pkl"
    else:
        path = Path(path)

    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("wb") as file:
        pickle.dump(model, file)


def load_or_create_model(path: str | None = None):
    if path:
        model_path = Path(path)
        if model_path.exists():
            try:
                with model_path.open("rb") as file:
                    return pickle.load(file)
            except Exception:
                return train_model()
    return train_model()


def predict(data: dict):
    return get_full_safety_analysis(
        int(data.get("incidents", 3)),
        int(data.get("hour", 18)),
        int(data.get("crowd", 5)),
        int(data.get("lighting", 1)),
        int(data.get("weekend", 0)),
        data.get("area", "unknown"),
    )
