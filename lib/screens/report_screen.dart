import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/scan_result.dart';
import '../services/ai_service.dart';
import '../services/dummy_data.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';

/// 7. AI Medical Report Screen with Real PDF Generation
class ReportScreen extends StatefulWidget {
  final ScanResult scanResult;

  const ReportScreen({super.key, required this.scanResult});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  bool _isDownloadingPdf = false;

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
                  'EyeGuard PDF Report generated successfully (${(pdfBytes.length / 1024).toStringAsFixed(1)} KB)',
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

  @override
  Widget build(BuildContext context) {
    final scanResult = widget.scanResult;
    final user = DummyDataService.defaultUser;
    final formattedDate = DateFormat('MMMM dd, yyyy • hh:mm a').format(scanResult.scanDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Medical Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Report summary copied to clipboard.')),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Report Header Card
            CustomCard(
              color: AppConstants.primaryLight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'EYEGUARD AI CLINICAL REPORT',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Text(
                        'ID: #${scanResult.id}',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    scanResult.diseaseName,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppConstants.textDark,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Scan Date: $formattedDate',
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Patient Info Section
            CustomCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Patient & Examination Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Divider(height: 20),
                  _buildInfoRow('Patient Name', user.name),
                  _buildInfoRow('Email', user.email),
                  _buildInfoRow('Contact Phone', user.phone),
                  _buildInfoRow('AI Confidence Score', '${scanResult.confidencePercentage.toStringAsFixed(1)}%'),
                  _buildInfoRow('Assessed Severity', scanResult.severityLabel),
                  _buildInfoRow('Examination Mode', 'Digital Color Fundus Photography'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Findings Section
            _buildListCard(
              title: 'Detailed Clinical Findings',
              icon: Icons.search_rounded,
              items: scanResult.findings,
              color: Colors.blue,
            ),
            const SizedBox(height: 16),

            // Recommendations
            _buildListCard(
              title: 'Clinical Recommendations & Actions',
              icon: Icons.medical_services_outlined,
              items: scanResult.recommendations,
              color: AppConstants.primaryColor,
            ),
            const SizedBox(height: 16),

            // Dietary Guidance (Foods to Eat & Avoid)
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
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Recommended Foods to Eat (Vision Support):',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  ...scanResult.foodsToEat.map((food) => _buildBulletItem(food, Colors.green)),
                  const SizedBox(height: 12),
                  const Text(
                    'Foods to Limit / Avoid (Vascular Protection):',
                    style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red, fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  ...scanResult.foodsToAvoid.map((food) => _buildBulletItem(food, Colors.red)),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Lifestyle Tips
            _buildListCard(
              title: 'Lifestyle & Preventive Guidelines',
              icon: Icons.nature_people_outlined,
              items: scanResult.lifestyleTips,
              color: Colors.teal,
            ),
            const SizedBox(height: 24),

            // Download PDF Button
            CustomButton(
              text: _isDownloadingPdf ? 'Generating PDF Report...' : 'Download Official PDF Report',
              icon: _isDownloadingPdf ? null : Icons.picture_as_pdf_rounded,
              isLoading: _isDownloadingPdf,
              onPressed: _isDownloadingPdf ? null : _downloadPdf,
            ),
            const SizedBox(height: 16),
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
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildListCard({
    required String title,
    required IconData icon,
    required List<String> items,
    required Color color,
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
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...items.map((item) => _buildBulletItem(item, color)),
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
              style: TextStyle(fontSize: 13, color: Colors.grey.shade800, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }
}
