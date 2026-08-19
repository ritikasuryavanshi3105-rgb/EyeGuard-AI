import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/scan_result.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import 'home_screen.dart';
import 'report_screen.dart';
import 'scan_screen.dart';

/// 6. Prediction Result Screen with Grad-CAM Visualization & Probability Breakdown
class PredictionScreen extends StatefulWidget {
  final ScanResult scanResult;

  const PredictionScreen({super.key, required this.scanResult});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  bool _showGradCAM = false;
  Uint8List? _gradcamBytes;

  @override
  void initState() {
    super.initState();
    if (widget.scanResult.gradcamImage != null &&
        widget.scanResult.gradcamImage!.startsWith('data:image')) {
      try {
        final commaIdx = widget.scanResult.gradcamImage!.indexOf(',');
        if (commaIdx != -1) {
          final b64 = widget.scanResult.gradcamImage!.substring(commaIdx + 1);
          _gradcamBytes = base64Decode(b64);
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error decoding Grad-CAM: $e');
        }
      }
    }
  }

  Color _getSeverityColor(DiseaseSeverity severity) {
    switch (severity) {
      case DiseaseSeverity.normal:
        return AppConstants.primaryColor;
      case DiseaseSeverity.mild:
        return Colors.blue;
      case DiseaseSeverity.moderate:
        return AppConstants.warningColor;
      case DiseaseSeverity.severe:
        return AppConstants.errorColor;
    }
  }

  Widget _buildRetinaImage() {
    if (_showGradCAM && _gradcamBytes != null) {
      return Image.memory(
        _gradcamBytes!,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    final imageUrl = widget.scanResult.imageUrl;
    final isNetwork = imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        imageUrl,
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    if (imageUrl.isNotEmpty && !kIsWeb && File(imageUrl).existsSync()) {
      return Image.file(
        File(imageUrl),
        height: 220,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 220,
      color: AppConstants.primaryLight,
      child: const Center(
        child: Icon(
          Icons.remove_red_eye_rounded,
          size: 60,
          color: AppConstants.primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scanResult = widget.scanResult;
    final severityColor = _getSeverityColor(scanResult.severity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Diagnostic Prediction'),
        automaticallyImplyLeading: false,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Retina Image & Grad-CAM Frame
            Stack(
              children: [
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: _buildRetinaImage(),
                  ),
                ),
                if (_gradcamBytes != null)
                  Positioned(
                    bottom: 10,
                    right: 10,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ChoiceChip(
                            label: const Text('Original', style: TextStyle(fontSize: 11)),
                            selected: !_showGradCAM,
                            selectedColor: AppConstants.primaryColor,
                            labelStyle: TextStyle(
                              color: !_showGradCAM ? Colors.white : Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                            backgroundColor: Colors.transparent,
                            onSelected: (_) => setState(() => _showGradCAM = false),
                          ),
                          const SizedBox(width: 4),
                          ChoiceChip(
                            label: const Text('Grad-CAM Heatmap', style: TextStyle(fontSize: 11)),
                            selected: _showGradCAM,
                            selectedColor: Colors.deepOrange,
                            labelStyle: TextStyle(
                              color: _showGradCAM ? Colors.white : Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                            backgroundColor: Colors.transparent,
                            onSelected: (_) => setState(() => _showGradCAM = true),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 20),

            // Main Result Card
            CustomCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Detected Condition',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      // Severity Badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: severityColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          'Severity: ${scanResult.severityLabel}',
                          style: TextStyle(
                            color: severityColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    scanResult.diseaseName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textDark,
                    ),
                  ),
                  const Divider(height: 24),

                  // Confidence Meter Bar
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'AI Confidence',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        '${scanResult.confidencePercentage.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: (scanResult.confidencePercentage / 100).clamp(0.0, 1.0),
                      minHeight: 10,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        AppConstants.primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Summary
                  const Text(
                    'AI Summary',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    scanResult.summary,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Class Probabilities Breakdown (if available)
            if (scanResult.classProbabilities != null &&
                scanResult.classProbabilities!.isNotEmpty) ...[
              CustomCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'All Pathology Probabilities',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...scanResult.classProbabilities!.entries.map((entry) {
                      final isTop = entry.value >= scanResult.confidencePercentage - 0.1;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 3.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.key,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isTop ? FontWeight.bold : FontWeight.normal,
                                color: isTop ? AppConstants.primaryColor : Colors.grey.shade800,
                              ),
                            ),
                            Text(
                              '${entry.value.toStringAsFixed(1)}%',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isTop ? FontWeight.bold : FontWeight.w500,
                                color: isTop ? AppConstants.primaryColor : Colors.grey.shade700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // Action Buttons
            CustomButton(
              text: 'View Medical Report',
              icon: Icons.description_outlined,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ReportScreen(scanResult: scanResult),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),
            CustomButton(
              text: 'Scan Another Image',
              icon: Icons.camera_alt_outlined,
              isOutlined: true,
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const ScanScreen()),
                );
              },
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                  (route) => false,
                );
              },
              child: const Text(
                'Back to Home Dashboard',
                style: TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
