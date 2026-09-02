# 🚗 Diagnosis The Car — AI-Powered Engine Diagnosis

An AI-powered car engine diagnostic system that analyzes **engine sounds** to identify potential vehicle problems. The system combines a **Flutter application**, **FastAPI backend**, **Celery background processing**, **Redis job management**, and a **CNN machine-learning model** to provide asynchronous engine-sound analysis.

---

## 📌 Overview

**Diagnosis The Car** allows users to record an engine sound through a mobile/web application and submit the recording to an AI diagnostic engine.

The system processes the audio asynchronously and returns the diagnostic result to the Flutter application.

### Core Flow

```text
┌──────────────────────┐
│     Flutter App      │
│  Record Engine Sound │
└──────────┬───────────┘
           │
           │ Audio Upload
           ▼
┌──────────────────────┐
│     FastAPI API      │
│      /analyze        │
└──────────┬───────────┘
           │
           │ Create Job
           ▼
┌──────────────────────┐
│        Redis         │
│    Message Broker    │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│   Celery Worker      │
│ Background Analysis  │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│      CNN Model       │
│ car_diagnostics_cnn  │
└──────────┬───────────┘
           │
           │ Diagnostic Result
           ▼
┌──────────────────────┐
│     FastAPI API      │
│   /results/{job_id}  │
└──────────┬───────────┘
           │
           ▼
┌──────────────────────┐
│     Flutter App      │
│ Display Diagnosis    │
└──────────────────────┘
```

---

# ✨ Features

* 🎙️ Record engine sounds directly from the application
* 🤖 CNN-based engine sound classification
* 📱 Flutter frontend
* ⚡ FastAPI backend
* 🔄 Asynchronous background processing with Celery
* 📨 Redis message broker
* 📊 Job-based analysis workflow
* 🔍 Diagnostic result polling
* 📜 Scan history
* ❤️ Backend health monitoring
* 🌐 Flutter Web support
* 📱 Android emulator support
* 🔌 REST API architecture
* 🧩 Modular backend structure

---

# 🏗️ Project Architecture

The project is divided into two major applications:

```text
full_project/
│
├── diagnosis_the_car/
│   └── Flutter Application
│
└── engine_backend/
    │
    ├── app/
    │   ├── main.py
    │   ├── workers/
    │   │   └── celery_app.py
    │   └── ...
    │
    ├── ml_model/
    │   └── car_diagnostics_cnn.h5
    │
    ├── requirements.txt
    └── ...
```

### Frontend

```text
Flutter
   │
   ├── Audio Recording
   ├── API Communication
   ├── Job Status Polling
   ├── Diagnostic Results
   └── Scan History
```

### Backend

```text
FastAPI
   │
   ├── REST API
   ├── Audio Upload
   ├── Job Creation
   └── Result Retrieval
          │
          ▼
       Redis
          │
          ▼
       Celery
          │
          ▼
      CNN Model
```

---

# 🧠 Machine Learning

The diagnostic engine uses a **Convolutional Neural Network (CNN)** trained for engine-sound classification.

The trained model is stored at:

```text
engine_backend/ml_model/car_diagnostics_cnn.h5
```

The backend loads the model and performs inference when a Celery task processes an uploaded engine recording.

> **Note:** The model provides an AI-based classification and should be treated as a diagnostic assistance tool rather than a replacement for professional mechanical inspection.

---

# 🛠️ Technology Stack

## Frontend

| Technology       | Purpose                          |
| ---------------- | -------------------------------- |
| Flutter          | Cross-platform application       |
| Dart             | Application programming language |
| REST API         | Backend communication            |
| Chrome           | Web development/testing          |
| Android Emulator | Mobile development/testing       |

## Backend

| Technology  | Purpose                     |
| ----------- | --------------------------- |
| Python 3.11 | Backend runtime             |
| FastAPI     | REST API framework          |
| Celery      | Background task processing  |
| Redis       | Message broker/job queue    |
| TensorFlow  | Machine-learning inference  |
| CNN         | Engine-sound classification |
| Uvicorn     | ASGI server                 |

## Development

| Tool    | Purpose                 |
| ------- | ----------------------- |
| VS Code | Development environment |
| Git     | Version control         |
| GitHub  | Source-code hosting     |
| Pytest  | Backend testing         |

---

# ⚙️ Requirements

Before running the project, install:

* **Python 3.11**
* **Flutter 3.x**
* **Redis**
* **VS Code**
* **Git**

> Python 3.11 is recommended for the current TensorFlow environment.

---

# 🚀 Installation & Setup

## 1. Clone the Repository

```bash
git clone https://github.com/Hamas2023/car_engine_diagnosis.git

cd car_engine_diagnosis
```

---

# 🔧 Backend Setup

Navigate to the backend:

```bash
cd engine_backend
```

## Create Virtual Environment

### Windows

```bash
python -m venv venv
```

Activate it:

```bash
venv\Scripts\activate
```

### macOS / Linux

```bash
python3 -m venv venv
```

Activate:

```bash
source venv/bin/activate
```

---

## Install Dependencies

```bash
pip install -r requirements.txt
```

---

# 🧠 Verify the ML Model

Make sure the trained model exists:

```text
engine_backend/
└── ml_model/
    └── car_diagnostics_cnn.h5
```

If the model is missing, the backend will not be able to perform inference.

---

# 🔴 Start Redis

Redis must be running before starting Celery.

### Windows

Start:

```bash
redis-server
```

### macOS

```bash
brew install redis
brew services start redis
```

### Linux

```bash
sudo apt install redis-server
sudo service redis start
```

---

# ⚡ Start FastAPI

From the `engine_backend` directory:

```bash
uvicorn app.main:app --reload --port 8000
```

The API will be available at:

```text
http://localhost:8000
```

### Swagger API Documentation

Open:

```text
http://localhost:8000/docs
```

FastAPI automatically provides interactive API documentation.

---

# 🔄 Start Celery Worker

Open another terminal.

Activate the same virtual environment and navigate to:

```text
engine_backend/
```

Then run:

### Windows

```bash
celery -A app.workers.celery_app worker --loglevel=info --pool=solo
```

### macOS / Linux

```bash
celery -A app.workers.celery_app worker --loglevel=info
```

### Why `--pool=solo` on Windows?

Celery's multiprocessing behavior differs on Windows. The solo execution pool provides a simpler and more compatible worker configuration for local Windows development.

---

# 📱 Flutter Setup

Open another terminal and navigate to:

```bash
cd diagnosis_the_car
```

Install Flutter dependencies:

```bash
flutter pub get
```

---

# 🌐 Run on Chrome

For web development:

```bash
flutter run -d chrome
```

The application will communicate with:

```text
http://localhost:8000
```

---

# 📱 Run on Android Emulator

For an Android emulator, `localhost` refers to the emulator itself rather than your development computer.

Change the backend URL in:

```text
lib/services/api_service.dart
```

from:

```text
http://localhost:8000
```

to:

```text
http://10.0.2.2:8000
```

Then run:

```bash
flutter run
```

---

# 🔄 Complete System Workflow

Once all services are running:

```text
1. Start Redis
       ↓
2. Start FastAPI
       ↓
3. Start Celery Worker
       ↓
4. Start Flutter
       ↓
5. Record Engine Sound
       ↓
6. Upload Audio
       ↓
7. FastAPI Creates Job
       ↓
8. Celery Processes Job
       ↓
9. CNN Performs Inference
       ↓
10. Result Stored
       ↓
11. Flutter Polls Job
       ↓
12. Diagnostic Result Displayed
```

---

# 🔌 API Endpoints

| Method | Endpoint            | Description                                    |
| ------ | ------------------- | ---------------------------------------------- |
| `POST` | `/analyze`          | Upload engine audio and create an analysis job |
| `GET`  | `/results/{job_id}` | Retrieve the status/result of an analysis job  |
| `GET`  | `/history`          | Retrieve previous scans                        |
| `GET`  | `/health`           | Check backend health                           |

---

# 🩺 Health Check

After starting FastAPI, verify:

```text
GET /health
```

Expected response:

```json
{
  "status": "ok"
}
```

---

# 📊 Job Processing States

An analysis job can move through the following states:

```text
PENDING
   │
   ▼
PROCESSING
   │
   ├──────────────► FAILED
   │
   ▼
COMPLETED
```

The Flutter application uses the `job_id` returned by `/analyze` to retrieve the processing status and final result.

---

# 🧪 Testing

Run the backend test suite from the backend environment:

```bash
pytest -v
```

For a specific test:

```bash
pytest tests/<test_file>.py -v
```

---

# 🐛 Troubleshooting

| Problem                                     | Possible Cause              | Solution                          |
| ------------------------------------------- | --------------------------- | --------------------------------- |
| `FileNotFoundError: car_diagnostics_cnn.h5` | ML model missing            | Verify the model path             |
| `ModuleNotFoundError: tensorflow`           | Wrong environment           | Activate the virtual environment  |
| `Cannot connect to Redis`                   | Redis is not running        | Start `redis-server`              |
| Upload fails                                | FastAPI is not running      | Start Uvicorn                     |
| Job remains `PENDING`                       | Celery worker is stopped    | Start the Celery worker           |
| TensorFlow installation fails               | Unsupported Python version  | Use Python 3.11                   |
| CORS error in Chrome                        | Browser/API configuration   | Verify backend CORS configuration |
| Microphone unavailable                      | Browser permission denied   | Allow microphone access in Chrome |
| Android cannot reach API                    | Incorrect localhost address | Use `10.0.2.2:8000`               |

---

# 🔐 Security Notes

Before deploying this project publicly:

* Never commit `.env` files containing secrets.
* Keep API keys and credentials outside the source code.
* Add sensitive files to `.gitignore`.
* Restrict CORS origins in production.
* Use HTTPS in production.
* Add authentication and authorization where required.
* Validate uploaded audio files.
* Apply upload-size limits.
* Do not expose internal infrastructure publicly.
* Use production-grade Redis configuration.
* Store production configuration through environment variables.

---

# 🗂️ Recommended `.gitignore`

Make sure your repository ignores development and sensitive files such as:

```gitignore
# Python
__pycache__/
*.py[cod]
*.pyo

# Virtual environment
venv/
.venv/

# Environment variables
.env
.env.*

# IDE
.vscode/
.idea/

# Flutter
.dart_tool/
.flutter-plugins
.flutter-plugins-dependencies
build/

# Python tooling
.pytest_cache/
.mypy_cache/

# OS
.DS_Store
Thumbs.db
```

---

# 🖥️ Development Environment

The recommended development setup uses two VS Code windows:

### Backend

```text
engine_backend/
```

Run:

```text
Redis
FastAPI
Celery
```

### Frontend

```text
diagnosis_the_car/
```

Run:

```bash
flutter run -d chrome
```

---

# 📈 Future Improvements

Potential future enhancements include:

* 🔊 Advanced audio preprocessing
* 🎵 Spectrogram-based feature extraction
* 🧠 Improved CNN/Deep Learning architecture
* 📊 Confidence scores
* 🩺 More detailed diagnostic explanations
* 🚘 Vehicle make/model support
* 📱 Production Android/iOS deployment
* 🔐 User authentication
* ☁️ Cloud deployment
* 📦 Docker-based deployment
* 🗄️ Persistent production database
* 📈 Analytics dashboard
* 🔔 Diagnostic notifications
* 🧪 Expanded automated testing
* 🚀 CI/CD pipeline

---

# ⚠️ Disclaimer

Diagnosis The Car is an **AI-assisted engine sound analysis system** intended for research, development, and diagnostic assistance.

AI predictions should not be considered a definitive mechanical diagnosis. Vehicle owners should consult a qualified automotive technician for professional inspection and repair decisions.

---

# 👨‍💻 Development

Built as an AI + mobile + backend engineering project combining:

```text
Flutter
   +
FastAPI
   +
Celery
   +
Redis
   +
TensorFlow
   +
CNN
```

---

# 📄 License

Add your preferred open-source license before distributing the project publicly.

For example:

```text
MIT License
```

---

## ⭐ Project Status

**Development / Prototype**

The core architecture supports:

* Flutter client
* FastAPI REST API
* Redis job queue
* Celery background processing
* CNN-based engine sound analysis
* Asynchronous result retrieval
* Scan history
