import os
import base64
from io import BytesIO
from datetime import datetime
from typing import Dict, Any, List, Optional

from reportlab.lib.pagesizes import letter
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.platypus import (
    SimpleDocTemplate,
    Paragraph,
    Spacer,
    Table,
    TableStyle,
    Image as RLImage,
    KeepTogether,
    HRFlowable,
)
from PIL import Image


class PDFReportService:
    """Generates comprehensive, professional EyeGuard AI Medical PDF Screening Reports."""

    @staticmethod
    def generate_pdf_report(scan_data: Dict[str, Any], patient_name: str = "Ritika") -> bytes:
        buffer = BytesIO()
        doc = SimpleDocTemplate(
            buffer,
            pagesize=letter,
            rightMargin=36,
            leftMargin=36,
            topMargin=32,
            bottomMargin=32,
        )

        styles = getSampleStyleSheet()

        # Custom Color Palette
        PRIMARY = colors.HexColor("#0F8A5F")      # Emerald Green
        PRIMARY_LIGHT = colors.HexColor("#E6F4F1")# Light Tint
        PRIMARY_DARK = colors.HexColor("#0A5C3F")
        DARK_TEXT = colors.HexColor("#181C1E")
        MUTED_TEXT = colors.HexColor("#556B60")
        ACCENT_WARN = colors.HexColor("#D97706")
        ACCENT_DANGER = colors.HexColor("#DC2626")
        ACCENT_BLUE = colors.HexColor("#2563EB")
        BG_LIGHT = colors.HexColor("#F8FAFC")
        BORDER_LIGHT = colors.HexColor("#CBD5E1")

        # Custom Typography Styles
        title_style = ParagraphStyle(
            "DocTitle",
            parent=styles["Normal"],
            fontName="Helvetica-Bold",
            fontSize=18,
            leading=22,
            textColor=PRIMARY,
        )
        subtitle_style = ParagraphStyle(
            "DocSubTitle",
            parent=styles["Normal"],
            fontName="Helvetica",
            fontSize=8.5,
            leading=11.5,
            textColor=MUTED_TEXT,
        )
        section_heading = ParagraphStyle(
            "SectionHeading",
            parent=styles["Normal"],
            fontName="Helvetica-Bold",
            fontSize=11,
            leading=15,
            textColor=PRIMARY_DARK,
            spaceAfter=4,
        )
        body_text = ParagraphStyle(
            "Body",
            parent=styles["Normal"],
            fontName="Helvetica",
            fontSize=8.5,
            leading=12,
            textColor=DARK_TEXT,
        )
        body_bold = ParagraphStyle(
            "BodyBold",
            parent=styles["Normal"],
            fontName="Helvetica-Bold",
            fontSize=8.5,
            leading=12,
            textColor=DARK_TEXT,
        )
        bullet_item = ParagraphStyle(
            "BulletItem",
            parent=styles["Normal"],
            fontName="Helvetica",
            fontSize=8,
            leading=11.5,
            textColor=DARK_TEXT,
        )
        disclaimer_style = ParagraphStyle(
            "Disclaimer",
            parent=styles["Normal"],
            fontName="Helvetica-Oblique",
            fontSize=7,
            leading=9.5,
            textColor=MUTED_TEXT,
            alignment=1,  # Center
        )

        elements = []

        # 1. Header Banner
        header_data = [
            [
                Paragraph("<b>EYEGUARD AI CLINICAL REPORT</b><br/><font size=7.5 color='#556B60'>Intelligent Deep-Learning Ophthalmic Screening Platform</font>", title_style),
                Paragraph(
                    f"<b>REPORT ID:</b> #{scan_data.get('id', 'SCAN_N/A')}<br/>"
                    f"<b>EXAMINATION DATE:</b> {datetime.now().strftime('%B %d, %Y • %I:%M %p')}<br/>"
                    f"<b>AI ARCHITECTURE:</b> EfficientNet-B0 (Fine-Tuned)",
                    subtitle_style,
                ),
            ]
        ]
        header_table = Table(header_data, colWidths=[310, 230])
        header_table.setStyle(TableStyle([
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("ALIGN", (1, 0), (1, 0), "RIGHT"),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
        ]))
        elements.append(header_table)
        elements.append(HRFlowable(width="100%", thickness=2, color=PRIMARY, spaceBefore=4, spaceAfter=10))

        # 2. Patient & Exam Information Box
        pred_name = scan_data.get("prediction", "Normal")
        confidence_val = scan_data.get("confidence", 0.0)
        severity_val = str(scan_data.get("severity", "Normal")).upper()

        patient_info_data = [
            [
                Paragraph("<b>Patient Name:</b>", body_bold),
                Paragraph(patient_name, body_text),
                Paragraph("<b>Examination Modality:</b>", body_bold),
                Paragraph("Digital Color Retinal Photography", body_text),
            ],
            [
                Paragraph("<b>Primary Finding:</b>", body_bold),
                Paragraph(f"<font color='{PRIMARY.hexval()}'><b>{pred_name}</b></font>", body_bold),
                Paragraph("<b>AI Confidence:</b>", body_bold),
                Paragraph(f"<b>{confidence_val}%</b>", body_bold),
            ],
            [
                Paragraph("<b>Assessed Severity:</b>", body_bold),
                Paragraph(f"<b>{severity_val}</b>", body_text),
                Paragraph("<b>Diagnostic Status:</b>", body_bold),
                Paragraph("Preliminary Automated Triage", body_text),
            ],
        ]
        patient_table = Table(patient_info_data, colWidths=[110, 160, 120, 150])
        patient_table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, -1), PRIMARY_LIGHT),
            ("BOX", (0, 0), (-1, -1), 0.5, PRIMARY),
            ("INNERGRID", (0, 0), (-1, -1), 0.3, BORDER_LIGHT),
            ("TOPPADDING", (0, 0), (-1, -1), 4),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
        ]))
        elements.append(patient_table)
        elements.append(Spacer(1, 10))

        # 3. Diagnostic Summary & Grad-CAM Visual Heatmap
        gradcam_b64 = scan_data.get("gradcam_image")
        gradcam_explanation = scan_data.get("gradcam_explanation") or (
            "Grad-CAM (Gradient-Weighted Class Activation Mapping) visualizes the specific morphological features "
            "and retinal regions that the deep convolutional neural network weighted most strongly during classification."
        )

        summary_text = scan_data.get("summary", "Automated deep learning analysis completed.")

        # If Grad-CAM image is available, render side-by-side or stacked
        gradcam_img_flowable = None
        if gradcam_b64 and gradcam_b64.startswith("data:image"):
            try:
                b64_clean = gradcam_b64.split(",")[1]
                img_bytes = base64.b64decode(b64_clean)
                pil_img = Image.open(BytesIO(img_bytes))
                img_buf = BytesIO()
                pil_img.save(img_buf, format="JPEG")
                img_buf.seek(0)
                gradcam_img_flowable = RLImage(img_buf, width=130, height=130)
            except Exception as e:
                print(f"Error adding Grad-CAM to PDF: {e}")

        elements.append(Paragraph("Diagnostic Screening Summary & Attention Analysis", section_heading))
        
        if gradcam_img_flowable is not None:
            diag_summary_data = [
                [
                    Paragraph(
                        f"<b>AI Diagnosis:</b> <font color='{PRIMARY.hexval()}'><b>{pred_name}</b></font> ({confidence_val}%)<br/>"
                        f"<font color='#334155'>{summary_text}</font><br/><br/>"
                        f"<b>Grad-CAM Neural Attention:</b><br/>"
                        f"<font color='#475569'>{gradcam_explanation}</font>",
                        body_text,
                    ),
                    gradcam_img_flowable,
                ]
            ]
            diag_table = Table(diag_summary_data, colWidths=[390, 150])
            diag_table.setStyle(TableStyle([
                ("BACKGROUND", (0, 0), (-1, -1), BG_LIGHT),
                ("BOX", (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
                ("VALIGN", (0, 0), (-1, -1), "MIDDLE"),
                ("ALIGN", (1, 0), (1, 0), "CENTER"),
                ("TOPPADDING", (0, 0), (-1, -1), 6),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
                ("LEFTPADDING", (0, 0), (-1, -1), 8),
                ("RIGHTPADDING", (0, 0), (-1, -1), 8),
            ]))
            elements.append(diag_table)
        else:
            diag_summary_data = [
                [
                    Paragraph(
                        f"<b>AI Diagnosis:</b> <font color='{PRIMARY.hexval()}'><b>{pred_name}</b></font> ({confidence_val}%)<br/>"
                        f"<font color='#334155'>{summary_text}</font><br/><br/>"
                        f"<b>Grad-CAM Attention Mapping:</b> {gradcam_explanation}",
                        body_text,
                    )
                ]
            ]
            diag_table = Table(diag_summary_data, colWidths=[540])
            diag_table.setStyle(TableStyle([
                ("BACKGROUND", (0, 0), (-1, -1), BG_LIGHT),
                ("BOX", (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
                ("TOPPADDING", (0, 0), (-1, -1), 6),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
                ("LEFTPADDING", (0, 0), (-1, -1), 8),
                ("RIGHTPADDING", (0, 0), (-1, -1), 8),
            ]))
            elements.append(diag_table)

        elements.append(Spacer(1, 10))

        # 4. Multi-Class Probability Distribution
        class_probs = scan_data.get("class_probabilities", {})
        if class_probs:
            elements.append(Paragraph("Multi-Pathology Probability Distribution", section_heading))
            prob_rows = [
                [
                    Paragraph("<b>Pathology Condition</b>", body_bold),
                    Paragraph("<b>Confidence</b>", body_bold),
                    Paragraph("<b>Pathology Condition</b>", body_bold),
                    Paragraph("<b>Confidence</b>", body_bold),
                ]
            ]
            items = list(class_probs.items())
            for i in range(0, len(items), 2):
                c1, p1 = items[i]
                c2, p2 = items[i + 1] if (i + 1) < len(items) else ("", "")
                prob_rows.append([
                    Paragraph(c1, body_text),
                    Paragraph(f"<b>{p1}%</b>" if p1 != "" else "", body_text),
                    Paragraph(c2, body_text),
                    Paragraph(f"<b>{p2}%</b>" if p2 != "" else "", body_text),
                ])

            prob_table = Table(prob_rows, colWidths=[180, 90, 180, 90])
            prob_table.setStyle(TableStyle([
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#E2E8F0")),
                ("BOX", (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
                ("INNERGRID", (0, 0), (-1, -1), 0.3, colors.HexColor("#E2E8F0")),
                ("TOPPADDING", (0, 0), (-1, -1), 3),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 3),
                ("LEFTPADDING", (0, 0), (-1, -1), 6),
                ("RIGHTPADDING", (0, 0), (-1, -1), 6),
            ]))
            elements.append(prob_table)
            elements.append(Spacer(1, 10))

        # 5. Condition Information (Overview, Symptoms & Risk Factors)
        overview_text = scan_data.get("condition_overview", "")
        symptoms_list = scan_data.get("symptoms", [])
        risk_list = scan_data.get("risk_factors", [])

        if overview_text or symptoms_list or risk_list:
            elements.append(Paragraph("Condition Overview & Pathology Profile", section_heading))
            cond_data = [
                [
                    Paragraph(f"<b>Pathophysiology:</b> {overview_text}", body_text),
                ],
                [
                    Table(
                        [
                            [
                                Paragraph("<b>Key Symptoms to Monitor</b>", body_bold),
                                Paragraph("<b>Associated Risk Factors</b>", body_bold),
                            ],
                            [
                                [Paragraph(f"• {s}", bullet_item) for s in symptoms_list] if symptoms_list else Paragraph("N/A", bullet_item),
                                [Paragraph(f"• {r}", bullet_item) for r in risk_list] if risk_list else Paragraph("N/A", bullet_item),
                            ],
                        ],
                        colWidths=[260, 260],
                    )
                ]
            ]
            cond_table = Table(cond_data, colWidths=[540])
            cond_table.setStyle(TableStyle([
                ("BACKGROUND", (0, 0), (-1, -1), BG_LIGHT),
                ("BOX", (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
                ("INNERGRID", (0, 0), (-1, -1), 0.3, BORDER_LIGHT),
                ("TOPPADDING", (0, 0), (-1, -1), 5),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
                ("LEFTPADDING", (0, 0), (-1, -1), 8),
                ("RIGHTPADDING", (0, 0), (-1, -1), 8),
            ]))
            elements.append(cond_table)
            elements.append(Spacer(1, 10))

        # 6. Clinical Observations & Next Steps
        findings = scan_data.get("findings", [])
        next_steps = scan_data.get("next_steps", [])
        recommendations = scan_data.get("recommendations", [])

        actions_list = next_steps if next_steps else recommendations

        findings_p = [Paragraph(f"• {f}", bullet_item) for f in findings]
        actions_p = [Paragraph(f"<b>{i+1}.</b> {a}", bullet_item) for i, a in enumerate(actions_list)]

        two_col_data = [
            [
                Paragraph("<b>Detailed Clinical Observations</b>", body_bold),
                Paragraph("<b>Recommended Next Steps & Clinical Actions</b>", body_bold),
            ],
            [
                findings_p if findings_p else Paragraph("No acute focal lesions.", bullet_item),
                actions_p if actions_p else Paragraph("Routine checkup advised.", bullet_item),
            ],
        ]
        two_col_table = Table(two_col_data, colWidths=[265, 265])
        two_col_table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, 0), PRIMARY_LIGHT),
            ("BOX", (0, 0), (-1, -1), 0.5, PRIMARY),
            ("INNERGRID", (0, 0), (-1, -1), 0.3, BORDER_LIGHT),
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("TOPPADDING", (0, 0), (-1, -1), 5),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
        ]))
        elements.append(two_col_table)
        elements.append(Spacer(1, 10))

        # 7. Dietary & Lifestyle Support
        foods_to_eat = scan_data.get("foods_to_eat", [])
        foods_to_avoid = scan_data.get("foods_to_avoid", [])
        lifestyle_tips = scan_data.get("lifestyle_tips", [])

        diet_data = [
            [
                Paragraph("<b>Recommended Foods (Vision Support)</b>", body_bold),
                Paragraph("<b>Foods to Limit / Avoid</b>", body_bold),
            ],
            [
                [Paragraph(f"✓ {food}", bullet_item) for food in foods_to_eat],
                [Paragraph(f"✗ {food}", bullet_item) for food in foods_to_avoid],
            ],
        ]
        diet_table = Table(diet_data, colWidths=[265, 265])
        diet_table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (0, 0), colors.HexColor("#DCFCE7")),  # light green
            ("BACKGROUND", (1, 0), (1, 0), colors.HexColor("#FEE2E2")),  # light red
            ("BOX", (0, 0), (-1, -1), 0.5, BORDER_LIGHT),
            ("INNERGRID", (0, 0), (-1, -1), 0.3, BORDER_LIGHT),
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("TOPPADDING", (0, 0), (-1, -1), 4),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
        ]))
        elements.append(diet_table)
        elements.append(Spacer(1, 10))

        # 8. Verified Premier Ophthalmology Hospitals & Referral Directory
        specialists = scan_data.get("recommended_specialists", [])
        if specialists:
            elements.append(Paragraph("Verified Premier Ophthalmology Referral Institutes", section_heading))
            hosp_rows = [
                [
                    Paragraph("<b>Hospital / Institute</b>", body_bold),
                    Paragraph("<b>Specialized Department</b>", body_bold),
                    Paragraph("<b>City / Contact</b>", body_bold),
                ]
            ]
            for h in specialists[:4]:  # Show top 4 verified centers
                hosp_rows.append([
                    Paragraph(f"<b>{h.get('name')}</b><br/><font size=7 color='#64748B'>{h.get('description', '')}</font>", body_text),
                    Paragraph(f"<font color='{PRIMARY.hexval()}'><b>{h.get('department')}</b></font>", body_text),
                    Paragraph(f"<b>{h.get('city')}</b><br/>Tel: {h.get('helpline')}<br/><font color='#2563EB'>{h.get('website')}</font>", subtitle_style),
                ])

            hosp_table = Table(hosp_rows, colWidths=[220, 180, 140])
            hosp_table.setStyle(TableStyle([
                ("BACKGROUND", (0, 0), (-1, 0), PRIMARY_LIGHT),
                ("BOX", (0, 0), (-1, -1), 0.5, PRIMARY),
                ("INNERGRID", (0, 0), (-1, -1), 0.3, BORDER_LIGHT),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("TOPPADDING", (0, 0), (-1, -1), 4),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
                ("LEFTPADDING", (0, 0), (-1, -1), 6),
                ("RIGHTPADDING", (0, 0), (-1, -1), 6),
            ]))
            elements.append(hosp_table)
            elements.append(Spacer(1, 10))

        # 9. Disclaimer Footer
        elements.append(HRFlowable(width="100%", thickness=1, color=BORDER_LIGHT, spaceBefore=4, spaceAfter=6))
        disclaimer_p = Paragraph(
            "<b>CLINICAL & LEGAL DISCLAIMER:</b> This screening report is generated by EyeGuard AI deep learning decision support system. "
            "It is intended solely for preliminary triage, automated risk categorization, and educational support. It DOES NOT replace a comprehensive "
            "clinical examination by a licensed ophthalmologist or retina specialist. No medical treatments or pharmaceutical modifications should be "
            "undertaken without professional consultation.",
            disclaimer_style,
        )
        elements.append(disclaimer_p)

        doc.build(elements)
        return buffer.getvalue()
