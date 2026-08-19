import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:eyeguard_ai/main.dart';
import 'package:eyeguard_ai/models/scan_result.dart';
import 'package:eyeguard_ai/models/chat_message.dart';
import 'package:eyeguard_ai/screens/splash_screen.dart';
import 'package:eyeguard_ai/utils/constants.dart';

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

  test('ScanResult model JSON serialization and parsing test', () {
    final Map<String, dynamic> sampleJson = {
      'id': 'scan_test_101',
      'prediction': 'Diabetic Retinopathy',
      'confidence': 94.5,
      'severity': 'moderate',
      'summary': 'Microaneurysms detected in macular region.',
      'scan_date': '2026-08-18T20:00:00.000Z',
      'image_url': 'local_path.jpg',
      'gradcam_image': 'data:image/jpeg;base64,samplebase64string',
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
    expect(result.classProbabilities!['diabetes'], 94.5);
    expect(result.findings.length, 2);

    final serialized = result.toJson();
    expect(serialized['id'], 'scan_test_101');
    expect(serialized['confidence'], 94.5);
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