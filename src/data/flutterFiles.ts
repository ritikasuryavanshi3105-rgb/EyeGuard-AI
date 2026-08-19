export interface FlutterCodeFile {
  path: string;
  name: string;
  category: 'Main' | 'Screens' | 'Widgets' | 'Models' | 'Services' | 'Theme & Utils';
  code: string;
}

export const flutterCodeFiles: FlutterCodeFile[] = [
  {
    path: 'lib/main.dart',
    name: 'main.dart',
    category: 'Main',
    code: `import 'package:flutter/material.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';
import 'utils/constants.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const EyeGuardApp());
}

/// Main Application Entry Point
class EyeGuardApp extends StatelessWidget {
  const EyeGuardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const SplashScreen(),
    );
  }
}`
  },
  {
    path: 'pubspec.yaml',
    name: 'pubspec.yaml',
    category: 'Main',
    code: `name: eyeguard_ai
description: AI-Powered Eye Disease Detection System built with Flutter and Material 3.
publish_to: 'none'
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.6
  google_fonts: ^6.1.0
  intl: ^0.19.0
  fl_chart: ^0.68.0

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
  assets:
    - assets/`
  },
  {
    path: 'lib/theme/app_theme.dart',
    name: 'app_theme.dart',
    category: 'Theme & Utils',
    code: `import 'package:flutter/material.dart';
import '../utils/constants.dart';

class AppTheme {
  static ThemeData get lightTheme {
    const primaryColor = AppConstants.primaryColor;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: AppConstants.backgroundColor,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.light,
        primary: primaryColor,
        onPrimary: Colors.white,
        primaryContainer: AppConstants.primaryLight,
        onPrimaryContainer: AppConstants.primaryDark,
        surface: AppConstants.surfaceColor,
        onSurface: AppConstants.textDark,
        error: AppConstants.errorColor,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: true,
        scrolledUnderElevation: 0,
      ),
    );
  }

  static ThemeData get darkTheme {
    const primaryColor = AppConstants.primaryColor;
    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      primaryColor: primaryColor,
      scaffoldBackgroundColor: const Color(0xFF121416),
      colorScheme: ColorScheme.fromSeed(
        seedColor: primaryColor,
        brightness: Brightness.dark,
        primary: const Color(0xFF26A678),
        onPrimary: Colors.white,
      ),
    );
  }
}`
  },
  {
    path: 'lib/screens/splash_screen.dart',
    name: 'splash_screen.dart',
    category: 'Screens',
    code: `import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.remove_red_eye_rounded, size: 70, color: AppConstants.primaryColor),
            const SizedBox(height: 24),
            Text(AppConstants.appName, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: AppConstants.primaryColor)),
            Text(AppConstants.appTagline, style: TextStyle(fontSize: 14, color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }
}`
  },
  {
    path: 'lib/screens/home_screen.dart',
    name: 'home_screen.dart',
    category: 'Screens',
    code: `import 'package:flutter/material.dart';
import '../services/dummy_data.dart';
import '../utils/constants.dart';
import '../widgets/health_score_card.dart';
import '../widgets/prediction_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = DummyDataService.defaultUser;
    final recentScan = DummyDataService.predictionHistory.first;

    return Scaffold(
      appBar: AppBar(
        title: Text('Hello, ' + user.name + ' 👋'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            HealthScoreCard(healthScore: user.healthScore),
            const SizedBox(height: 20),
            PredictionCard(scan: recentScan, onViewReport: () {}),
          ],
        ),
      ),
    );
  }
}`
  },
  {
    path: 'lib/services/ai_service.dart',
    name: 'ai_service.dart',
    category: 'Services',
    code: `import '../models/scan_result.dart';
import 'dummy_data.dart';

class AIService {
  // TODO: FastAPI endpoint /predict connection
  static Future<ScanResult> analyzeRetinaImage({
    required String imagePath,
    Function(double progress, String currentStep)? onProgressUpdate,
  }) async {
    await Future.delayed(const Duration(seconds: 2));
    return DummyDataService.sampleRetinopathyResult;
  }
}`
  },
];
