from pydantic_settings import BaseSettings
from functools import lru_cache
from pathlib import Path


class Settings(BaseSettings):
    APP_ENV: str = "development"

    # Database — SQLite, no setup needed
    DATABASE_URL: str = "sqlite+aiosqlite:///./diagnosis.db"

    # Redis / Celery
    REDIS_URL:             str = "redis://localhost:6379/0"
    CELERY_BROKER_URL:     str = "redis://localhost:6379/0"
    CELERY_RESULT_BACKEND: str = "redis://localhost:6379/1"

    # ML model — absolute path resolved from this file so it works
    # regardless of where uvicorn is started from
    MODEL_PATH: str = str(
        Path(__file__).resolve().parents[3] / "ml_model" / "car_diagnostics_cnn.h5"
    )

    SAMPLE_RATE:            int = 22050
    MAX_AUDIO_DURATION_SEC: int = 30
    MAX_FILE_SIZE_MB:       int = 50

    class Config:
        env_file = ".env"


@lru_cache()
def get_settings() -> Settings:
    return Settings()
