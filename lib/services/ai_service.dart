import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../models/scan_result.dart';
import '../models/chat_message.dart';
import '../utils/constants.dart';
import 'dummy_data.dart';

class AIService {
  /// Base API URL dynamically resolved from AppConstants
  static String get baseUrl => AppConstants.baseUrl;

  /// Checks if the FastAPI backend server is reachable and healthy.
  static Future<Map<String, dynamic>?> checkBackendHealth() async {
    try {
      final response = await http
          .get(Uri.parse(AppConstants.healthEndpoint))
          .timeout(const Duration(seconds: 4));

      if (response.statusCode == 200) {
        return jsonDecode(response.body) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      if (kDebugMode) {
        print('Backend health check error: $e');
      }
      return null;
    }
  }

  /// Sends a retinal fundus image to the real FastAPI baseline model.
  /// Generates real classification, confidence percentage, Grad-CAM attention map, and clinical guidance.
  static Future<ScanResult> analyzeRetinaImage({
    required String imagePath,
    Uint8List? imageBytes,
    String? fileName,
    Function(double progress, String currentStep)? onProgressUpdate,
  }) async {
    try {
      onProgressUpdate?.call(0.15, 'Preparing Image & Validating Resolution');
      await Future.delayed(const Duration(milliseconds: 300));

      onProgressUpdate?.call(0.35, 'Connecting to EyeGuard AI Backend');

      final uri = Uri.parse('${AppConstants.predictEndpoint}?generate_gradcam=true');
      final request = http.MultipartRequest('POST', uri);

      if (kIsWeb && imageBytes != null) {
        request.files.add(
          http.MultipartFile.fromBytes(
            'file',
            imageBytes,
            filename: fileName ?? 'retina_scan.jpg',
          ),
        );
      } else {
        request.files.add(
          await http.MultipartFile.fromPath(
            'file',
            imagePath,
          ),
        );
      }

      onProgressUpdate?.call(0.55, 'Running EfficientNetB0 Deep Learning Model');

      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 45),
        onTimeout: () {
          throw Exception(
            'Connection timed out while waiting for AI model inference. '
            'Please ensure the FastAPI backend is running at ${AppConstants.baseUrl}',
          );
        },
      );

      onProgressUpdate?.call(0.75, 'Generating Grad-CAM Visual Heatmap');

      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw Exception(
          'EyeGuard AI server returned HTTP ${response.statusCode}: ${response.body}',
        );
      }

      final Map<String, dynamic> data = jsonDecode(response.body);

      if (data['success'] != true) {
        throw Exception(
          data['error']?.toString() ?? 'Model prediction failed on the server.',
        );
      }

      onProgressUpdate?.call(0.90, 'Synthesizing Clinical Recommendations');
      await Future.delayed(const Duration(milliseconds: 250));

      final ScanResult result = ScanResult.fromJson(data);

      onProgressUpdate?.call(1.0, 'Analysis Complete');

      // Update in-memory history
      DummyDataService.predictionHistory.removeWhere((s) => s.id == result.id);
      DummyDataService.predictionHistory.insert(0, result);

      return result;
    } catch (e) {
      if (kDebugMode) {
        print('AIService.analyzeRetinaImage error: $e');
      }
      rethrow;
    }
  }

  /// Sends a medical question to the real EyeGuard AI chat assistant backend.
  static Future<ChatMessage> sendMessage(String text) async {
    try {
      final response = await http
          .post(
            Uri.parse(AppConstants.chatEndpoint),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'message': text}),
          )
          .timeout(const Duration(seconds: 12));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final String aiReply = data['response']?.toString() ??
            'I could not process your query. Please consult an eye care specialist.';
        final List<String> suggestions = List<String>.from(
          (data['suggestions'] as List?)?.map((e) => e.toString()) ?? [],
        );

        return ChatMessage(
          id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
          sender: 'ai',
          text: aiReply,
          timestamp: DateTime.now(),
          suggestions: suggestions,
        );
      } else {
        throw Exception('Server returned ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('Chat API error: $e');
      }
      return ChatMessage(
        id: 'msg_err_${DateTime.now().millisecondsSinceEpoch}',
        sender: 'ai',
        text: 'Unable to reach the EyeGuard AI assistant at ${AppConstants.baseUrl}. '
            'Please check your backend connection.\n\nError: $e',
        timestamp: DateTime.now(),
        suggestions: [
          'What is Diabetic Retinopathy?',
          'What is Glaucoma?',
          'What foods protect eyesight?',
        ],
      );
    }
  }

  /// Fetches persistent scan history records from the backend.
  static Future<List<ScanResult>> fetchHistory() async {
    try {
      final response = await http
          .get(Uri.parse(AppConstants.historyEndpoint))
          .timeout(const Duration(seconds: 6));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        if (data['success'] == true && data['history'] is List) {
          final List rawList = data['history'];
          final List<ScanResult> results = rawList
              .map((item) => ScanResult.fromJson(Map<String, dynamic>.from(item)))
              .toList();

          if (results.isNotEmpty) {
            DummyDataService.predictionHistory = results;
          }
          return results;
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error fetching backend history: $e');
      }
    }
    return DummyDataService.predictionHistory;
  }

  /// Downloads a real PDF medical screening report from the FastAPI backend.
  static Future<Uint8List> downloadPdfReport({
    required ScanResult scanResult,
    String patientName = 'Ritika',
  }) async {
    try {
      final uri = Uri.parse(
        '${AppConstants.reportEndpoint}/pdf?patient_name=${Uri.encodeComponent(patientName)}',
      );

      final response = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(scanResult.toJson()),
          )
          .timeout(const Duration(seconds: 20));

      if (response.statusCode == 200 && response.bodyBytes.isNotEmpty) {
        return response.bodyBytes;
      } else {
        throw Exception('Failed to generate PDF. Server returned HTTP ${response.statusCode}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('PDF download error: $e');
      }
      rethrow;
    }
  }
}