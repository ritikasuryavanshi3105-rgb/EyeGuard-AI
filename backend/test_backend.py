import os
import io
import requests
import json
from pathlib import Path
from PIL import Image, ImageDraw

BASE_DIR = Path(__file__).resolve().parent
BASE_URL = os.getenv("API_BASE_URL", "http://127.0.0.1:8001")


def _get_or_create_test_image_bytes() -> tuple[str, bytes]:
    """Provides test image bytes using synthetic fundus image or local image."""
    img = Image.new("RGB", (224, 224), color=(20, 10, 10))
    draw = ImageDraw.Draw(img)
    draw.ellipse([20, 20, 204, 204], fill=(180, 70, 30))
    draw.ellipse([150, 90, 180, 120], fill=(255, 230, 140))
    draw.ellipse([90, 100, 120, 130], fill=(120, 40, 20))
    buf = io.BytesIO()
    img.save(buf, format="JPEG", quality=90)
    return "test_fundus.jpg", buf.getvalue()


def test_health():
    print("\n--- 1. Testing GET / (Health Check) ---")
    resp = requests.get(f"{BASE_URL}/")
    print(f"Status Code: {resp.status_code}")
    data = resp.json()
    print(f"Response: {json.dumps(data, indent=2)}")
    assert resp.status_code == 200
    assert data["status"] == "online"
    assert data["model_loaded"] is True
    print("[OK] Health check PASSED")


def test_predict():
    print("\n--- 2. Testing POST /predict (Real Inference & Grad-CAM) ---")
    filename, img_bytes = _get_or_create_test_image_bytes()
    files = {"file": (filename, img_bytes, "image/jpeg")}
    resp = requests.post(f"{BASE_URL}/predict?generate_gradcam=true", files=files)

    print(f"Status Code: {resp.status_code}")
    data = resp.json()
    print(f"Prediction: {data.get('prediction')}")
    print(f"Confidence: {data.get('confidence')}%")
    print(f"Severity: {data.get('severity')}")
    print(f"Probabilities: {data.get('class_probabilities')}")
    print(f"Grad-CAM Present: {bool(data.get('gradcam_image'))}")
    assert resp.status_code == 200
    assert data["success"] is True
    assert data["confidence"] > 0
    assert "gradcam_image" in data
    print("[OK] Predict endpoint PASSED")
    return data

def test_chat():
    print("\n--- 3. Testing POST /chat (Ophthalmic Assistant) ---")
    queries = [
        "What are the warning signs of Diabetic Retinopathy?",
        "How does glaucoma affect eye pressure?",
        "What foods improve vision?",
    ]
    for q in queries:
        resp = requests.post(f"{BASE_URL}/chat", json={"message": q})
        print(f"\nQuery: {q}")
        print(f"Status Code: {resp.status_code}")
        data = resp.json()
        print(f"Response preview: {data['response'][:100]}...")
        print(f"Suggestions: {data['suggestions']}")
        assert resp.status_code == 200
        assert data["success"] is True
        assert len(data["suggestions"]) > 0
    print("\n[OK] Chat endpoint PASSED")

def test_history():
    print("\n--- 4. Testing GET /history ---")
    resp = requests.get(f"{BASE_URL}/history")
    print(f"Status Code: {resp.status_code}")
    data = resp.json()
    print(f"Total scans stored: {data.get('total')}")
    assert resp.status_code == 200
    assert data["success"] is True
    assert len(data["history"]) > 0
    print("[OK] History endpoint PASSED")

def test_pdf_report(scan_result):
    print("\n--- 5. Testing POST /report/pdf (PDF Generation) ---")
    resp = requests.post(f"{BASE_URL}/report/pdf?patient_name=Ritika", json=scan_result)
    print(f"Status Code: {resp.status_code}")
    print(f"Content-Type: {resp.headers.get('content-type')}")
    print(f"PDF Byte Size: {len(resp.content)} bytes")
    assert resp.status_code == 200
    assert "application/pdf" in resp.headers.get("content-type", "")
    assert len(resp.content) > 1000
    
    # Save a sample PDF for verification
    out_pdf = BASE_DIR / "test_report_sample.pdf"
    out_pdf.write_bytes(resp.content)
    print(f"Saved sample PDF to: {out_pdf}")
    print("[OK] PDF generation PASSED")

if __name__ == "__main__":
    test_health()
    scan_res = test_predict()
    test_chat()
    test_history()
    test_pdf_report(scan_res)
    print("\n==========================================")
    print("ALL BACKEND ENDPOINTS PASSED SUCCESSFULLY!")
    print("==========================================")

