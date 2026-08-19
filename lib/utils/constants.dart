import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// App Constants for EyeGuard AI
class AppConstants {
  static const String appName = 'EyeGuard AI';
  static const String appTagline = 'AI-Powered Eye Disease Detection System';
  static const String appVersion = '1.0.0';

  // Theme Colors
  static const Color primaryColor = Color(0xFF0F8A5F); // Emerald Green
  static const Color primaryLight = Color(0xFFE6F4F1);
  static const Color primaryDark = Color(0xFF0A5C3F);
  static const Color backgroundColor = Color(0xFFFFFFFF);
  static const Color surfaceColor = Color(0xFFF7FAFC);
  static const Color textDark = Color(0xFF181C1E);
  static const Color textMuted = Color(0xFF6E7A72);
  static const Color errorColor = Color(0xFFBA1A1A);
  static const Color warningColor = Color(0xFFE65100);
  static const Color successColor = Color(0xFF0F8A5F);

  /// Custom server IP address if running on a physical Android/iOS device over LAN.
  /// Example: '192.168.1.15' or 'http://192.168.1.15:8000'
  /// Leave null to automatically use Android Emulator (10.0.2.2) or Web/Desktop (localhost).
  static String? customServerHost;

  /// Dynamic API Base URL resolution:
  /// - Android Emulator: http://10.0.2.2:8000
  /// - Web / Desktop / Localhost: http://localhost:8000
  /// - Physical device: uses customServerHost when provided
  static String get baseUrl {
    if (customServerHost != null && customServerHost!.trim().isNotEmpty) {
      final host = customServerHost!.trim();
      if (host.startsWith('http://') || host.startsWith('https://')) {
        return host.endsWith('/') ? host.substring(0, host.length - 1) : host;
      }
      return 'http://$host:8000';
    }

    if (kIsWeb) {
      return 'http://localhost:8000';
    }

    if (defaultTargetPlatform == TargetPlatform.android) {
      // Default gateway for Android Emulator accessing host machine
      return 'http://10.0.2.2:8000';
    }

    return 'http://localhost:8000';
  }

  static String get predictEndpoint => '$baseUrl/predict';
  static String get healthEndpoint => '$baseUrl/';
  static String get chatEndpoint => '$baseUrl/chat';
  static String get historyEndpoint => '$baseUrl/history';
  static String get reportEndpoint => '$baseUrl/report';
}
