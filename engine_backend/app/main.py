from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from contextlib import asynccontextmanager
from app.core.database import Base, engine
from app.routers import analyze, results, history


@asynccontextmanager
async def lifespan(app: FastAPI):
    async with engine.begin() as conn:
        await conn.run_sync(Base.metadata.create_all)
    yield
    await engine.dispose()


app = FastAPI(
    title="Diagnosis The Car — API",
    version="1.0.0",
    description="Engine sound analysis backend powered by CNN model",
    lifespan=lifespan,
)

# ── CORS — allow Flutter Web (Chrome) to call this API ───────────────────────
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],        # lock to your domain in production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(analyze.router, prefix="/analyze", tags=["analyze"])
app.include_router(results.router, prefix="/results", tags=["results"])
app.include_router(history.router, prefix="/history", tags=["history"])


@app.get("/health", tags=["health"])
async def health():
    return {"status": "ok", "model": "car_diagnostics_cnn.h5"}
