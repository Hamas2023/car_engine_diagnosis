from fastapi import APIRouter, Depends, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select

from app.core.database import get_db
from app.models.scan import Scan

router = APIRouter()


@router.get("/{job_id}")
async def get_result(job_id: str, db: AsyncSession = Depends(get_db)):
    scan = await db.scalar(select(Scan).where(Scan.job_id == job_id))
    if not scan:
        raise HTTPException(404, "Scan not found")

    # ── Extract nested fields from details (populated by ml.py → tasks.py) ──
    details = scan.details or {}

    return {
        # ── Core fields (used by Flutter AnalysisResult model) ──────────────
        "status":        scan.status,                              # "completed" | "processing" | "failed"
        "label":         scan.label,                              # e.g. "Bearing Fault"
        "confidence":    round((scan.confidence or 0.0) * 100, 2),# convert 0-1 → 0-100 for Flutter
        "severity":      details.get("severity", "warning"),      # "normal" | "warning" | "critical"
        "whatItMeans":   details.get("what_it_means", []),        # List[str]
        "actions":       details.get("recommended_actions", []),  # List[str]

        # ── Extra fields (useful for history / debugging) ────────────────────
        "scan_id":       scan.id,
        "job_id":        scan.job_id,
        "all_scores":    details.get("all_scores", {}),
        "error_message": scan.error_message,
        "created_at":    scan.created_at.isoformat(),
        "updated_at":    scan.updated_at.isoformat(),
    }