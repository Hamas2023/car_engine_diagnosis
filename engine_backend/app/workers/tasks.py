import logging

from sqlalchemy import select

from app.workers.celery_app import celery_app
from app.core.database import AsyncSessionLocal
from app.models.scan import Scan
from app.services.ml import classify

logger = logging.getLogger(__name__)


def _run(coro):
    """Run an async coroutine from a synchronous Celery task."""
    import asyncio
    loop = asyncio.new_event_loop()
    try:
        return loop.run_until_complete(coro)
    finally:
        loop.close()


@celery_app.task(
    bind=True,
    name="app.workers.tasks.run_analysis",
    max_retries=2,
    default_retry_delay=10,
    soft_time_limit=120,
    time_limit=150,
)
def run_analysis(self, scan_id: str):
    logger.info("Starting analysis | scan_id=%s", scan_id)

    async def _pipeline():
        async with AsyncSessionLocal() as db:
            scan = await db.scalar(select(Scan).where(Scan.id == scan_id))
            if not scan:
                logger.error("Scan %s not found", scan_id)
                return

            scan.status = "processing"
            await db.commit()

            try:
                # ── classify() returns PredictionResult ──────────────────────
                # result.label      → display name  e.g. "Bearing Fault"
                # result.confidence → raw 0-1 float (results.py ×100 for Flutter)
                # result.details    → { severity, what_it_means,
                #                       recommended_actions, all_scores }
                result = classify(scan.audio_data)

                scan.status     = "completed"
                scan.label      = result.label       # stored as display name
                scan.confidence = result.confidence  # stored as 0-1
                scan.details    = result.details     # full dict saved to DB

                logger.info(
                    "Done | scan_id=%s label=%s confidence=%.2f severity=%s",
                    scan_id,
                    result.label,
                    result.confidence,
                    result.details.get("severity"),
                )

            except Exception as exc:
                logger.exception("Failed | scan_id=%s", scan_id)
                scan.status        = "failed"
                scan.error_message = str(exc)
                try:
                    raise self.retry(exc=exc)
                except self.MaxRetriesExceededError:
                    pass

            finally:
                await db.commit()

    _run(_pipeline())