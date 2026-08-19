import os
import base64
from io import BytesIO
from datetime import datetime
from typing import Dict, Any, Optional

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
    """Generates professional, branded EyeGuard AI Medical PDF Screening Reports."""

    @staticmethod
    def generate_pdf_report(scan_data: Dict[str, Any], patient_name: str = "Ritika") -> bytes:
        buffer = BytesIO()
        doc = SimpleDocTemplate(
            buffer,
            pagesize=letter,
            rightMargin=36,
            leftMargin=36,
            topMargin=36,
            bottomMargin=36,
        )

        styles = getSampleStyleSheet()

        # Custom Color Palette
        PRIMARY = colors.HexColor("#0F8A5F")      # Emerald Green
        PRIMARY_LIGHT = colors.HexColor("#E6F4F1")# Light Tint
        DARK_TEXT = colors.HexColor("#181C1E")
        MUTED_TEXT = colors.HexColor("#556B60")
        ACCENT_WARN = colors.HexColor("#D97706")
        ACCENT_DANGER = colors.HexColor("#DC2626")
        ACCENT_SUCCESS = colors.HexColor("#059669")
        BG_LIGHT = colors.HexColor("#F8FAFC")

        # Custom Typography Styles
        title_style = ParagraphStyle(
            "DocTitle",
            parent=styles["Normal"],
            fontName="Helvetica-Bold",
            fontSize=20,
            leading=24,
            textColor=PRIMARY,
        )
        subtitle_style = ParagraphStyle(
            "DocSubTitle",
            parent=styles["Normal"],
            fontName="Helvetica",
            fontSize=9,
            leading=12,
            textColor=MUTED_TEXT,
        )
        section_heading = ParagraphStyle(
            "SectionHeading",
            parent=styles["Normal"],
            fontName="Helvetica-Bold",
            fontSize=12,
            leading=16,
            textColor=PRIMARY,
            spaceAfter=6,
        )
        body_text = ParagraphStyle(
            "Body",
            parent=styles["Normal"],
            fontName="Helvetica",
            fontSize=9,
            leading=13,
            textColor=DARK_TEXT,
        )
        body_bold = ParagraphStyle(
            "BodyBold",
            parent=styles["Normal"],
            fontName="Helvetica-Bold",
            fontSize=9,
            leading=13,
            textColor=DARK_TEXT,
        )
        bullet_item = ParagraphStyle(
            "BulletItem",
            parent=styles["Normal"],
            fontName="Helvetica",
            fontSize=8.5,
            leading=12,
            textColor=DARK_TEXT,
        )
        disclaimer_style = ParagraphStyle(
            "Disclaimer",
            parent=styles["Normal"],
            fontName="Helvetica-Oblique",
            fontSize=7.5,
            leading=10,
            textColor=MUTED_TEXT,
            alignment=1, # Center
        )

        elements = []

        # 1. Header Banner
        header_data = [
            [
                Paragraph("<b>EYEGUARD AI</b><br/><font size=8 color='#556B60'>Intelligent Ophthalmic Screening Platform</font>", title_style),
                Paragraph(
                    f"<b>REPORT ID:</b> #{scan_data.get('id', 'SCAN_N/A')}<br/>"
                    f"<b>DATE:</b> {datetime.now().strftime('%B %d, %Y - %I:%M %p')}<br/>"
                    f"<b>MODEL:</b> EfficientNet-B0 (Trained/Validated)",
                    subtitle_style,
                ),
            ]
        ]
        header_table = Table(header_data, colWidths=[320, 220])
        header_table.setStyle(TableStyle([
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("ALIGN", (1, 0), (1, 0), "RIGHT"),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 8),
        ]))
        elements.append(header_table)
        elements.append(HRFlowable(width="100%", thickness=2, color=PRIMARY, spaceBefore=4, spaceAfter=14))

        # 2. Patient & Exam Information Box
        patient_info_data = [
            [
                Paragraph("<b>Patient Name:</b>", body_bold),
                Paragraph(patient_name, body_text),
                Paragraph("<b>Examination:</b>", body_bold),
                Paragraph("Non-Mydriatic Color Fundus", body_text),
            ],
            [
                Paragraph("<b>Severity Assessment:</b>", body_bold),
                Paragraph(f"<font color='{PRIMARY.hexval()}'><b>{str(scan_data.get('severity', 'Normal')).upper()}</b></font>", body_text),
                Paragraph("<b>AI Confidence:</b>", body_bold),
                Paragraph(f"<b>{scan_data.get('confidence', 0.0)}%</b>", body_text),
            ],
        ]
        patient_table = Table(patient_info_data, colWidths=[110, 160, 110, 160])
        patient_table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, -1), PRIMARY_LIGHT),
            ("BOX", (0, 0), (-1, -1), 0.5, PRIMARY),
            ("INNERGRID", (0, 0), (-1, -1), 0.3, colors.HexColor("#CBD5E1")),
            ("TOPPADDING", (0, 0), (-1, -1), 6),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
        ]))
        elements.append(patient_table)
        elements.append(Spacer(1, 14))

        # 3. Diagnostic Summary & Findings
        elements.append(Paragraph("Diagnostic Screening Summary", section_heading))
        pred_name = scan_data.get("prediction", "Normal")
        summary_text = scan_data.get("summary", "No summary available.")
        
        diag_box_data = [
            [
                Paragraph(f"<b>PRIMARY AI FINDING:</b> <font color='{PRIMARY.hexval()}'>{pred_name}</font>", body_bold)
            ],
            [
                Paragraph(summary_text, body_text)
            ]
        ]
        diag_box = Table(diag_box_data, colWidths=[540])
        diag_box.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, -1), BG_LIGHT),
            ("BOX", (0, 0), (-1, -1), 0.5, colors.HexColor("#CBD5E1")),
            ("TOPPADDING", (0, 0), (-1, -1), 6),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
            ("LEFTPADDING", (0, 0), (-1, -1), 10),
            ("RIGHTPADDING", (0, 0), (-1, -1), 10),
        ]))
        elements.append(diag_box)
        elements.append(Spacer(1, 14))

        # 4. Multi-Class Probability Distribution
        class_probs = scan_data.get("class_probabilities", {})
        if class_probs:
            elements.append(Paragraph("Multi-Class Probability Distribution", section_heading))
            prob_rows = [
                [Paragraph("<b>Pathology / Class</b>", body_bold), Paragraph("<b>Score (%)</b>", body_bold),
                 Paragraph("<b>Pathology / Class</b>", body_bold), Paragraph("<b>Score (%)</b>", body_bold)]
            ]
            items = list(class_probs.items())
            for i in range(0, len(items), 2):
                c1, p1 = items[i]
                c2, p2 = items[i + 1] if (i + 1) < len(items) else ("", "")
                prob_rows.append([
                    Paragraph(c1, body_text),
                    Paragraph(f"{p1}%" if p1 != "" else "", body_text),
                    Paragraph(c2, body_text),
                    Paragraph(f"{p2}%" if p2 != "" else "", body_text),
                ])

            prob_table = Table(prob_rows, colWidths=[180, 90, 180, 90])
            prob_table.setStyle(TableStyle([
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#E2E8F0")),
                ("BOX", (0, 0), (-1, -1), 0.5, colors.HexColor("#CBD5E1")),
                ("INNERGRID", (0, 0), (-1, -1), 0.3, colors.HexColor("#E2E8F0")),
                ("TOPPADDING", (0, 0), (-1, -1), 4),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 4),
                ("LEFTPADDING", (0, 0), (-1, -1), 6),
                ("RIGHTPADDING", (0, 0), (-1, -1), 6),
            ]))
            elements.append(prob_table)
            elements.append(Spacer(1, 14))

        # 5. Clinical Findings & Recommendations Table
        findings = scan_data.get("findings", [])
        recommendations = scan_data.get("recommendations", [])

        findings_p = [Paragraph(f"• {f}", bullet_item) for f in findings]
        recs_p = [Paragraph(f"• {r}", bullet_item) for r in recommendations]

        two_col_data = [
            [
                Paragraph("<b>Detailed Clinical Observations</b>", body_bold),
                Paragraph("<b>Actionable Recommendations</b>", body_bold),
            ],
            [
                findings_p if findings_p else Paragraph("None noted.", bullet_item),
                recs_p if recs_p else Paragraph("Routine checkup advised.", bullet_item),
            ]
        ]
        two_col_table = Table(two_col_data, colWidths=[265, 265])
        two_col_table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (-1, 0), PRIMARY_LIGHT),
            ("BOX", (0, 0), (-1, -1), 0.5, PRIMARY),
            ("INNERGRID", (0, 0), (-1, -1), 0.3, colors.HexColor("#CBD5E1")),
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("TOPPADDING", (0, 0), (-1, -1), 6),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
        ]))
        elements.append(two_col_table)
        elements.append(Spacer(1, 14))

        # 6. Dietary & Lifestyle Support
        foods_to_eat = scan_data.get("foods_to_eat", [])
        foods_to_avoid = scan_data.get("foods_to_avoid", [])
        diet_data = [
            [
                Paragraph("<b>Recommended Foods (Eat More)</b>", body_bold),
                Paragraph("<b>Foods to Limit / Avoid</b>", body_bold),
            ],
            [
                [Paragraph(f"✓ {food}", bullet_item) for food in foods_to_eat],
                [Paragraph(f"✗ {food}", bullet_item) for food in foods_to_avoid],
            ]
        ]
        diet_table = Table(diet_data, colWidths=[265, 265])
        diet_table.setStyle(TableStyle([
            ("BACKGROUND", (0, 0), (0, 0), colors.HexColor("#DCFCE7")), # light green
            ("BACKGROUND", (1, 0), (1, 0), colors.HexColor("#FEE2E2")), # light red
            ("BOX", (0, 0), (-1, -1), 0.5, colors.HexColor("#CBD5E1")),
            ("INNERGRID", (0, 0), (-1, -1), 0.3, colors.HexColor("#CBD5E1")),
            ("VALIGN", (0, 0), (-1, -1), "TOP"),
            ("TOPPADDING", (0, 0), (-1, -1), 5),
            ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
            ("LEFTPADDING", (0, 0), (-1, -1), 8),
            ("RIGHTPADDING", (0, 0), (-1, -1), 8),
        ]))
        elements.append(diet_table)
        elements.append(Spacer(1, 16))

        # 7. Disclaimer Footer
        elements.append(HRFlowable(width="100%", thickness=1, color=colors.HexColor("#CBD5E1"), spaceBefore=4, spaceAfter=8))
        disclaimer_p = Paragraph(
            "<b>LEGAL & MEDICAL DISCLAIMER:</b> This report is generated by EyeGuard AI deep learning decision support system. "
            "It is intended solely for preliminary triage and risk assessment and DOES NOT constitute a definitive medical diagnosis. "
            "A comprehensive examination by a licensed ophthalmologist or optometrist is required for clinical decision-making.",
            disclaimer_style
        )
        elements.append(disclaimer_p)

        doc.build(elements)
        return buffer.getvalue()
