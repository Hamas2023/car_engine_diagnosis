from __future__ import annotations
import io
import logging
import os
from dataclasses import dataclass
from functools import lru_cache
from pathlib import Path

import numpy as np

from app.core.config import get_settings

logger = logging.getLogger(__name__)
settings = get_settings()

# ── Label map — must match the order your model was trained on ───────────────
# These are the 4 classes shown in the Flutter app's Class Labels card.
# If your model outputs in a different order, reorder this list to match.
LABELS = [
    "normal",
    "bearing_fault",
    "gear_fault",
    "imbalance_fault",
]

# ── Fallback for any label index outside the list ───────────────────────────
DEFAULT_META = {
    "display":             "Unknown condition",
    "severity":            "warning",
    "what_it_means":       ["The model detected an anomaly but classification is uncertain."],
    "recommended_actions": ["Consult a mechanic for further diagnosis."],
}

# ── Per-label metadata ───────────────────────────────────────────────────────
# display      → shown as the sub-headline in ResultScreen
# severity     → controls icon colour: "normal" | "warning" | "critical"
# what_it_means       → List[str] bullet points ("What this means" section)
# recommended_actions → List[str] bullet points ("Recommended actions" section)
LABEL_META = {
    "normal": {
        "display":             "Normal",
        "severity":            "normal",
        "what_it_means": [
            "The vibration pattern is consistent with normal operation.",
        ],
        "recommended_actions": [
            "No immediate action required. Continue regular monitoring.",
        ],
    },

    "bearing_fault": {
        "display":             "Bearing Fault",
        "severity":            "critical",
        "what_it_means": [
            "The model detected a pattern associated with Bearing Fault.",
            "Worn or damaged bearings cause irregular vibration signatures.",
        ],
        "recommended_actions": [
            "Inspect the bearing and consider replacement if necessary.",
            "Stop the machine if vibration is severe to avoid further damage.",
            "Schedule a full bearing inspection at the earliest opportunity.",
        ],
    },

    "gear_fault": {
        "display":             "Gear Fault",
        "severity":            "critical",
        "what_it_means": [
            "The model detected a pattern associated with Gear Fault.",
            "Misalignment or tooth damage can produce this vibration profile.",
        ],
        "recommended_actions": [
            "Check gearbox alignment and lubrication.",
            "Inspect gear teeth for wear or pitting.",
            "Consult a technician if the fault persists after re-lubrication.",
        ],
    },

    "imbalance_fault": {
        "display":             "Imbalance Fault",
        "severity":            "warning",
        "what_it_means": [
            "The model detected a rotational imbalance pattern.",
            "Uneven mass distribution causes periodic vibration at shaft frequency.",
        ],
        "recommended_actions": [
            "Check rotational components for imbalance and re-calibrate.",
            "Inspect for loose components or accumulated debris on rotating parts.",
            "Perform dynamic balancing if the issue persists.",
        ],
    },
}


@dataclass
class PredictionResult:
    label:      str    # display name  e.g. "Bearing Fault"
    confidence: float  # raw 0-1 probability (results.py converts to 0-100)
    details:    dict   # severity, what_it_means, recommended_actions, all_scores


@lru_cache(maxsize=1)
def _load_model():
    """Load the .h5 Keras model once and cache in memory."""
    import tensorflow as tf  # type: ignore

    current_dir = os.path.dirname(os.path.abspath(__file__))
    model_path  = os.path.join(
        current_dir, "..", "..", "ml_model", "car_diagnostics_cnn.h5"
    )
    model_path = Path(os.path.normpath(model_path))

    if not model_path.exists():
        raise FileNotFoundError(
            f"Model file not found at: {model_path}\n"
            "Place car_diagnostics_cnn.h5 inside engine_backend/ml_model/"
        )

    logger.info("Loading model from %s", model_path)
    model = tf.keras.models.load_model(str(model_path))
    logger.info(
        "Model loaded — input shape: %s, output shape: %s",
        model.input_shape,
        model.output_shape,
    )
    return model


def _preprocess(audio_bytes: bytes) -> np.ndarray:
    """
    Convert raw audio bytes → mel spectrogram ready for the CNN.
    Output shape: (1, 128, 128, 1)
    """
    import librosa  # type: ignore

    y, sr = librosa.load(
        io.BytesIO(audio_bytes),
        sr=settings.SAMPLE_RATE,
        mono=True,
        duration=settings.MAX_AUDIO_DURATION_SEC,
    )

    # Trim leading/trailing silence
    y, _ = librosa.effects.trim(y, top_db=20)

    # Mel spectrogram (128 mel bins)
    mel_spec = librosa.feature.melspectrogram(
        y=y, sr=sr, n_mels=128, hop_length=512, n_fft=2048
    )

    # Log scale (dB) then normalise to [0, 1]
    log_mel = librosa.power_to_db(mel_spec, ref=np.max)
    log_mel = (log_mel - log_mel.min()) / (log_mel.max() - log_mel.min() + 1e-8)

    # Pad / truncate to exactly 128 time frames
    max_frames = 128
    if log_mel.shape[1] < max_frames:
        log_mel = np.pad(log_mel, ((0, 0), (0, max_frames - log_mel.shape[1])))
    else:
        log_mel = log_mel[:, :max_frames]

    # (1, 128, 128, 1)
    return log_mel[np.newaxis, :, :, np.newaxis].astype(np.float32)


def classify(audio_bytes: bytes) -> PredictionResult:
    """Full pipeline: preprocess → predict → enrich with metadata."""
    model    = _load_model()
    features = _preprocess(audio_bytes)
    probs    = model.predict(features, verbose=0)[0]

    num_classes = len(probs)
    logger.info("Model output: %d classes, probs: %s", num_classes, probs)
    print(f"[DEBUG] Model outputs {num_classes} classes: {probs}")

    idx  = int(np.argmax(probs))
    conf = float(probs[idx])

    # Safely resolve label + metadata
    if idx < len(LABELS):
        label_key = LABELS[idx]
        meta      = LABEL_META.get(label_key, DEFAULT_META)
    else:
        label_key = f"class_{idx}"
        meta      = DEFAULT_META
        logger.warning(
            "Model predicted class index %d but LABELS only has %d items",
            idx, len(LABELS),
        )

    # Build per-class score dict
    all_scores = {
        (LABELS[i] if i < len(LABELS) else f"class_{i}"): round(float(p), 4)
        for i, p in enumerate(probs)
    }

    details = {
        "severity":            meta["severity"],
        "what_it_means":       meta["what_it_means"],
        "recommended_actions": meta["recommended_actions"],
        "all_scores":          all_scores,
    }

    return PredictionResult(
        label=meta["display"],   # human-readable display name
        confidence=conf,         # raw 0-1 (results.py ×100 for Flutter)
        details=details,
    )