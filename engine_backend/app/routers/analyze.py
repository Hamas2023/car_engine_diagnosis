import uuid
from typing import Annotated

from fastapi import APIRouter, Depends, File, UploadFile, HTTPException
from sqlalchemy.ext.asyncio import AsyncSession

from app.core.database import get_db
from app.core.config import get_settings
from app.models.scan import Scan
from app.workers.tasks import run_analysis

settings = get_settings()
router   = APIRouter()

ALLOWED_TYPES = {
    "audio/wav", "audio/x-wav", "audio/mpeg",
    "audio/mp4", "audio/m4a", "audio/x-m4a", "audio/ogg",
    "application/octet-stream",   # some browsers send this for wav
}


@router.post("")
async def analyze_audio(
    file: Annotated[UploadFile, File(description="Engine audio (.wav/.m4a/.mp3)")],
    db:   AsyncSession = Depends(get_db),
):
    # Validate size
    contents = await file.read()
    if len(contents) > settings.MAX_FILE_SIZE_MB * 1024 * 1024:
        raise HTTPException(413, f"File too large. Max {settings.MAX_FILE_SIZE_MB} MB")

    scan_id = str(uuid.uuid4())
    job_id  = str(uuid.uuid4())

    # Save scan to DB — audio stored as bytes in SQLite
    scan = Scan(
        id=scan_id,
        job_id=job_id,
        audio_filename=file.filename or "recording.wav",
        audio_data=contents,
        status="pending",
    )
    db.add(scan)
    await db.commit()

    # Queue the ML job
    run_analysis.apply_async(args=[scan_id], task_id=job_id)

    return {
        "job_id":  job_id,
        "scan_id": scan_id,
        "status":  "pending",
        "message": "Audio received. Poll /results/{job_id} for updates.",
    }
