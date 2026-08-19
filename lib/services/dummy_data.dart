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

  static ScanResult sampleRetinopathyResult = ScanResult(
    id: 'scan_001',
    diseaseName: 'Diabetic Retinopathy',
    confidencePercentage: 96.8,
    severity: DiseaseSeverity.moderate,
    summary: 'AI detected signs of Diabetic Retinopathy with high confidence. Microaneurysms and hemorrhages were observed in the macular region. Please consult an ophthalmologist for confirmation.',
    scanDate: DateTime.now().subtract(const Duration(hours: 2)),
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
  );

  static List<ScanResult> predictionHistory = [
    ScanResult(
      id: 'scan_001',
      diseaseName: 'Diabetic Retinopathy',
      confidencePercentage: 96.8,
      severity: DiseaseSeverity.moderate,
      summary: 'Signs of moderate diabetic retinopathy detected in macular zone.',
      scanDate: DateTime.now().subtract(const Duration(days: 2)),
      imageUrl: 'https://images.unsplash.com/photo-1579684385127-1ef15d508118?w=800&q=80',
      findings: ['Microaneurysms', 'Hard exudates'],
      recommendations: ['Consult retina specialist', 'Check blood sugar'],
      foodsToEat: ['Spinach', 'Salmon', 'Carrots'],
      foodsToAvoid: ['Refined sugar', 'Trans fats'],
      lifestyleTips: ['Follow 20-20-20 rule', 'Wear sunglasses'],
    ),
    ScanResult(
      id: 'scan_002',
      diseaseName: 'Glaucoma Suspect',
      confidencePercentage: 85.2,
      severity: DiseaseSeverity.mild,
      summary: 'Increased Cup-to-Disc ratio (0.65) noted. Intraocular pressure check advised.',
      scanDate: DateTime.now().subtract(const Duration(days: 14)),
      imageUrl: 'https://images.unsplash.com/photo-1584515979956-d9f6e5d09982?w=800&q=80',
      findings: ['Cup-to-disc ratio 0.65', 'Slight neuroretinal rim thinning'],
      recommendations: ['Perform Tonometry for IOP', 'Visual field test'],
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
      findings: ['Normal macula', 'Normal optic disc', 'Healthy blood vessels'],
      recommendations: ['Routine annual eye examination'],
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
