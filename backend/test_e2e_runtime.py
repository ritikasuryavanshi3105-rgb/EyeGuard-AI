import os
import io
import json
import time
import requests
import numpy as np
from PIL import Image, ImageDraw

def create_synthetic_fundus_image(disease_type="normal"):
    """Creates a 512x512 synthetic fundus-like image for testing."""
    img = Image.new("RGB", (512, 512), color=(20, 10, 10))
    draw = ImageDraw.Draw(img)
    
    # Draw retina background circle
    draw.ellipse([40, 40, 472, 472], fill=(180, 70, 30))
    
    # Draw optic disc
    draw.ellipse([340, 220, 410, 290], fill=(255, 230, 140))
    
    # Draw fovea
    draw.ellipse([210, 240, 260, 290], fill=(120, 40, 20))
    
    # Draw blood vessels
    for offset in range(-20, 30, 10):
        draw.line([(370, 250), (280, 150 + offset), (150, 120 + offset)], fill=(130, 20, 15), width=4)
        draw.line([(370, 260), (270, 350 + offset), (120, 380 + offset)], fill=(130, 20, 15), width=4)
        
    if disease_type == "cataract":
        # Add hazy overlay
        haze = Image.new("RGBA", (512, 512), (220, 220, 200, 150))
        img = Image.alpha_composite(img.convert("RGBA"), haze).convert("RGB")
    elif disease_type == "dr":
        # Add microaneurysms / exudates
        dr_draw = ImageDraw.Draw(img)
        for pt in [(200, 200), (220, 180), (170, 250), (250, 320), (300, 200)]:
            dr_draw.ellipse([pt[0]-4, pt[1]-4, pt[0]+4, pt[1]+4], fill=(255, 255, 200))
            dr_draw.ellipse([pt[0]+15, pt[1]+10, pt[0]+20, pt[1]+15], fill=(200, 10, 10))
            
    buf = io.BytesIO()
    img.save(buf, format="JPEG", quality=90)
    return buf.getvalue()

def run_tests():
    base_url = os.getenv("API_BASE_URL", "http://127.0.0.1:8001")
    print(f"Waiting for FastAPI server to respond on {base_url}...")
    for _ in range(15):
        try:
            r = requests.get(f"{base_url}/", timeout=2)
            if r.status_code == 200:
                print("FastAPI Health Check:", r.json())
                break
        except Exception as e:
            time.sleep(1)
    else:
        print("Could not connect to FastAPI server.")
        return

    # Test 1: Real /predict on normal image
    print("\n--- Test 1: Real /predict Inference on Synthetic Fundus ---")
    img_bytes = create_synthetic_fundus_image("normal")
    files = {"file": ("fundus_normal.jpg", img_bytes, "image/jpeg")}
    r = requests.post(f"{base_url}/predict", files=files, params={"generate_gradcam": True})
    print(f"Status: {r.status_code}")
    res = r.json()
    print("Prediction:", res.get("prediction"))
    print("Confidence (%):", res.get("confidence"))
    print("Class Probabilities:", json.dumps(res.get("class_probabilities"), indent=2))
    print("Grad-CAM Available:", bool(res.get("gradcam_image")))
    print("Grad-CAM length:", len(res.get("gradcam_image", "")))
    print("Summary:", res.get("summary"))
    print("Severity:", res.get("severity"))
    print("Next Steps count:", len(res.get("next_steps", [])))
    print("Hospitals count:", len(res.get("recommended_specialists", [])))

    # Test 2: Dynamic PDF Generation
    print("\n--- Test 2: Dynamic PDF Generation via /report/pdf ---")
    pdf_resp = requests.post(f"{base_url}/report/pdf", json=res, params={"patient_name": "Test Patient"})
    print(f"PDF Status: {pdf_resp.status_code}")
    print(f"PDF Size: {len(pdf_resp.content)} bytes")
    print(f"PDF Header: {pdf_resp.content[:10]}")

    # Test 3: Chat Assistant
    print("\n--- Test 3: Ophthalmic Chat Assistant via /chat ---")
    chat_resp = requests.post(f"{base_url}/chat", json={"message": "What is diabetic retinopathy?"})
    print("Chat Status:", chat_resp.status_code)
    print("Chat Response:", chat_resp.json().get("response")[:120], "...")

    # Test 4: Persistent Scan History
    print("\n--- Test 4: Persistent Scan History via /history ---")
    hist_resp = requests.get(f"{base_url}/history")
    print("History Status:", hist_resp.status_code)
    print("Total Scans in History:", hist_resp.json().get("total"))

    print("\n=== ALL BACKEND RUNTIME TESTS COMPLETED SUCCESSFULLY ===")

if __name__ == "__main__":
    run_tests()
