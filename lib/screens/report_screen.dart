import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../models/scan_result.dart';
import '../services/ai_service.dart';
import '../services/dummy_data.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';

/// 7. AI Medical Report Screen with Real PDF Generation & Comprehensive Clinical Guidance
class ReportScreen extends StatefulWidget {
  final ScanResult scanResult;

  const ReportScreen({super.key, required this.scanResult});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _isDownloadingPdf = false;
  bool _showGradCAM = true;
  Uint8List? _gradcamBytes;

  @override
  void initState() {
    super.initState();
    _decodeGradCAM();
  }

  void _decodeGradCAM() {
    final gradcam = widget.scanResult.gradcamImage;
    if (gradcam != null && gradcam.startsWith('data:image')) {
      try {
        final commaIdx = gradcam.indexOf(',');
        if (commaIdx != -1) {
          final b64 = gradcam.substring(commaIdx + 1);
          _gradcamBytes = base64Decode(b64);
        }
      } catch (e) {
        if (kDebugMode) {
          print('Error decoding Grad-CAM: $e');
        }
      }
    }
  }

  void _downloadPdf() async {
    setState(() => _isDownloadingPdf = true);

    try {
      final user = DummyDataService.defaultUser;
      final pdfBytes = await AIService.downloadPdfReport(
        scanResult: widget.scanResult,
        patientName: user.name,
      );

      if (!mounted) return;

      setState(() => _isDownloadingPdf = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.check_circle_rounded, color: Colors.white),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'EyeGuard PDF Report generated (${(pdfBytes.length / 1024).toStringAsFixed(1)} KB)',
                ),
              ),
            ],
          ),
          backgroundColor: AppConstants.primaryColor,
          duration: const Duration(seconds: 4),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isDownloadingPdf = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to generate PDF report: $e'),
          backgroundColor: AppConstants.errorColor,
        ),
      );
    }
  }

  void _copySummaryToClipboard() {
    final scan = widget.scanResult;
    final summary = '''EyeGuard AI Medical Screening Report
ID: #${scan.id}
Condition: ${scan.diseaseName}
Confidence: ${scan.confidencePercentage.toStringAsFixed(1)}%
Severity: ${scan.severityLabel}
Summary: ${scan.summary}
Recommendations: ${scan.recommendations.join(', ')}''';

    Clipboard.setData(ClipboardData(text: summary));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Report summary copied to clipboard'),
        behavior: SnackBarBehavior.floating,
      ),
    );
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
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    }

    final imageUrl = widget.scanResult.imageUrl;
    final isNetwork = imageUrl.startsWith('http://') || imageUrl.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        imageUrl,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    if (imageUrl.isNotEmpty && !kIsWeb && File(imageUrl).existsSync()) {
      return Image.file(
        File(imageUrl),
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      height: 200,
      color: AppConstants.primaryLight,
      child: const Center(
        child: Icon(
          Icons.remove_red_eye_rounded,
          size: 56,
          color: AppConstants.primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scanResult = widget.scanResult;
    final user = DummyDataService.defaultUser;
    final formattedDate = DateFormat('MMMM dd, yyyy • hh:mm a').format(scanResult.scanDate);
    final severityColor = _getSeverityColor(scanResult.severity);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Medical Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            tooltip: 'Copy report summary',
            onPressed: _copySummaryToClipboard,
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf_outlined),
            tooltip: 'Download PDF',
            onPressed: _isDownloadingPdf ? null : _downloadPdf,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Report Header Card
            CustomCard(
              color: AppConstants.primaryLight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.verified_rounded, color: AppConstants.primaryColor, size: 16),
                          SizedBox(width: 6),
                          Text(
                            'EYEGUARD AI CLINICAL REPORT',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.primaryColor,
                              letterSpacing: 1.1,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'ID: #${scanResult.id}',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          scanResult.diseaseName,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.textDark,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: severityColor.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: severityColor.withValues(alpha: 0.5)),
                        ),
                        child: Text(
                          scanResult.severityLabel,
                          style: TextStyle(
                            color: severityColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Scan Timestamp: $formattedDate',
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 2. Grad-CAM Attention Heatmap & Explanation
            CustomCard(
              padding: EdgeInsets.zero,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
                    child: Stack(
                      children: [
                        _buildRetinaImage(),
                        if (_gradcamBytes != null)
                          Positioned(
                            bottom: 10,
                            right: 10,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.black.withValues(alpha: 0.8),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ChoiceChip(
                                    label: const Text('Original', style: TextStyle(fontSize: 10)),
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
                                    label: const Text('Grad-CAM Heatmap', style: TextStyle(fontSize: 10)),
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
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.remove_red_eye_rounded, color: AppConstants.primaryColor, size: 18),
                            SizedBox(width: 8),
                            Text(
                              'Grad-CAM Neural Attention Analysis',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: AppConstants.textDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          scanResult.gradcamExplanation ??
                              'Grad-CAM visualizes the specific morphological regions and lesions that the deep convolutional neural network weighted most strongly during disease classification.',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade700,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 3. Patient & Examination Details
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Patient & Examination Details',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(height: 20),
                  _buildInfoRow('Patient Name', user.name),
                  _buildInfoRow('Contact Phone', user.phone),
                  _buildInfoRow('AI Model Confidence', '${scanResult.confidencePercentage.toStringAsFixed(1)}%'),
                  _buildInfoRow('Assessed Severity', scanResult.severityLabel),
                  _buildInfoRow('Imaging Modality', 'Digital Color Fundus Photography'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 4. Condition Information (Overview, Symptoms & Risk Factors)
            if (scanResult.conditionOverview != null || scanResult.symptoms.isNotEmpty) ...[
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.menu_book_rounded, color: Colors.indigo, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'About ${scanResult.diseaseName}',
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (scanResult.conditionOverview != null) ...[
                      const SizedBox(height: 10),
                      Text(
                        scanResult.conditionOverview!,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: Colors.grey.shade800,
                          height: 1.4,
                        ),
                      ),
                    ],
                    if (scanResult.symptoms.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Key Symptoms to Monitor:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.indigo),
                      ),
                      const SizedBox(height: 6),
                      ...scanResult.symptoms.map((s) => _buildBulletItem(s, Colors.indigo)),
                    ],
                    if (scanResult.riskFactors.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const Text(
                        'Associated Risk Factors:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppConstants.warningColor),
                      ),
                      const SizedBox(height: 6),
                      ...scanResult.riskFactors.map((r) => _buildBulletItem(r, AppConstants.warningColor)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 6. Clinical Observations & Findings
            _buildListCard(
              title: 'Detailed Clinical Findings',
              icon: Icons.search_rounded,
              items: scanResult.findings,
              color: Colors.blue.shade700,
            ),
            const SizedBox(height: 16),

            // 7. Recommended Next Steps & Clinical Actions
            _buildListCard(
              title: 'Recommended Clinical Next Steps',
              icon: Icons.assignment_turned_in_outlined,
              items: scanResult.nextSteps.isNotEmpty ? scanResult.nextSteps : scanResult.recommendations,
              color: AppConstants.primaryColor,
              isNumbered: true,
            ),
            const SizedBox(height: 16),

            // 8. Verified Premier Ophthalmology Referral Centers
            if (scanResult.recommendedSpecialists.isNotEmpty) ...[
              CustomCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.local_hospital_rounded, color: AppConstants.primaryColor, size: 20),
                        SizedBox(width: 8),
                        Text(
                          'Verified Ophthalmology Referral Centers',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Premier tertiary eye hospitals and specialized clinics matching this condition:',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 12),
                    ...scanResult.recommendedSpecialists.map((hosp) => _buildHospitalCard(hosp)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],

            // 9. Dietary & Nutritional Guidance
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.restaurant_menu_rounded, color: Colors.orange, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Dietary & Nutritional Guidance',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Recommended Foods (Vision Support):',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  ...scanResult.foodsToEat.map((food) => _buildBulletItem(food, Colors.green)),
                  const SizedBox(height: 12),
                  const Text(
                    'Foods to Limit / Avoid:',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  ...scanResult.foodsToAvoid.map((food) => _buildBulletItem(food, Colors.red)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // 10. Lifestyle Tips
            _buildListCard(
              title: 'Lifestyle & Preventive Guidelines',
              icon: Icons.nature_people_outlined,
              items: scanResult.lifestyleTips,
              color: Colors.teal,
            ),
            const SizedBox(height: 20),

            // 11. Download PDF Report Button
            CustomButton(
              text: _isDownloadingPdf ? 'Generating PDF Report...' : 'Download Official PDF Report',
              icon: _isDownloadingPdf ? null : Icons.picture_as_pdf_rounded,
              isLoading: _isDownloadingPdf,
              onPressed: _isDownloadingPdf ? null : _downloadPdf,
            ),
            const SizedBox(height: 16),

            // 12. Medical Disclaimer
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.grey.shade300),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.info_outline_rounded, size: 16, color: Colors.grey.shade700),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'LEGAL & CLINICAL DISCLAIMER: This screening report is generated by EyeGuard AI decision support system. It is designed for preliminary risk assessment and triage only and does not constitute a definitive medical diagnosis. Comprehensive clinical evaluation by a licensed ophthalmologist is required.',
                      style: TextStyle(
                        fontSize: 10.5,
                        color: Colors.grey.shade700,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12.5)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12.5)),
        ],
      ),
    );
  }

  Widget _buildListCard({
    required String title,
    required IconData icon,
    required List<String> items,
    required Color color,
    bool isNumbered = false,
  }) {
    return CustomCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 8),
              Text(
                title,
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.asMap().entries.map((entry) {
            final idx = entry.key;
            final text = entry.value;
            if (isNumbered) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8.0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          '${idx + 1}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: TextStyle(fontSize: 12.5, color: Colors.grey.shade800, height: 1.35),
                      ),
                    ),
                  ],
                ),
              );
            }
            return _buildBulletItem(text, color);
          }),
        ],
      ),
    );
  }

  Widget _buildBulletItem(String text, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 6, right: 8),
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          Expanded(
            child: Text(
              text,
              style: TextStyle(fontSize: 12.5, color: Colors.grey.shade800, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHospitalCard(HospitalSpecialist hospital) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppConstants.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppConstants.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.business_rounded,
                  color: AppConstants.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hospital.name,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.textDark,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      hospital.department,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hospital.description,
            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade700, height: 1.3),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                hospital.city,
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Colors.grey.shade700),
              ),
              const Spacer(),
              Icon(Icons.phone_outlined, size: 13, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                hospital.helpline.split('/')[0].trim(),
                style: TextStyle(fontSize: 11, color: Colors.grey.shade800),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
