import { ScanResult, UserProfile, ChatMessage } from '../types';

export const initialUser: UserProfile = {
  id: 'usr_001',
  name: 'Ritika',
  email: 'ritika@example.com',
  phone: '+1 234 567 890',
  avatarUrl: 'https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?w=400&q=80',
  totalScans: 12,
  healthScore: 85,
  darkModeEnabled: false,
  notificationsEnabled: true,
};

export const sampleScans: ScanResult[] = [
  {
    id: 'scan_001',
    diseaseName: 'Diabetic Retinopathy',
    confidencePercentage: 96.8,
    severity: 'moderate',
    summary:
      'AI detected signs of Diabetic Retinopathy with high confidence. Microaneurysms and hemorrhages were observed in the macular region. Please consult an ophthalmologist for confirmation.',
    scanDate: 'Oct 24, 2023 • 10:30 AM',
    imageUrl: 'https://images.unsplash.com/photo-1579684385127-1ef15d508118?w=800&q=80',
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
  },
  {
    id: 'scan_002',
    diseaseName: 'Glaucoma Suspect',
    confidencePercentage: 85.2,
    severity: 'mild',
    summary:
      'Increased Cup-to-Disc ratio (0.65) noted. Intraocular pressure check and perimeter visual field testing advised.',
    scanDate: 'Oct 20, 2023 • 09:15 AM',
    imageUrl: 'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=800&q=80',
    findings: [
      'Cup-to-disc ratio measured at 0.65',
      'Slight neuroretinal rim thinning in inferior temporal quadrant',
      'No retinal nerve fiber layer (RNFL) defects noted',
    ],
    recommendations: [
      'Schedule Goldmann Applanation Tonometry for Intraocular Pressure (IOP) measurement',
      'Perform automated visual field analysis (Humphrey Perimetry)',
    ],
    foodsToEat: [
      'Leafy greens (Kale, Spinach)',
      'Walnuts and flaxseeds',
      'Green tea rich in antioxidants',
    ],
    foodsToAvoid: [
      'Excessive caffeine intake (can temporarily increase IOP)',
      'High sodium foods causing fluid retention',
    ],
    lifestyleTips: [
      'Avoid heavy weightlifting or head-down yoga positions that spike eye pressure',
      'Maintain regular aerobic exercise and proper sleep posture',
    ],
  },
  {
    id: 'scan_003',
    diseaseName: 'Normal (Healthy Retina)',
    confidencePercentage: 99.1,
    severity: 'normal',
    summary:
      'Clear fundus view. No vascular abnormalities, hemorrhages, exudates, or optic disc cup elevation detected.',
    scanDate: 'Oct 15, 2023 • 02:45 PM',
    imageUrl: 'https://images.unsplash.com/photo-1530497610245-94d3c16cda28?w=800&q=80',
    findings: [
      'Normal macula and foveal reflex',
      'Distinct optic disc margins with normal cup ratio (0.30)',
      'Healthy retinal vascular caliber and branching pattern',
    ],
    recommendations: [
      'Continue routine annual comprehensive eye examinations',
      'Maintain preventive eye care habits',
    ],
    foodsToEat: [
      'Balanced Mediterranean diet',
      'Fresh berries and colorful vegetables',
    ],
    foodsToAvoid: [
      'Ultra-processed foods',
    ],
    lifestyleTips: [
      'Ensure adequate ambient light during evening reading',
      'Stay well hydrated throughout the day',
    ],
  },
];

export const initialMessages: ChatMessage[] = [
  {
    id: 'msg_1',
    sender: 'ai',
    text: "Hello! I'm your EyeGuard AI health assistant. How can I assist you with eye disease screening, symptoms, or your scan results today?",
    timestamp: '9:41 AM',
    suggestions: [
      'What is Diabetic Retinopathy?',
      'How often should I scan my retina?',
      'Which foods protect eyesight?',
      'When should I see an ophthalmologist?',
    ],
  },
];
