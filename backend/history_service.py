import json
from pathlib import Path
from typing import List, Dict, Any, Optional

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
HISTORY_FILE = DATA_DIR / "history.json"

DEFAULT_SEED_HISTORY = [
    {
        "id": "scan_seed_001",
        "disease_name": "Diabetic Retinopathy",
        "prediction": "Diabetic Retinopathy",
        "confidence": 96.8,
        "severity": "moderate",
        "summary": "Signs of moderate diabetic retinopathy detected in macular zone with microaneurysms.",
        "scan_date": "2026-08-16T14:30:00.000Z",
        "image_url": "https://images.unsplash.com/photo-1579684385127-1ef15d508118?w=800&q=80",
        "findings": ["Microaneurysms near macula", "Hard lipid exudates"],
        "recommendations": ["Consult retina specialist", "Maintain HbA1c < 7.0%"],
        "foods_to_eat": ["Spinach", "Salmon", "Carrots"],
        "foods_to_avoid": ["Refined sugar", "Trans fats"],
        "lifestyle_tips": ["Follow 20-20-20 rule", "Wear UV sunglasses"],
    },
    {
        "id": "scan_seed_002",
        "disease_name": "Glaucoma",
        "prediction": "Glaucoma",
        "confidence": 85.2,
        "severity": "mild",
        "summary": "Increased Cup-to-Disc ratio (0.65) noted. Intraocular pressure check advised.",
        "scan_date": "2026-08-04T10:15:00.000Z",
        "image_url": "https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=800&q=80",
        "findings": ["Cup-to-disc ratio 0.65", "Slight neuroretinal rim thinning"],
        "recommendations": ["Perform Tonometry for IOP", "Visual field test"],
        "foods_to_eat": ["Leafy greens", "Walnuts", "Green tea"],
        "foods_to_avoid": ["Excessive caffeine", "High sodium"],
        "lifestyle_tips": ["Avoid heavy lifting", "Maintain regular sleep"],
    },
    {
        "id": "scan_seed_003",
        "disease_name": "Normal (Healthy Retina)",
        "prediction": "Normal (Healthy Retina)",
        "confidence": 99.1,
        "severity": "normal",
        "summary": "Clear fundus view. No vascular abnormalities, hemorrhages, or lesions detected.",
        "scan_date": "2026-07-14T16:45:00.000Z",
        "image_url": "https://images.unsplash.com/photo-1530497610245-94d3c16cda28?w=800&q=80",
        "findings": ["Normal macula", "Normal optic disc", "Healthy blood vessels"],
        "recommendations": ["Routine annual eye examination"],
        "foods_to_eat": ["Balanced Mediterranean diet", "Berries", "Eggs"],
        "foods_to_avoid": ["Ultra-processed snacks"],
        "lifestyle_tips": ["Maintain good lighting when reading", "Stay hydrated"],
    }
]


class HistoryService:
    """Manages persistent scan records in a JSON store."""

    @classmethod
    def _ensure_storage(cls):
        DATA_DIR.mkdir(parents=True, exist_ok=True)
        if not HISTORY_FILE.exists():
            with open(HISTORY_FILE, "w", encoding="utf-8") as f:
                json.dump(DEFAULT_SEED_HISTORY, f, indent=2)

    @classmethod
    def get_all(cls) -> List[Dict[str, Any]]:
        cls._ensure_storage()
        try:
            with open(HISTORY_FILE, "r", encoding="utf-8") as f:
                return json.load(f)
        except Exception as e:
            print(f"Error reading history: {e}")
            return list(DEFAULT_SEED_HISTORY)

    @classmethod
    def add_scan(cls, scan_data: Dict[str, Any]) -> Dict[str, Any]:
        cls._ensure_storage()
        scans = cls.get_all()
        # Insert at beginning
        scans.insert(0, scan_data)
        try:
            with open(HISTORY_FILE, "w", encoding="utf-8") as f:
                json.dump(scans, f, indent=2)
        except Exception as e:
            print(f"Error saving scan to history: {e}")
        return scan_data

    @classmethod
    def get_by_id(cls, scan_id: str) -> Optional[Dict[str, Any]]:
        for scan in cls.get_all():
            if scan.get("id") == scan_id:
                return scan
        return None

    @classmethod
    def delete_scan(cls, scan_id: str) -> bool:
        cls._ensure_storage()
        scans = cls.get_all()
        original_len = len(scans)
        scans = [s for s in scans if s.get("id") != scan_id]
        if len(scans) < original_len:
            with open(HISTORY_FILE, "w", encoding="utf-8") as f:
                json.dump(scans, f, indent=2)
            return True
        return False
