import os
import time
from datetime import datetime
from io import BytesIO
from typing import Optional, Dict, Any, List

from fastapi import FastAPI, File, UploadFile, HTTPException, Query, Body
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import StreamingResponse, JSONResponse
from pydantic import BaseModel, Field

from backend.model_service import ModelService, CLASS_NAMES
from backend.pdf_service import PDFReportService
from backend.chat_service import AIChatService
from backend.history_service import HistoryService

# ============================================================
# FASTAPI APPLICATION SETUP
# ============================================================

app = FastAPI(
    title="EyeGuard AI API",
    description="Production-grade AI API for retinal screening, Grad-CAM visualization, clinical reporting, and ophthalmic health assistant.",
    version="1.0.0",
)

# Enable CORS for Web, Mobile, and Desktop clients
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


# ============================================================
# PYDANTIC SCHEMAS
# ============================================================

class ChatRequest(BaseModel):
    message: str = Field(..., description="User question or statement regarding eye health or symptoms")
    conversation_id: Optional[str] = Field(None, description="Optional conversation tracking ID")


class ChatResponse(BaseModel):
    success: bool
    response: str
    suggestions: List[str]


class ScanHistoryItem(BaseModel):
    id: str
    disease_name: str
    confidence: float
    severity: str
    summary: str
    scan_date: str
    image_url: str
    findings: List[str] = []
    recommendations: List[str] = []
    foods_to_eat: List[str] = []
    foods_to_avoid: List[str] = []
    lifestyle_tips: List[str] = []
    condition_overview: Optional[str] = None
    symptoms: List[str] = []
    risk_factors: List[str] = []
    gradcam_explanation: Optional[str] = None
    next_steps: List[str] = []
    recommended_specialists: List[Dict[str, Any]] = []


# ============================================================
# ENDPOINTS
# ============================================================

@app.get("/")
def health_check():
    """Health check endpoint providing model status and configuration."""
    model_service = ModelService.get_instance()
    return {
        "status": "online",
        "service": "EyeGuard AI API",
        "version": "1.0.0",
        "model_loaded": model_service.is_loaded,
        "model_architecture": "EfficientNetB0 (Fine-Tuned Baseline)",
        "classes": CLASS_NAMES,
        "num_classes": len(CLASS_NAMES),
        "timestamp": datetime.now().isoformat(),
    }


@app.post("/predict")
async def predict_retina(
    file: UploadFile = File(..., description="Retinal fundus image (JPEG/PNG)"),
    generate_gradcam: bool = Query(True, description="Whether to compute and include Grad-CAM heatmap"),
):
    """
    Analyzes an uploaded retinal image using the finetuned EfficientNetB0 baseline model.
    Returns disease classification, confidence, class probabilities, severity, Grad-CAM, and clinical guidance.
    """
    try:
        image_bytes = await file.read()
        if not image_bytes:
            raise HTTPException(status_code=400, detail="Uploaded file is empty.")

        model_service = ModelService.get_instance()
        result = model_service.predict_image(
            image_bytes=image_bytes,
            generate_gradcam=generate_gradcam
        )

        # Automatically store in persistent history
        history_entry = {
            "id": result["id"],
            "disease_name": result["prediction"],
            "prediction": result["prediction"],
            "confidence": result["confidence"],
            "severity": result["severity"],
            "summary": result["summary"],
            "scan_date": datetime.now().isoformat(),
            "image_url": result.get("gradcam_image") or "local_scan",
            "findings": result["findings"],
            "recommendations": result["recommendations"],
            "foods_to_eat": result["foods_to_eat"],
            "foods_to_avoid": result["foods_to_avoid"],
            "lifestyle_tips": result["lifestyle_tips"],
            "condition_overview": result.get("condition_overview"),
            "symptoms": result.get("symptoms", []),
            "risk_factors": result.get("risk_factors", []),
            "gradcam_explanation": result.get("gradcam_explanation"),
            "next_steps": result.get("next_steps", []),
            "recommended_specialists": result.get("recommended_specialists", []),
        }
        HistoryService.add_scan(history_entry)

        return result

    except HTTPException:
        raise
    except Exception as e:
        return JSONResponse(
            status_code=500,
            content={
                "success": False,
                "error": str(e),
            }
        )


@app.post("/chat", response_model=ChatResponse)
async def chat_assistant(request: ChatRequest):
    """Ophthalmic AI assistant endpoint providing expert medical knowledge and interactive suggestions."""
    try:
        response_data = AIChatService.answer_query(request.message)
        return response_data
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Chat processing failed: {e}")


@app.get("/history")
async def get_history():
    """Fetches all stored scan records sorted chronologically (newest first)."""
    try:
        scans = HistoryService.get_all()
        return {
            "success": True,
            "total": len(scans),
            "history": scans,
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to retrieve history: {e}")


@app.post("/history")
async def add_history_entry(entry: ScanHistoryItem):
    """Manually records a scan result into persistent storage."""
    try:
        saved = HistoryService.add_scan(entry.model_dump())
        return {
            "success": True,
            "entry": saved,
        }
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"Failed to record history: {e}")


@app.delete("/history/{scan_id}")
async def delete_history_entry(scan_id: str):
    """Deletes a specific scan record by its ID."""
    deleted = HistoryService.delete_scan(scan_id)
    if not deleted:
        raise HTTPException(status_code=404, detail="Scan record not found.")
    return {"success": True, "message": f"Scan {scan_id} deleted."}


@app.post("/report/pdf")
async def generate_pdf_report(
    scan_data: Dict[str, Any] = Body(..., description="Scan result dictionary"),
    patient_name: str = Query("Ritika", description="Patient name for report header"),
):
    """Generates and streams a high-resolution, branded PDF medical screening report."""
    try:
        pdf_bytes = PDFReportService.generate_pdf_report(scan_data, patient_name=patient_name)
        scan_id = scan_data.get("id", "scan")
        filename = f"EyeGuard_Report_{scan_id}.pdf"

        return StreamingResponse(
            BytesIO(pdf_bytes),
            media_type="application/pdf",
            headers={
                "Content-Disposition": f"attachment; filename={filename}",
                "Access-Control-Expose-Headers": "Content-Disposition",
            }
        )
    except Exception as e:
        raise HTTPException(status_code=500, detail=f"PDF generation failed: {e}")


@app.get("/report/pdf/{scan_id}")
async def get_pdf_by_scan_id(
    scan_id: str,
    patient_name: str = Query("Ritika", description="Patient name"),
):
    """Fetches a saved scan from persistent history and generates its PDF report."""
    scan = HistoryService.get_by_id(scan_id)
    if not scan:
        raise HTTPException(status_code=404, detail=f"Scan #{scan_id} not found in history.")
    
    pdf_bytes = PDFReportService.generate_pdf_report(scan, patient_name=patient_name)
    filename = f"EyeGuard_Report_{scan_id}.pdf"

    return StreamingResponse(
        BytesIO(pdf_bytes),
        media_type="application/pdf",
        headers={
            "Content-Disposition": f"attachment; filename={filename}",
            "Access-Control-Expose-Headers": "Content-Disposition",
        }
    )


# ============================================================
# RUN SERVER DIRECTLY
# ============================================================

if __name__ == "__main__":
    import uvicorn
    port = int(os.environ.get("PORT", 8000))
    uvicorn.run("backend.main:app", host="0.0.0.0", port=port, reload=True)
