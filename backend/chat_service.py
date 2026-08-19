import re
from typing import Dict, Any, List, Tuple


class AIChatService:
    """Medical AI Chat Assistant with comprehensive ophthalmic knowledge base."""

    KNOWLEDGE_BASE = [
        {
            "keywords": ["diabet", "retinopathy", "sugar", "glucose", "hba1c", "microaneurysm"],
            "response": (
                "**Diabetic Retinopathy** is an eye condition caused by prolonged high blood sugar levels "
                "damaging the delicate retinal microvessels.\n\n"
                "• **Key Features:** Early stages (Non-Proliferative) cause microaneurysms and dot-blot hemorrhages. "
                "Advanced stages (Proliferative) can lead to neovascularization and macular edema.\n"
                "• **Prevention & Management:** Strict glycemic control (HbA1c < 7%), blood pressure management, and "
                "annual dilated retinal exams are essential for early detection."
            ),
            "suggestions": [
                "What are early symptoms of Diabetic Retinopathy?",
                "Which foods help manage diabetic eye risks?",
                "How often should a diabetic get eye scans?",
            ],
        },
        {
            "keywords": ["glaucoma", "pressure", "iop", "optic", "cup", "disc", "tunnel vision", "tonometry"],
            "response": (
                "**Glaucoma** is often called the 'silent thief of sight' because it can gradually damage the optic nerve "
                "without noticeable pain or early symptoms.\n\n"
                "• **Mechanisms:** Often associated with elevated Intraocular Pressure (IOP) that causes progressive "
                "cupping of the optic disc and peripheral visual field loss.\n"
                "• **Clinical Guidance:** Regular tonometry (pressure checks) and OCT scans of the retinal nerve fiber layer "
                "help catch glaucoma before permanent central vision loss occurs."
            ),
            "suggestions": [
                "What is a normal eye pressure (IOP)?",
                "Can glaucoma be reversed or cured?",
                "What tests diagnose glaucoma?",
            ],
        },
        {
            "keywords": ["cataract", "cloudy", "lens", "blur", "blurry", "glare", "halo"],
            "response": (
                "**Cataracts** occur when the natural crystalline lens of your eye becomes cloudy, typically due to "
                "aging, UV exposure, or metabolic changes.\n\n"
                "• **Common Symptoms:** Cloudy or foggy vision, heightened glare/halos around night lights, and faded colors.\n"
                "• **Treatment:** Early cataracts can be managed with updated corrective lenses and bright lighting. "
                "Modern cataract surgery with intraocular lens (IOL) implantation is exceptionally safe and highly effective."
            ),
            "suggestions": [
                "How does cataract surgery work?",
                "Can eye drops cure cataracts?",
                "How to protect eyes from cataracts?",
            ],
        },
        {
            "keywords": ["amd", "macular", "degeneration", "drusen", "amsler", "central vision", "age"],
            "response": (
                "**Age-Related Macular Degeneration (AMD)** affects the macula—the center of the retina responsible for "
                "sharp, straight-ahead vision needed for reading and driving.\n\n"
                "• **Dry AMD:** Characterized by yellowish lipid deposits called 'drusen' and gradual thinning of retinal pigment.\n"
                "• **Wet AMD:** Faster progressing due to abnormal choroidal vessel growth beneath the macula.\n"
                "• **Protection:** AREDS-2 antioxidant formulation (Lutein, Zeaxanthin, Zinc, Vit C/E) and self-monitoring with an Amsler grid."
            ),
            "suggestions": [
                "How do I use an Amsler Grid at home?",
                "What is the difference between Dry and Wet AMD?",
                "Which vitamins support macular health?",
            ],
        },
        {
            "keywords": ["hypertens", "blood pressure", "bp", "arterio", "nicking", "vascular"],
            "response": (
                "**Hypertensive Retinopathy** occurs when chronically elevated systemic blood pressure causes structural "
                "changes in retinal arterioles.\n\n"
                "• **Retinal Indicators:** Generalized arteriolar narrowing, arteriovenous (AV) nicking, copper/silver wiring, "
                "and flame hemorrhages in severe cases.\n"
                "• **Action Plan:** Managing blood pressure through dietary sodium reduction, exercise, and prescribed medication "
                "is vital for reversing or halting retinal damage."
            ),
            "suggestions": [
                "Can high blood pressure cause permanent blindness?",
                "What diet reduces hypertensive eye damage?",
                "How quickly do retinal vessels respond to BP control?",
            ],
        },
        {
            "keywords": ["myopia", "nearsighted", "short", "glasses", "axial", "elongation"],
            "response": (
                "**Pathological Myopia** is severe nearsightedness where the eyeball elongates excessively.\n\n"
                "• **Retinal Implications:** The stretched retina is thinner and has higher susceptibility to peripheral "
                "retinal tears, lattice degeneration, and retinal detachment.\n"
                "• **Care Advice:** Schedule regular dilated peripheral fundus exams and seek immediate emergency care if you "
                "see sudden showers of floaters or lightning flashes."
            ),
            "suggestions": [
                "What are warning signs of retinal detachment?",
                "Can screen time increase myopia?",
                "How does outdoor sunlight protect children's eyesight?",
            ],
        },
        {
            "keywords": ["food", "diet", "nutrition", "eat", "vitamin", "supplement", "spinach", "omega"],
            "response": (
                "**Optimal Eye Nutrition & Superfoods:**\n\n"
                "1. **Lutein & Zeaxanthin:** Spinach, kale, egg yolks (acts as internal sunglasses protecting the macula).\n"
                "2. **Omega-3 Fatty Acids:** Salmon, sardines, flaxseeds (nourishes the retinal photoreceptor membranes and tear film).\n"
                "3. **Vitamin A / Beta-Carotene:** Carrots, sweet potatoes (supports rhodopsin production for night vision).\n"
                "4. **Vitamin C & E:** Citrus fruits, almonds (neutralizes free-radical oxidative stress).\n"
                "5. **Zinc:** Legumes and nuts (transports Vitamin A from liver to retina)."
            ),
            "suggestions": [
                "Are AREDS-2 supplements beneficial for everyone?",
                "What foods should I avoid to protect eye health?",
                "Does drinking water relieve dry eyes?",
            ],
        },
        {
            "keywords": ["strain", "20-20-20", "screen", "computer", "dry", "tired", "headache"],
            "response": (
                "**Digital Eye Strain & Screen Hygiene:**\n\n"
                "• **The 20-20-20 Rule:** Every 20 minutes, take a 20-second break to look at an object at least 20 feet away.\n"
                "• **Blinking Frequency:** Blinking drops by ~50% when staring at screens. Consciously blink to maintain tear film.\n"
                "• **Environment:** Position monitors 20-28 inches away, slightly below eye level, and eliminate harsh glare.\n"
                "• **Hydration & Drops:** Use preservative-free lubricating artificial tears if dryness occurs."
            ),
            "suggestions": [
                "Do blue light glasses actually reduce eye strain?",
                "What is the best lighting setup for computer work?",
                "How do artificial tears help dry eyes?",
            ],
        },
        {
            "keywords": ["emergency", "flash", "lightning", "curtain", "shadow", "pain", "loss", "blind"],
            "response": (
                "🚨 **Ophthalmic Emergency Alert:**\n\n"
                "If you experience any of the following, seek immediate emergency medical care (ER or emergency ophthalmology clinic):\n"
                "• Sudden, painless loss of vision in one or both eyes.\n"
                "• Sudden onset of flashes of light or dozens of new floaters.\n"
                "• A dark curtain or shadow falling across your visual field.\n"
                "• Severe eye pain associated with headache, nausea, or rainbow halos around lights.\n\n"
                "Time is critical in preserving retinal tissue in retinal tears, detachments, or acute angle-closure glaucoma."
            ),
            "suggestions": [
                "Find nearest emergency eye care",
                "What should I do while waiting for medical help?",
                "Can retinal tears be repaired with laser?",
            ],
        },
        {
            "keywords": ["scan", "result", "confidence", "report", "accuracy", "model"],
            "response": (
                "**Understanding Your EyeGuard AI Scan Result:**\n\n"
                "• **Confidence Score:** Represents the deep neural network's statistical probability for the classified pathology.\n"
                "• **Grad-CAM Attention Map:** The colored heatmap highlights the specific retinal regions (fovea, optic disc, vessels) "
                "that influenced the AI prediction most heavily.\n"
                "• **Clinical Action:** A 'Normal' scan suggests good baseline health but does not replace routine exams. "
                "Any 'Moderate' or 'Severe' detection warrants prompt clinical verification by an eye-care specialist."
            ),
            "suggestions": [
                "How accurate is the AI model?",
                "How do I export and share my PDF report?",
                "Where can I find my past scans?",
            ],
        },
    ]

    DEFAULT_RESPONSE = (
        "I'm your **EyeGuard AI Ophthalmic Assistant**. I can help you understand retinal scan results, "
        "eye diseases (such as Diabetic Retinopathy, Glaucoma, Cataract, AMD), dietary nutrition for vision, "
        "and preventive eye-care practices.\n\n"
        "How can I help you today?"
    )

    DEFAULT_SUGGESTIONS = [
        "What is Diabetic Retinopathy?",
        "How does the 20-20-20 rule work?",
        "What foods protect retinal health?",
        "When should I visit an eye specialist?",
    ]

    @classmethod
    def answer_query(cls, user_text: str) -> Dict[str, Any]:
        cleaned = user_text.lower().strip()

        best_match = None
        max_score = 0

        for item in cls.KNOWLEDGE_BASE:
            score = sum(1 for kw in item["keywords"] if re.search(r"\b" + re.escape(kw), cleaned))
            if score > max_score:
                max_score = score
                best_match = item

        if best_match and max_score > 0:
            return {
                "success": True,
                "response": best_match["response"],
                "suggestions": best_match["suggestions"],
            }

        return {
            "success": True,
            "response": cls.DEFAULT_RESPONSE,
            "suggestions": cls.DEFAULT_SUGGESTIONS,
        }
