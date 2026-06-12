<<<<<<< HEAD
# Diagnosis The Car — Full Project

## Project Structure
```
full_project/
├── diagnosis_the_car/     ← Flutter app
└── engine_backend/        ← FastAPI + CNN backend
    └── ml_model/
        └── car_diagnostics_cnn.h5   ✅ Already placed here
```

---

## Prerequisites (install once)

| Tool | Version | Download |
|------|---------|---------|
| Python | 3.11 (not 3.12) | https://www.python.org/downloads/ |
| Flutter | 3.x | https://docs.flutter.dev/get-started/install |
| Redis | latest | See below |
| VS Code | latest | https://code.visualstudio.com |

### Redis install
- **Windows**: Download from https://github.com/microsoftarchive/redis/releases → run `redis-server`
- **Mac**: `brew install redis && brew services start redis`
- **Linux**: `sudo apt install redis-server && sudo service redis start`

---

## STEP 1 — Backend Setup (engine_backend/)

Open VS Code → File → Open Folder → select `engine_backend/`

### 1a. Create virtual environment
```bash
# In VS Code terminal (Ctrl+`)
python -m venv venv

# Activate it:
# Windows:
venv\Scripts\activate
# Mac/Linux:
source venv/bin/activate
```

### 1b. Install dependencies
```bash
pip install -r requirements.txt
```

> **No GPU?** Open `requirements.txt` and swap:
> - Comment out `tensorflow==2.16.1`
> - Uncomment `# tensorflow-cpu==2.16.1`
> CPU version is identical for inference, just lighter.

### 1c. Verify model is in place
```
engine_backend/ml_model/car_diagnostics_cnn.h5   ← must exist
```
The model is already included in this zip. ✅

### 1d. Start Redis (separate terminal or background)
```bash
redis-server
```

### 1e. Start FastAPI (Terminal 1)
```bash
uvicorn app.main:app --reload --port 8000
```
Open http://localhost:8000/docs — you should see the Swagger page.

### 1f. Start Celery worker (Terminal 2 — same venv activated)
```bash
celery -A app.workers.celery_app worker --loglevel=info --pool=solo
```
`--pool=solo` is required on Windows. On Mac/Linux you can omit it.

---

## STEP 2 — Flutter App Setup (diagnosis_the_car/)

Open a NEW VS Code window → File → Open Folder → select `diagnosis_the_car/`

### 2a. Install Flutter packages
```bash
flutter pub get
```

### 2b. Run on Chrome (recommended for development)
```bash
flutter run -d chrome
```

### 2c. Run on Android emulator
The base URL in `lib/services/api_service.dart` is already set to `localhost:8000`.
For Android emulator change it to `http://10.0.2.2:8000`.

---

## STEP 3 — Full Flow Test
1. ✅ Redis running
2. ✅ FastAPI running → http://localhost:8000/health returns `{"status":"ok"}`
3. ✅ Celery worker running
4. ✅ Flutter running in Chrome
5. Tap mic → record engine sound → tap stop → wait for result

---

## Troubleshooting

| Error | Cause | Fix |
|-------|-------|-----|
| `FileNotFoundError: car_diagnostics_cnn.h5` | Model not found | Check `engine_backend/ml_model/car_diagnostics_cnn.h5` exists |
| `ModuleNotFoundError: tensorflow` | venv not activated | Run `venv\Scripts\activate` then retry |
| `Cannot connect to Redis` | Redis not running | Start `redis-server` first |
| `Upload failed: localhost:8000` | FastAPI not running | Run uvicorn command (Step 1e) |
| Celery task stays `pending` | Celery worker not running | Run celery command (Step 1f) |
| `pip install tensorflow fails` | Wrong Python version | Must use Python 3.11, not 3.12 |
| CORS error in Chrome | — | Already handled; CORS is open |
| Mic not working in Chrome | Browser blocked mic | Click the lock icon in Chrome → allow microphone |
| Flutter web can't read file | blob URL issue | This is fixed in this version ✅ |

---

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| POST | `/analyze` | Upload audio → returns `job_id` |
| GET | `/results/{job_id}` | Poll for result (pending/processing/completed/failed) |
| GET | `/history` | List past scans |
| GET | `/health` | Health check |

---

## VS Code Tips

- Install the **Flutter** and **Python** extensions in VS Code
- Use **two VS Code windows** — one for backend, one for Flutter
- In the backend window: set Python interpreter to `./venv` (Ctrl+Shift+P → "Select Interpreter")
=======
# car_engine_diagnosis
>>>>>>> e4a11b5c11d6ecf5d38a85bb84ad8ae4a3228e53
