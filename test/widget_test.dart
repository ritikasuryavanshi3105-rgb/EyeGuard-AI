import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:eyeguard_ai/main.dart';
import 'package:eyeguard_ai/models/scan_result.dart';
import 'package:eyeguard_ai/models/chat_message.dart';
import 'package:eyeguard_ai/screens/scan_screen.dart';
import 'package:eyeguard_ai/screens/report_screen.dart';
import 'package:eyeguard_ai/services/dummy_data.dart';
import 'package:eyeguard_ai/services/image_quality_service.dart';
import 'package:eyeguard_ai/utils/constants.dart';
import 'package:eyeguard_ai/widgets/eye_position_overlay.dart';
import 'package:eyeguard_ai/widgets/quality_indicator.dart';

void main() {
  testWidgets('EyeGuard AI App and SplashScreen test', (WidgetTester tester) async {
    await tester.pumpWidget(const EyeGuardApp());

    // Verify app name in splash
    expect(find.text(AppConstants.appName), findsOneWidget);
    expect(find.text(AppConstants.appTagline), findsOneWidget);

    // Advance splash screen timer and animation
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
  });

  testWidgets('ScanScreen renders guided scanner and gallery options', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: ScanScreen(),
      ),
    );

    // Verify Scan Screen elements
    expect(find.text('Scan Retina'), findsOneWidget);
    expect(find.text('Guided Eye Camera Scanner'), findsOneWidget);
    expect(find.text('Launch Guided Scanner'), findsOneWidget);
    expect(find.text('Upload from Gallery'), findsOneWidget);
    expect(find.text('Guided Scanning Tips'), findsOneWidget);
    expect(find.byIcon(Icons.camera_alt_outlined), findsOneWidget);
    expect(find.byIcon(Icons.photo_library_outlined), findsOneWidget);
  });

  test('ImageQualityService detects dark, bright, and sharp synthetic images', () {
    // 1. Create pure black image (too dark)
    final darkImg = img.Image(width: 100, height: 100);
    img.fill(darkImg, color: img.ColorRgb8(5, 5, 5));
    final darkBytes = Uint8List.fromList(img.encodeJpg(darkImg));

    final darkAssessment = ImageQualityService.analyzeImageBytes(darkBytes);
    expect(darkAssessment.lighting.level, MetricLevel.poor);
    expect(darkAssessment.isAcceptable, isFalse);
    expect(darkAssessment.overallScore, lessThan(50.0));

    // 2. Create balanced patterned image with contrast & edges
    final balancedImg = img.Image(width: 120, height: 120);
    img.fill(balancedImg, color: img.ColorRgb8(160, 160, 160));
    // Draw a center dark circle (pupil/iris)
    img.fillCircle(balancedImg, x: 60, y: 60, radius: 24, color: img.ColorRgb8(20, 20, 20));
    // Draw fine edge lines (iris texture / sharpness)
    for (int i = 0; i < 120; i += 4) {
      img.drawLine(balancedImg, x1: i, y1: 0, x2: i, y2: 120, color: img.ColorRgb8(220, 220, 220));
    }
    final balancedBytes = Uint8List.fromList(img.encodeJpg(balancedImg));

    final balancedAssessment = ImageQualityService.analyzeImageBytes(balancedBytes);
    expect(balancedAssessment.overallScore, greaterThan(60.0));
    expect(balancedAssessment.lighting.level != MetricLevel.poor, isTrue);
  });

  testWidgets('QualityIndicator renders status chips and score meter', (WidgetTester tester) async {
    const assessment = QualityAssessment(
      overallScore: 88.0,
      isAcceptable: true,
      primaryGuidance: '✓ Image quality good — Ready to scan',
      lighting: LightingEvaluation(
        level: MetricLevel.good,
        label: 'Good ✓',
        score: 92.0,
        averageLuminance: 135.0,
      ),
      focus: FocusEvaluation(
        level: MetricLevel.good,
        label: 'Sharp ✓',
        score: 86.0,
        laplacianVariance: 240.0,
      ),
      position: PositionEvaluation(
        level: MetricLevel.good,
        label: 'Centered ✓',
        score: 90.0,
        centerOffsetX: 0.02,
        centerOffsetY: 0.01,
        coverageRatio: 0.55,
      ),
      stability: StabilityEvaluation(
        level: MetricLevel.good,
        label: 'Steady ✓',
        score: 95.0,
        motionDelta: 2.0,
      ),
    );

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: QualityIndicator(
            quality: assessment,
            showDisclaimer: true,
          ),
        ),
      ),
    );

    expect(find.text('✓ Image quality good — Ready to scan'), findsOneWidget);
    expect(find.text('88%'), findsOneWidget);
    expect(find.text('Lighting'), findsOneWidget);
    expect(find.text('Focus'), findsOneWidget);
    expect(find.text('Position'), findsOneWidget);
    expect(find.text('Steady'), findsOneWidget);
    expect(find.text('Good ✓'), findsOneWidget);
    expect(find.text('Sharp ✓'), findsOneWidget);
    expect(find.text('Centered ✓'), findsOneWidget);
    expect(find.text('Steady ✓'), findsOneWidget);
  });

  testWidgets('EyePositionOverlay renders guide and countdown', (WidgetTester tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: EyePositionOverlay(
            quality: QualityAssessment.initial(),
            countdownSeconds: 3,
          ),
        ),
      ),
    );

    // Verify countdown number is rendered
    expect(find.text('3'), findsOneWidget);
  });

  testWidgets('ReportScreen renders detailed diagnosis, Grad-CAM, next steps, and hospital directory', (WidgetTester tester) async {
    final sample = DummyDataService.sampleRetinopathyResult;

    await tester.pumpWidget(
      MaterialApp(
        home: ReportScreen(scanResult: sample),
      ),
    );

    // Verify Header & Diagnosis
    expect(find.text('AI Medical Report'), findsOneWidget);
    expect(find.text('EYEGUARD AI CLINICAL REPORT'), findsOneWidget);
    expect(find.text('Diabetic Retinopathy'), findsOneWidget);
    expect(find.text('Grad-CAM Neural Attention Analysis'), findsOneWidget);
    expect(find.text('About Diabetic Retinopathy'), findsOneWidget);
    expect(find.text('Key Symptoms to Monitor:'), findsOneWidget);
    expect(find.text('Associated Risk Factors:'), findsOneWidget);
    expect(find.text('Multi-Pathology Probability Distribution'), findsNothing);
    expect(find.text('Detailed Clinical Findings'), findsOneWidget);
    expect(find.text('Recommended Clinical Next Steps'), findsOneWidget);
    expect(find.text('Verified Ophthalmology Referral Centers'), findsOneWidget);
    expect(find.text('Download Official PDF Report'), findsOneWidget);
  });

  test('ScanResult model JSON serialization and parsing test with enriched fields', () {
    final Map<String, dynamic> sampleJson = {
      'id': 'scan_test_101',
      'prediction': 'Diabetic Retinopathy',
      'confidence': 94.5,
      'severity': 'moderate',
      'summary': 'Microaneurysms detected in macular region.',
      'scan_date': '2026-08-18T20:00:00.000Z',
      'image_url': 'local_path.jpg',
      'gradcam_image': 'data:image/jpeg;base64,samplebase64string',
      'condition_overview': 'Diabetic Retinopathy is a microvascular complication of diabetes.',
      'symptoms': ['Floaters', 'Blurred vision'],
      'risk_factors': ['High HbA1c', 'Hypertension'],
      'gradcam_explanation': 'Attention mapping focuses on microvascular arcades.',
      'class_probabilities': {
        'ageDegeneration': 1.2,
        'cataract': 0.5,
        'diabetes': 94.5,
        'glaucoma': 1.0,
        'hypertension': 1.5,
        'myopia': 0.3,
        'normal': 0.8,
        'others': 0.2,
      },
      'findings': ['Microaneurysms near macula', 'Hard exudates'],
      'recommendations': ['Consult retina specialist'],
      'next_steps': ['OCT Macular Scan within 2 weeks', 'Slit-lamp exam'],
      'recommended_specialists': [
        {
          'name': 'Dr. Rajendra Prasad Centre for Ophthalmic Sciences, AIIMS',
          'department': 'Vitreoretinal & Macular Diseases Unit',
          'city': 'New Delhi',
          'location': 'Ansari Nagar, New Delhi 110029',
          'helpline': '+91-11-26588500',
          'website': 'https://www.aiims.edu/',
          'description': 'Apex National Ophthalmic Institute in India.',
        }
      ],
      'foods_to_eat': ['Spinach', 'Salmon'],
      'foods_to_avoid': ['Refined sugar'],
      'lifestyle_tips': ['Follow 20-20-20 rule'],
    };

    final result = ScanResult.fromJson(sampleJson);
    expect(result.id, 'scan_test_101');
    expect(result.diseaseName, 'Diabetic Retinopathy');
    expect(result.confidencePercentage, 94.5);
    expect(result.severity, DiseaseSeverity.moderate);
    expect(result.gradcamImage, isNotNull);
    expect(result.conditionOverview, 'Diabetic Retinopathy is a microvascular complication of diabetes.');
    expect(result.symptoms.length, 2);
    expect(result.riskFactors.length, 2);
    expect(result.nextSteps.length, 2);
    expect(result.recommendedSpecialists.length, 1);
    expect(result.recommendedSpecialists[0].name, 'Dr. Rajendra Prasad Centre for Ophthalmic Sciences, AIIMS');
    expect(result.classProbabilities!['diabetes'], 94.5);
    expect(result.findings.length, 2);

    final serialized = result.toJson();
    expect(serialized['id'], 'scan_test_101');
    expect(serialized['confidence'], 94.5);
    expect(serialized['condition_overview'], isNotNull);
    expect(serialized['recommended_specialists'], isNotEmpty);
  });

  test('ChatMessage model test', () {
    final msg = ChatMessage(
      id: 'msg_01',
      sender: 'ai',
      text: 'Diabetic retinopathy is a microvascular condition.',
      timestamp: DateTime.now(),
      suggestions: ['What are the symptoms?'],
    );
    expect(msg.isUser, isFalse);
    expect(msg.suggestions!.length, 1);
  });
}