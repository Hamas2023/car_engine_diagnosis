from fastapi import APIRouter, Depends, Query
from sqlalchemy.ext.asyncio import AsyncSession
from sqlalchemy import select, func
from app.core.database import get_db
from app.models.scan import Scan

router = APIRouter()


@router.get("")
async def get_history(
    page:      int = Query(default=1,  ge=1),
    page_size: int = Query(default=20, ge=1, le=100),
    db: AsyncSession = Depends(get_db),
):
    offset = (page - 1) * page_size

    # Fix 1: count only completed scans (was counting ALL scans before)
    total = await db.scalar(
        select(func.count(Scan.id)).where(Scan.status == "completed")
    )

    scans = (await db.scalars(
        select(Scan)
        .where(Scan.status == "completed")
        .order_by(Scan.created_at.desc())
        .offset(offset)
        .limit(page_size)
    )).all()

    return {
        "items": [
            {
                "scan_id":        s.id,
                "label":          s.label or "Unknown",
                "confidence":     round((s.confidence or 0.0) * 100, 2),  # Fix 2: 0-1 → 0-100
                "status":         s.details.get("severity", "normal") if s.details else "normal",
                "audio_filename": s.audio_filename or "",
                "created_at":     s.created_at.isoformat(),
            }
            for s in scans
        ],
        "total":     total,
        "page":      page,
        "page_size": page_size,
    }


# ── TEMPORARY DEBUG — remove before production ───────────────────────────────
# Open in browser: http://localhost:8000/history/debug
# Shows ALL scans so you can see why history might be empty:
#   status = "processing" stuck  → restart Celery worker
#   status = "failed"            → check the "error" field
#   status = "pending" stuck     → check Redis/Celery is running
#   status = "completed" but empty list → label/confidence is null
@router.get("/debug")
async def debug_all_scans(db: AsyncSession = Depends(get_db)):
    scans = (await db.scalars(
        select(Scan).order_by(Scan.created_at.desc()).limit(50)
    )).all()

    return {
        "total_in_db": len(scans),
        "scans": [
            {
                "scan_id":    s.id,
                "job_id":     s.job_id,
                "status":     s.status,
                "label":      s.label,
                "confidence": s.confidence,
                "error":      s.error_message,
                "created_at": s.created_at.isoformat(),
            }
            for s in scans
        ],
    }