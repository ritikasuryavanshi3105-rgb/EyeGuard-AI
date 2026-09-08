import '../models/scan_result.dart';
import '../models/user_profile.dart';
import '../models/chat_message.dart';

/// Centralized Mock/Dummy Data Service for EyeGuard AI
class DummyDataService {
  static UserProfile defaultUser = UserProfile(
    id: 'usr_001',
    name: 'Ritika',
    email: 'ritika@example.com',
    phone: '+1 234 567 890',
    avatarUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&q=80',
    totalScans: 12,
    healthScore: 85,
    darkModeEnabled: false,
    notificationsEnabled: true,
  );

  static final List<HospitalSpecialist> verifiedRetinaHospitals = [
    const HospitalSpecialist(
      name: 'Dr. Rajendra Prasad Centre for Ophthalmic Sciences, AIIMS',
      department: 'Vitreoretinal & Macular Diseases Unit',
      city: 'New Delhi',
      location: 'Ansari Nagar, New Delhi 110029',
      helpline: '+91-11-26588500 / 26588700',
      website: 'https://www.aiims.edu/',
      description: 'Apex National Ophthalmic Institute in India with premier vitreoretinal surgical and laser facilities.',
    ),
    const HospitalSpecialist(
      name: 'Sankara Nethralaya (Medical Research Foundation)',
      department: 'Shri Bhagwan Mahavir Vitreoretinal Services',
      city: 'Chennai',
      location: '18, College Road, Nungambakkam, Chennai 600006',
      helpline: '+91-44-42271500 / 28271616',
      website: 'https://www.sankaranethralaya.org/',
      description: 'Pioneering tertiary eye research institution specialized in diabetic retinopathy and macular disease.',
    ),
    const HospitalSpecialist(
      name: 'LV Prasad Eye Institute (LVPEI)',
      department: 'Smt. Kanuri Santhamma Centre for Vitreo-Retinal Diseases',
      city: 'Hyderabad',
      location: 'Kallam Anji Reddy Campus, Banjara Hills, Hyderabad 500034',
      helpline: '+91-40-68102020 / 30612345',
      website: 'https://www.lvpei.org/',
      description: 'WHO Collaborating Centre for Prevention of Blindness and advanced retinal imaging.',
    ),
    const HospitalSpecialist(
      name: 'Narayana Nethralaya Eye Institute',
      department: 'Vitreoretina & Uvea Super-Specialty Clinic',
      city: 'Bengaluru',
      location: '121/C, West of Chord Road, Rajajinagar, Bengaluru 560010',
      helpline: '+91-80-66121400 / 66121401',
      website: 'https://www.narayananethralaya.org/',
      description: 'State-of-the-art super-specialty eye hospital offering anti-VEGF therapy and micro-incision vitrectomy.',
    ),
  ];

  static ScanResult sampleRetinopathyResult = ScanResult(
    id: 'scan_001',
    diseaseName: 'Diabetic Retinopathy',
    confidencePercentage: 96.8,
    severity: DiseaseSeverity.moderate,
    summary: 'AI detected signs of Diabetic Retinopathy with high confidence. Microaneurysms and hemorrhages were observed in the macular region. Please consult an ophthalmologist for confirmation.',
    scanDate: DateTime.now().subtract(const Duration(hours: 2)),
    imageUrl: 'https://images.unsplash.com/photo-1579684385127-1ef15d508118?w=800&q=80',
    conditionOverview: 'Diabetic Retinopathy is a microvascular complication of diabetes mellitus resulting from prolonged hyperglycemia. It damages retinal capillary endothelial cells, causing capillary occlusion, microaneurysms, vascular hyperpermeability, and retinal ischemia.',
    symptoms: [
      'Fluctuating visual clarity and progressive central blurriness',
      'Dark spots, cobwebs, or floating strings in the field of vision (floaters)',
      'Distorted central vision or difficulty reading small text',
      'Impaired color perception and reduced night vision',
    ],
    riskFactors: [
      'Elevated HbA1c / Poor glycemic control',
      'Duration of diabetes (> 5–10 years)',
      'Co-existing systemic hypertension & dyslipidemia',
      'Diabetic nephropathy / Microalbuminuria',
    ],
    gradcamExplanation: 'Grad-CAM visual attention mapping highlights the deep neural network\'s focus on retinal microvascular arcades, localized microaneurysms, dot hemorrhages, and lipid exudates, contributing to the 96.8% Diabetic Retinopathy prediction.',
    classProbabilities: {
      'diabetes': 96.8,
      'hypertension': 1.6,
      'ageDegeneration': 0.8,
      'normal': 0.4,
      'others': 0.4,
    },
    findings: [
      'Presence of microaneurysms near macular region',
      'Hard exudates observed in central retinal area',
      'Mild macular edema risk detected by optical density analysis',
      'Retinal vessel tortuosity index: 1.24 (slightly elevated)',
    ],
    recommendations: [
      'Schedule a dilated eye exam with a retina specialist within 2 weeks.',
      'Maintain strict glycemic control (HbA1c < 7.0%).',
      'Monitor blood pressure and lipid profile regularly.',
      'Perform daily visual acuity self-checks using Amsler grid.',
    ],
    nextSteps: [
      'Urgent: Within 1–2 weeks: Comprehensive Dilated Slit-Lamp Biomicroscopy by an Ophthalmologist / Retina Specialist.',
      'Perform High-Definition Macular & Optic Disc Optical Coherence Tomography (OCT).',
      'Undergo Automated Visual Field Perimetry (Humphrey Field Analyzer) and Tonometry (IOP check).',
      'Maintain strict control over systemic blood glucose (HbA1c < 7.0%) and blood pressure (< 130/80 mmHg).',
      'Self-monitor central vision weekly using an Amsler Grid chart.',
    ],
    recommendedSpecialists: verifiedRetinaHospitals,
    foodsToEat: [
      'Dark leafy greens (Spinach, Kale) rich in Lutein and Zeaxanthin',
      'Fatty fish (Salmon, Mackerel) rich in Omega-3 fatty acids',
      'Citrus fruits and berries rich in Vitamin C and antioxidants',
      'Carrots and sweet potatoes for Vitamin A',
      'Nuts and seeds for Vitamin E',
    ],
    foodsToAvoid: [
      'Refined sugars and high-fructose corn syrups',
      'Trans fats and fried fast foods',
      'Excessive sodium and processed meats',
      'High glycemic index carbohydrates (white bread, sugary drinks)',
    ],
    lifestyleTips: [
      'Follow the 20-20-20 rule during screen use: every 20 mins, look 20 feet away for 20 seconds.',
      'Wear UV400 protective sunglasses outdoors.',
      'Avoid smoking, which exacerbates vascular damage in the retina.',
      'Engage in 30 minutes of moderate aerobic exercise 5 days a week.',
    ],
  );

  static List<ScanResult> predictionHistory = [
    sampleRetinopathyResult,
    ScanResult(
      id: 'scan_002',
      diseaseName: 'Glaucoma',
      confidencePercentage: 85.2,
      severity: DiseaseSeverity.mild,
      summary: 'Increased Cup-to-Disc ratio (0.65) noted. Intraocular pressure check advised.',
      scanDate: DateTime.now().subtract(const Duration(days: 14)),
      imageUrl: 'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=800&q=80',
      conditionOverview: 'Glaucoma is a group of progressive optic neuropathies characterized by retinal ganglion cell apoptosis, structural excavation of the optic nerve head (optic cup), and irreversible visual field loss.',
      symptoms: [
        'Insidious, painless loss of peripheral (side) vision (tunnel vision)',
        'Rainbow-colored halos around bright light sources',
      ],
      riskFactors: [
        'Elevated Intraocular Pressure (IOP > 21 mmHg)',
        'Age over 40–50 years and positive family history',
      ],
      gradcamExplanation: 'Grad-CAM visual attention mapping shows localized gradient activation predominantly over the optic nerve head (optic disc) and neuroretinal rim boundary.',
      classProbabilities: {
        'glaucoma': 85.2,
        'normal': 8.5,
        'others': 3.5,
        'myopia': 2.8,
      },
      findings: ['Cup-to-disc ratio 0.65', 'Slight neuroretinal rim thinning'],
      recommendations: ['Perform Tonometry for IOP', 'Visual field test'],
      nextSteps: [
        'Consult a Glaucoma Specialist for Goldmann Applanation Tonometry.',
        'Perform Automated Visual Field Testing (Humphrey Field Analyzer 24-2).',
        'Undergo Retinal Nerve Fiber Layer (RNFL) OCT imaging.',
      ],
      recommendedSpecialists: verifiedRetinaHospitals,
      foodsToEat: ['Leafy greens', 'Walnuts', 'Green tea'],
      foodsToAvoid: ['Excessive caffeine', 'High sodium'],
      lifestyleTips: ['Avoid heavy lifting', 'Maintain regular sleep'],
    ),
    ScanResult(
      id: 'scan_003',
      diseaseName: 'Normal (Healthy Retina)',
      confidencePercentage: 99.1,
      severity: DiseaseSeverity.normal,
      summary: 'Clear fundus view. No vascular abnormalities, hemorrhages, or lesions detected.',
      scanDate: DateTime.now().subtract(const Duration(days: 35)),
      imageUrl: 'https://images.unsplash.com/photo-1530497610245-94d3c16cda28?w=800&q=80',
      conditionOverview: 'Normal physiological fundus anatomy with distinct optic disc margins, intact foveal reflex, healthy neuroretinal rim, and physiological vasculature.',
      symptoms: [
        'Clear and crisp central visual acuity',
        'Full, unobstructed peripheral visual field',
      ],
      riskFactors: [
        'Prolonged digital display use (Digital Eye Strain)',
        'Unprotected UV exposure outdoors',
      ],
      gradcamExplanation: 'Grad-CAM confirms a physiological foveal contour, sharp optic disc margins, and regular vascular branching without pathological lesion activations.',
      classProbabilities: {
        'normal': 99.1,
        'myopia': 0.4,
        'others': 0.5,
      },
      findings: ['Normal macula', 'Normal optic disc', 'Healthy blood vessels'],
      recommendations: ['Routine annual eye examination'],
      nextSteps: [
        'Schedule a routine annual comprehensive dilated eye examination.',
        'Practice the 20-20-20 rule during prolonged digital device use.',
      ],
      recommendedSpecialists: verifiedRetinaHospitals,
      foodsToEat: ['Balanced Mediterranean diet', 'Berries', 'Eggs'],
      foodsToAvoid: ['Ultra-processed snacks'],
      lifestyleTips: ['Maintain good lighting when reading', 'Stay hydrated'],
    ),
  ];

  static List<ChatMessage> initialChatMessages = [
    ChatMessage(
      id: 'msg_1',
      sender: 'ai',
      text: 'Hello! I\'m your EyeGuard AI health assistant. How can I assist you with eye health or your scan results today?',
      timestamp: DateTime.now().subtract(const Duration(minutes: 10)),
      suggestions: [
        'What is Diabetic Retinopathy?',
        'How often should I scan my retina?',
        'Which foods protect eyesight?',
        'When should I see an ophthalmologist?',
      ],
    ),
  ];

  static List<String> eyeCareTips = [
    'Remember the 20-20-20 rule: Every 20 minutes, look at something 20 feet away for 20 seconds to relieve digital eye strain.',
    'UV radiation can damage retinal cells over time. Wear sunglasses with 100% UV-A and UV-B protection.',
    'Omega-3 fatty acids from fish or flaxseed help maintain the tear film and protect against dry eye syndrome.',
    'Proper indoor lighting prevents fatigue. Avoid reading or looking at high-brightness screens in total darkness.',
  ];
}
