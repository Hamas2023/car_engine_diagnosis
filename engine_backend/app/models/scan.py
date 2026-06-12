import uuid
from datetime import datetime, timezone
from typing import Optional
from sqlalchemy import String, Float, DateTime, JSON
from sqlalchemy.orm import Mapped, mapped_column
from app.core.database import Base


class Scan(Base):
    __tablename__ = "scans"

    id:             Mapped[str]            = mapped_column(String(36), primary_key=True,
                                                default=lambda: str(uuid.uuid4()))
    job_id:         Mapped[str]            = mapped_column(String(36), unique=True,
                                                nullable=False, index=True,
                                                default=lambda: str(uuid.uuid4()))
    audio_filename: Mapped[str]            = mapped_column(String(255), nullable=False)
    audio_data:     Mapped[Optional[bytes]]= mapped_column(nullable=True)   # store raw bytes in SQLite
    duration_sec:   Mapped[Optional[float]]= mapped_column(Float, nullable=True)

    # pending | processing | completed | failed
    status:         Mapped[str]            = mapped_column(String(32),  default="pending")

    # ML result
    label:          Mapped[Optional[str]]  = mapped_column(String(128), nullable=True)
    confidence:     Mapped[Optional[float]]= mapped_column(Float,       nullable=True)
    details:        Mapped[Optional[dict]] = mapped_column(JSON,        nullable=True)
    error_message:  Mapped[Optional[str]]  = mapped_column(String(512), nullable=True)

    created_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True), default=lambda: datetime.now(timezone.utc))
    updated_at: Mapped[datetime] = mapped_column(
        DateTime(timezone=True),
        default=lambda:  datetime.now(timezone.utc),
        onupdate=lambda: datetime.now(timezone.utc))
