import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/scan_result.dart';
import '../utils/constants.dart';
import 'custom_card.dart';

/// Card for displaying prediction result item in history or home summary
class PredictionCard extends StatelessWidget {
  final ScanResult scan;
  final VoidCallback onViewReport;

  const PredictionCard({
    super.key,
    required this.scan,
    required this.onViewReport,
  });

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

  Widget _buildThumbnail() {
    final isNetwork = scan.imageUrl.startsWith('http://') ||
        scan.imageUrl.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        scan.imageUrl,
        width: 72,
        height: 72,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    return Image.file(
      File(scan.imageUrl),
      width: 72,
      height: 72,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      width: 72,
      height: 72,
      color: AppConstants.primaryLight,
      child: const Center(
        child: Icon(
          Icons.remove_red_eye_rounded,
          color: AppConstants.primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final severityColor = _getSeverityColor(scan.severity);
    final formattedDate = DateFormat('MMM dd, yyyy • hh:mm a').format(scan.scanDate);

    return CustomCard(
      margin: const EdgeInsets.only(bottom: 12),
      onTap: onViewReport,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Retina Image Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: _buildThumbnail(),
          ),
          const SizedBox(width: 14),
          // Details
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        scan.diseaseName,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: severityColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        scan.severityLabel,
                        style: TextStyle(
                          color: severityColor,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Confidence: ${scan.confidencePercentage.toStringAsFixed(1)}%',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      formattedDate,
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade500,
                      ),
                    ),
                    const Row(
                      children: [
                        Text(
                          'Report',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppConstants.primaryColor,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right_rounded,
                          size: 16,
                          color: AppConstants.primaryColor,
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
