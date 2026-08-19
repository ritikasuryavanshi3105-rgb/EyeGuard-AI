import requests
import json
from pathlib import Path

BASE_URL = "http://127.0.0.1:8000"
TEST_IMG_DIR = Path(r"c:\Users\ritik\EyeGuard_App\eyeguard_ai_model\data\test")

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
    # Grab a sample test image
    test_images = list(TEST_IMG_DIR.glob("*/*.*"))
    if not test_images:
        raise FileNotFoundError("No test images found in data/test")
    test_img = test_images[0]
    print(f"Using test image: {test_img}")

    with open(test_img, "rb") as f:
        files = {"file": (test_img.name, f, "image/jpeg")}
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
    out_pdf = Path(r"c:\Users\ritik\EyeGuard_App\eyeguard-ai\backend\test_report_sample.pdf")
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

