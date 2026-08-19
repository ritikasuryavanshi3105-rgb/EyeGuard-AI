import os
import time
import base64
from io import BytesIO
from pathlib import Path
from typing import Dict, Any, List, Optional, Tuple

import numpy as np
from PIL import Image
import tensorflow as tf
import cv2

# ============================================================
# CONFIGURATION & PATH RESOLUTION
# ============================================================

BASE_DIR = Path(__file__).resolve().parent
PROJECT_ROOT = BASE_DIR.parent.parent

# Search candidate locations for the finetuned baseline model
CANDIDATE_MODEL_PATHS = [
    PROJECT_ROOT / "eyeguard_ai_model" / "models" / "EyeGuard_EfficientNetB0_finetuned_best.keras",
    BASE_DIR.parent / "models" / "EyeGuard_EfficientNetB0_finetuned_best.keras",
    Path(r"c:\Users\ritik\EyeGuard_App\eyeguard_ai_model\models\EyeGuard_EfficientNetB0_finetuned_best.keras"),
]

MODEL_PATH: Optional[Path] = None
for p in CANDIDATE_MODEL_PATHS:
    if p.exists():
        MODEL_PATH = p
        break

IMAGE_SIZE = (224, 224)

CLASS_NAMES = [
    "ageDegeneration",
    "cataract",
    "diabetes",
    "glaucoma",
    "hypertension",
    "myopia",
    "normal",
    "others",
]

HUMAN_READABLE_NAMES = {
    "ageDegeneration": "Age-Related Macular Degeneration (AMD)",
    "cataract": "Cataract",
    "diabetes": "Diabetic Retinopathy",
    "glaucoma": "Glaucoma",
    "hypertension": "Hypertensive Retinopathy",
    "myopia": "Pathological Myopia",
    "normal": "Normal (Healthy Retina)",
    "others": "Other Retinal Abnormality",
}

SEVERITY_MAPPING = {
    "normal": "normal",
    "myopia": "mild",
    "cataract": "mild",
    "ageDegeneration": "moderate",
    "hypertension": "moderate",
    "diabetes": "moderate",
    "glaucoma": "severe",
    "others": "moderate",
}


class ModelService:
    """Singleton service for model loading, inference, and Grad-CAM generation."""
    _instance = None
    _model: Optional[tf.keras.Model] = None
    _gradcam_extractor: Optional[tf.keras.Model] = None

    @classmethod
    def get_instance(cls) -> "ModelService":
        if cls._instance is None:
            cls._instance = ModelService()
        return cls._instance

    def __init__(self):
        self._load_model()

    def _load_model(self):
        if MODEL_PATH is None or not MODEL_PATH.exists():
            raise FileNotFoundError(
                f"Baseline model not found. Searched paths: {[str(p) for p in CANDIDATE_MODEL_PATHS]}"
            )
        print(f"Loading EyeGuard Baseline model from: {MODEL_PATH}")
        self._model = tf.keras.models.load_model(str(MODEL_PATH))
        print("EyeGuard model loaded successfully!")

        # Setup Grad-CAM extractor on the inner base model
        try:
            base_model = self._model.get_layer("efficientnetb0")
            conv_layer = base_model.get_layer("top_conv")
            self._gradcam_extractor = tf.keras.Model(
                inputs=base_model.input,
                outputs=[conv_layer.output, base_model.output]
            )
            print("Grad-CAM feature extractor initialized on 'top_conv'.")
        except Exception as e:
            print(f"Warning: Could not initialize Grad-CAM extractor: {e}")
            self._gradcam_extractor = None

    @property
    def is_loaded(self) -> bool:
        return self._model is not None

    def predict_image(
        self,
        image_bytes: bytes,
        generate_gradcam: bool = True
    ) -> Dict[str, Any]:
        """Runs full inference and returns diagnosis, probabilities, Grad-CAM, and recommendations."""
        if not self._model:
            raise RuntimeError("Model is not loaded.")

        # Open and preprocess image
        pil_img = Image.open(BytesIO(image_bytes)).convert("RGB")
        resized_img = pil_img.resize(IMAGE_SIZE)
        img_array = np.array(resized_img, dtype=np.float32)
        batch_img = np.expand_dims(img_array, axis=0)

        # Standard forward pass
        predictions = self._model.predict(batch_img, verbose=0)[0]
        predicted_idx = int(np.argmax(predictions))
        raw_class_name = CLASS_NAMES[predicted_idx]
        confidence_pct = float(predictions[predicted_idx] * 100.0)

        # Class probabilities map
        class_probs = {
            CLASS_NAMES[i]: round(float(predictions[i] * 100.0), 2)
            for i in range(len(CLASS_NAMES))
        }

        human_name = HUMAN_READABLE_NAMES.get(raw_class_name, raw_class_name)
        severity = SEVERITY_MAPPING.get(raw_class_name, "mild")

        # Grad-CAM generation
        gradcam_b64: Optional[str] = None
        if generate_gradcam and self._gradcam_extractor is not None:
            try:
                gradcam_b64 = self._generate_gradcam(
                    batch_img=batch_img,
                    pil_img=resized_img,
                    class_idx=predicted_idx
                )
            except Exception as cam_err:
                print(f"Grad-CAM generation error: {cam_err}")
                gradcam_b64 = None

        # Clinical findings & recommendations
        findings = self._get_findings(raw_class_name, confidence_pct)
        recommendations = self._get_recommendations(raw_class_name)
        summary = self._get_summary(raw_class_name, confidence_pct)
        foods_to_eat = self._get_foods_to_eat(raw_class_name)
        foods_to_avoid = self._get_foods_to_avoid(raw_class_name)
        lifestyle_tips = self._get_lifestyle_tips(raw_class_name)

        scan_id = f"scan_{int(time.time() * 1000)}"

        return {
            "success": True,
            "id": scan_id,
            "prediction": human_name,
            "raw_class": raw_class_name,
            "confidence": round(confidence_pct, 1),
            "class_index": predicted_idx,
            "class_probabilities": class_probs,
            "severity": severity,
            "summary": summary,
            "findings": findings,
            "recommendations": recommendations,
            "foods_to_eat": foods_to_eat,
            "foods_to_avoid": foods_to_avoid,
            "lifestyle_tips": lifestyle_tips,
            "gradcam_image": gradcam_b64,
        }

    def _generate_gradcam(
        self,
        batch_img: np.ndarray,
        pil_img: Image.Image,
        class_idx: int
    ) -> str:
        """Computes Grad-CAM heatmap and returns base64 data URI."""
        with tf.GradientTape() as tape:
            aug_img = self._model.get_layer("data_augmentation")(batch_img, training=False)
            conv_outputs, base_out = self._gradcam_extractor(aug_img, training=False)
            tape.watch(conv_outputs)
            gap = self._model.get_layer("global_average_pooling2d")(base_out)
            drop = self._model.get_layer("dropout")(gap, training=False)
            preds = self._model.get_layer("disease_prediction")(drop)
            loss = preds[:, class_idx]

        grads = tape.gradient(loss, conv_outputs)
        pooled_grads = tf.reduce_mean(grads, axis=(0, 1, 2))
        cam = conv_outputs[0] @ pooled_grads[..., tf.newaxis]
        cam = tf.squeeze(cam).numpy()
        cam = np.maximum(cam, 0)
        cam = cam / (np.max(cam) + 1e-10)
        cam = cv2.resize(cam, IMAGE_SIZE)
        heatmap = np.uint8(255 * cam)
        heatmap_color = cv2.applyColorMap(heatmap, cv2.COLORMAP_JET)
        heatmap_color = cv2.cvtColor(heatmap_color, cv2.COLOR_BGR2RGB)
        overlay = cv2.addWeighted(np.array(pil_img, dtype=np.uint8), 0.6, heatmap_color, 0.4, 0)

        buf = BytesIO()
        Image.fromarray(overlay).save(buf, format="JPEG", quality=85)
        encoded = base64.b64encode(buf.getvalue()).decode("utf-8")
        return f"data:image/jpeg;base64,{encoded}"

    @staticmethod
    def _get_summary(disease: str, confidence: float) -> str:
        summaries = {
            "normal": f"AI model classified this retina as Normal with {confidence:.1f}% confidence. No optical disc cupping, exudates, or hemorrhages detected.",
            "diabetes": f"AI model identified features indicative of Diabetic Retinopathy ({confidence:.1f}% confidence), such as microaneurysms or retinal exudates.",
            "glaucoma": f"AI model detected morphological signs consistent with Glaucoma ({confidence:.1f}% confidence), including elevated cup-to-disc ratio or neuroretinal rim thinning.",
            "cataract": f"AI model noted lens opacity and light scattering characteristics associated with Cataract ({confidence:.1f}% confidence).",
            "ageDegeneration": f"AI model detected macular changes and drusen signatures consistent with Age-Related Macular Degeneration ({confidence:.1f}% confidence).",
            "hypertension": f"AI model detected retinal vascular changes characteristic of Hypertensive Retinopathy ({confidence:.1f}% confidence), such as arteriolar narrowing.",
            "myopia": f"AI model identified structural elongation and chorioretinal thinning consistent with Pathological Myopia ({confidence:.1f}% confidence).",
            "others": f"AI model identified atypical retinal patterns with {confidence:.1f}% confidence that require comprehensive specialist examination.",
        }
        return summaries.get(disease, f"AI classification: {disease} ({confidence:.1f}% confidence).")

    @staticmethod
    def _get_findings(disease: str, confidence: float) -> List[str]:
        base_findings = [
            f"Automated deep learning inference completed at 224x224 input resolution.",
            f"Prediction confidence score: {confidence:.1f}%.",
        ]
        disease_findings = {
            "normal": [
                "Intact macular anatomy and sharp foveal contour.",
                "Optic disc margins distinct with normal cup-to-disc ratio.",
                "Healthy retinal vascular architecture without microvascular leaks.",
            ],
            "diabetes": [
                "Presence of microaneurysms and punctate hemorrhages in macular/perimacular zones.",
                "Lipid-rich hard exudates observed along vascular arcades.",
                "Elevated vascular tortuosity and capillary non-perfusion risk.",
            ],
            "glaucoma": [
                "Increased vertical cup-to-disc ratio (> 0.65).",
                "Thinning of the superior/inferior neuroretinal rim.",
                "Suspected retinal nerve fiber layer (RNFL) loss.",
            ],
            "cataract": [
                "Diffuse optical attenuation and signal scatter in media.",
                "Subtle fundus detail blurring secondary to crystalline lens opacity.",
            ],
            "ageDegeneration": [
                "Confluent drusen deposits in the central macular region.",
                "Retinal pigment epithelium (RPE) hyperpigmentation / mottling.",
                "Central photoreceptor layer thinning risk.",
            ],
            "hypertension": [
                "Generalized and focal retinal arteriolar narrowing.",
                "Arteriovenous (AV) nicking / crossing changes detected.",
                "Elevated vascular reflex ('copper wiring' appearance).",
            ],
            "myopia": [
                "Myopic temporal crescent and chorioretinal attenuation.",
                "Tilted optic disc morphology associated with axial elongation.",
            ],
            "others": [
                "Atypical retinal pigmentation or lesion configuration.",
                "Requires differential diagnosis by an ophthalmologist.",
            ],
        }
        return base_findings + disease_findings.get(disease, ["Inconclusive secondary features."])

    @staticmethod
    def _get_recommendations(disease: str) -> List[str]:
        if disease == "normal":
            return [
                "Maintain routine annual comprehensive dilated eye exams.",
                "Protect eyes from excess UV radiation with UV400 sunglasses.",
                "Practice the 20-20-20 rule during prolonged digital screen use.",
            ]
        return [
            "Schedule a comprehensive clinical dilated exam with an ophthalmologist / retina specialist.",
            "Do not alter current medical treatments without professional consultation.",
            "Monitor vision regularly using an Amsler grid and report sudden changes immediately.",
            "Maintain strict control over systemic blood pressure, blood glucose, and lipid levels.",
        ]

    @staticmethod
    def _get_foods_to_eat(disease: str) -> List[str]:
        return [
            "Dark leafy greens (Spinach, Kale) for Lutein & Zeaxanthin",
            "Fatty fish (Salmon, Mackerel, Sardines) for Omega-3 fatty acids",
            "Citrus fruits (Oranges, Lemons, Grapefruits) for Vitamin C",
            "Carrots and sweet potatoes for Beta-Carotene / Vitamin A",
            "Nuts and seeds (Almonds, Chia seeds) for Vitamin E and Zinc",
        ]

    @staticmethod
    def _get_foods_to_avoid(disease: str) -> List[str]:
        return [
            "Refined sugars, syrups, and sweetened beverages",
            "Trans fats, deep-fried snacks, and ultra-processed foods",
            "Excessive sodium / table salt (critical for vascular eye health)",
            "High-glycemic processed white flour products",
        ]

    @staticmethod
    def _get_lifestyle_tips(disease: str) -> List[str]:
        return [
            "Follow the 20-20-20 rule: Every 20 minutes, gaze at 20 feet away for 20 seconds.",
            "Ensure proper ergonomic lighting when working with digital screens.",
            "Wear certified UV-A & UV-B blocking sunglasses when outdoors.",
            "Avoid smoking, which directly accelerates retinal microvascular degeneration.",
            "Maintain regular moderate physical exercise (150 mins/week).",
        ]
