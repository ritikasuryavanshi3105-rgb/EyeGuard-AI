
# EyeGuard-AI 👁️

**AI-Powered Eye Disease Detection & Retinal Health Analysis**

EyeGuard-AI is an AI-powered eye health application that analyzes retinal fundus images to identify patterns associated with common eye diseases. The project combines a **Flutter application**, **FastAPI backend**, and a fine-tuned **EfficientNetB0 deep-learning model**, with additional explainability and reporting features.

> **Medical Disclaimer:** EyeGuard-AI is an educational and research project. Its predictions are not a medical diagnosis and should not replace examination or advice from a qualified eye-care professional.

---

## ✨ Features

* 🩺 **AI Eye Disease Detection** — Analyze retinal images using a fine-tuned EfficientNetB0 model.
* 📊 **Confidence Scores** — Display the model's predicted class and confidence.
* 🔍 **Explainable AI** — Generate Grad-CAM visualizations to help interpret model predictions.
* 📱 **Flutter Application** — User-friendly cross-platform interface for scanning and viewing results.
* ⚡ **FastAPI Backend** — REST API for image analysis and application services.
* 📋 **Scan History** — Store and review previous scan results.
* 📄 **PDF Reports** — Generate downloadable reports containing scan information and results.
* 🤖 **AI Assistant** — Chat interface for answering project/eye-health-related educational questions.
* 📚 **Disease Information** — Educational information about supported eye conditions.
* 🏠 **Health Dashboard** — Overview of scans, results, and eye-health information.

---

## 🧠 Supported Conditions

The current model supports **8 classes**:

| Class            | Description                                           |
| ---------------- | ----------------------------------------------------- |
| Normal           | Normal retinal appearance                             |
| Diabetes         | Patterns associated with diabetic retinopathy         |
| Glaucoma         | Patterns associated with glaucoma                     |
| Cataract         | Patterns associated with cataract                     |
| Age Degeneration | Age-related macular changes                           |
| Hypertension     | Patterns associated with hypertensive retinal changes |
| Myopia           | Patterns associated with myopia                       |
| Others           | Other/atypical retinal patterns                       |

---

## 🏗️ Technology Stack

### Frontend

* Flutter
* Dart
* Material UI

### Backend

* Python
* FastAPI
* Uvicorn
* Pydantic

### AI / Machine Learning

* TensorFlow 2.21
* Keras
* EfficientNetB0
* OpenCV
* NumPy
* scikit-learn
* Grad-CAM

### Additional Services

* PDF generation with ReportLab
* SQLite/SQLAlchemy-based application services
* AI chat integration
* Git/GitHub

---

## 📁 Project Structure

```text
EyeGuard-AI/
│
├── android/                  # Android Flutter project
├── ios/                      # iOS Flutter project
├── linux/                    # Linux Flutter project
├── macos/                    # macOS Flutter project
├── windows/                  # Windows Flutter project
│
├── assets/
│   └── images/               # Application assets and logo
│
├── backend/
│   ├── main.py               # FastAPI application and API endpoints
│   ├── model_service.py      # AI model loading, prediction and Grad-CAM
│   ├── chat_service.py       # AI assistant/chat functionality
│   ├── history_service.py    # Scan history management
│   ├── pdf_service.py        # PDF report generation
│   └── test_backend.py       # Backend tests
│
├── lib/
│   ├── main.dart              # Flutter application entry point
│   ├── models/                # Application data models
│   ├── screens/               # Flutter application screens
│   ├── services/              # API and application services
│   ├── theme/                 # Application theme
│   ├── utils/                 # Constants and utilities
│   └── widgets/               # Reusable UI components
│
├── src/                       # Web/demo interface
│   ├── components/
│   ├── data/
│   ├── types/
│   └── App.tsx
│
├── test/                      # Flutter tests
├── requirements.txt           # Python dependencies
├── pubspec.yaml                # Flutter dependencies
├── .env.example                # Environment-variable template
├── .gitignore                  # Git ignore configuration
└── README.md                   # Project documentation
```

---

## ⚙️ Prerequisites

Make sure the following are installed:

* **Git**
* **Python 3.10+**
* **Flutter SDK**
* **Dart SDK** (included with Flutter)
* A code editor such as **VS Code** or Android Studio

Check your installations:

```powershell
git --version
python --version
flutter --version
```

---

## 🚀 Installation

### 1. Clone the repository

```powershell
git clone https://github.com/ritikasuryavanshi3105-rgb/EyeGuard-AI.git
cd EyeGuard-AI
```

### 2. Create a Python virtual environment

```powershell
python -m venv .venv
```

Activate it on Windows PowerShell:

```powershell
.\.venv\Scripts\Activate.ps1
```

If PowerShell blocks script execution, open a suitable terminal or configure the execution policy according to your system's security requirements.

### 3. Install Python dependencies

```powershell
pip install -r requirements.txt
```

### 4. Install Flutter dependencies

```powershell
flutter pub get
```

---

## 🔐 Environment Configuration

Create your local environment file from the provided template:

```powershell
Copy-Item .env.example .env
```

Then open `.env` and add the required API keys or configuration values.

**Never commit `.env` to GitHub.** The repository's `.gitignore` is configured to exclude environment files while keeping `.env.example` available as a template.

---

## 🤖 Model Setup

The application expects the trained EyeGuard model to be available locally.

The backend searches for the fine-tuned EfficientNetB0 model in the configured model locations.

Expected model:

```text
EyeGuard_EfficientNetB0_finetuned_best.keras
```

Because trained model files can be large, model files (`*.keras`) are intentionally excluded from Git using `.gitignore`.

Place your trained model in the expected local model directory and make sure the model path used by `backend/model_service.py` matches your local setup.

---

## ▶️ Running the Application

EyeGuard-AI consists of a **FastAPI backend** and **Flutter frontend**.

### Start the backend

From the project root:

```powershell
python -m uvicorn backend.main:app --reload
```

The API will normally be available at:

```text
http://127.0.0.1:8000
```

FastAPI's interactive API documentation can be opened at:

```text
http://127.0.0.1:8000/docs
```

### Run the Flutter application

In another terminal:

```powershell
flutter run
```

Select your available device, emulator, or desktop target.

---

## 🔬 Using EyeGuard-AI

A typical workflow is:

1. Launch the EyeGuard-AI application.
2. Open the **Scan** section.
3. Select or capture a retinal/fundus image.
4. Submit the image for analysis.
5. The FastAPI backend processes the image.
6. The EfficientNetB0 model generates a prediction.
7. View the predicted condition and confidence score.
8. View the AI explanation/Grad-CAM visualization when available.
9. Save the result to scan history.
10. Generate a PDF report if required.

---

## 🧪 Backend Testing

Run the backend tests with:

```powershell
pytest backend/test_backend.py
```

You can also check the API manually through:

```text
http://127.0.0.1:8000/docs
```

---

## 🔌 API Overview

The FastAPI backend provides endpoints for application functionality including:

| Endpoint        | Purpose                                  |
| --------------- | ---------------------------------------- |
| `GET /health`   | Check backend and model status           |
| `POST /predict` | Analyze a retinal image                  |
| `POST /chat`    | Interact with the AI assistant           |
| Other endpoints | History and report-related functionality |

For the complete, automatically generated API specification, run the backend and open:

```text
http://127.0.0.1:8000/docs
```

---

## 📈 AI Model

EyeGuard-AI uses **EfficientNetB0** as its baseline architecture and a fine-tuned version for the final application.

The model pipeline includes:

```text
Retinal Image
      ↓
Image Preprocessing
      ↓
EfficientNetB0
      ↓
Feature Extraction
      ↓
Classification Layer
      ↓
Disease Prediction
      ↓
Confidence Score
      ↓
Grad-CAM Explanation
```

The model is designed for **research and educational use** and should not be considered a clinically validated diagnostic system.

---

## 🛡️ Privacy & Security

* Do not commit API keys or secrets.
* Do not commit `.env` files.
* Do not commit trained model files unless explicitly required.
* Avoid uploading personally identifiable patient information.
* Use appropriate security controls before deploying the application publicly.

---

## 📌 Development Notes

Generated and local files such as the following are excluded from version control:

```text
.env
.dart_tool/
.idea/
__pycache__/
*.pyc
*.keras
backend/data/
backend/*.pdf
node_modules/
build/
dist/
coverage/
```

This keeps the GitHub repository lightweight and prevents accidental exposure of local configuration, generated files, and large model artifacts.

---

## 🔮 Future Improvements

Potential future enhancements include:

* Improved model accuracy through additional training and dataset balancing
* Model comparison with EfficientNetB3, ResNet, ConvNeXt, or other architectures
* Larger and more diverse retinal datasets
* Improved Grad-CAM explanations
* Model performance metrics and confusion matrix dashboard
* Secure cloud deployment
* Authentication and user account management
* Automated model monitoring
* Mobile camera/image-quality validation
* Clinical validation in collaboration with qualified professionals

---

## 👩‍💻 Project

**EyeGuard-AI** is an academic/engineering project demonstrating the integration of:

**Deep Learning + Computer Vision + Explainable AI + FastAPI + Flutter**

The project aims to demonstrate how modern AI technologies can be combined into an end-to-end retinal image analysis application.

---

## 📄 License

Add your preferred open-source license here before publishing the project for external use.

---

## ⚠️ Disclaimer

EyeGuard-AI is intended for **educational, research, and demonstration purposes only**.

AI predictions may be incorrect and must not be used as the sole basis for medical decisions. Users should consult a qualified ophthalmologist or other appropriate healthcare professional for diagnosis, treatment, and medical advice.
