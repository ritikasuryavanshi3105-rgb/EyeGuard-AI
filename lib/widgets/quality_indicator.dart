import 'package:flutter/material.dart';
import '../services/image_quality_service.dart';
import '../utils/constants.dart';

/// Real-time HUD quality indicator and guidance banner widget
class QualityIndicator extends StatelessWidget {
  final QualityAssessment quality;
  final bool showDisclaimer;
  final bool compact;

  const QualityIndicator({
    super.key,
    required this.quality,
    this.showDisclaimer = true,
    this.compact = false,
  });

  Color _getScoreColor(double score) {
    if (score >= ImageQualityService.minAcceptableScore) {
      return AppConstants.primaryColor;
    }
    if (score >= 45.0) {
      return Colors.amber.shade700;
    }
    return AppConstants.errorColor;
  }

  @override
  Widget build(BuildContext context) {
    final scoreColor = _getScoreColor(quality.overallScore);
    final bool isReady = quality.isAcceptable;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 12 : 16,
        vertical: compact ? 10 : 14,
      ),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isReady
              ? AppConstants.primaryColor.withValues(alpha: 0.6)
              : Colors.white.withValues(alpha: 0.15),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: (isReady ? AppConstants.primaryColor : Colors.black).withValues(alpha: 0.25),
            blurRadius: 16,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Dynamic Guidance Message Banner
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: isReady
                      ? AppConstants.primaryColor.withValues(alpha: 0.25)
                      : Colors.white.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isReady ? Icons.check_circle_rounded : Icons.info_outline_rounded,
                  color: isReady ? AppConstants.primaryColor : Colors.amber.shade400,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  quality.primaryGuidance,
                  style: TextStyle(
                    color: isReady ? Colors.white : Colors.amber.shade100,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
              // Quality Score Pill
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: scoreColor.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: scoreColor, width: 1.2),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Score: ',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                        fontSize: 11,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    Text(
                      '${quality.overallScore.toInt()}%',
                      style: TextStyle(
                        color: scoreColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          // 2. Score Linear Meter
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: (quality.overallScore / 100.0).clamp(0.0, 1.0),
              minHeight: 5,
              backgroundColor: Colors.white.withValues(alpha: 0.12),
              valueColor: AlwaysStoppedAnimation<Color>(scoreColor),
            ),
          ),

          const SizedBox(height: 12),

          // 3. Status Dimension Chips (Lighting, Focus, Position, Stability)
          Row(
            children: [
              Expanded(
                child: _buildMetricChip(
                  icon: Icons.wb_sunny_rounded,
                  name: 'Lighting',
                  label: quality.lighting.label,
                  level: quality.lighting.level,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricChip(
                  icon: Icons.center_focus_strong_rounded,
                  name: 'Focus',
                  label: quality.focus.label,
                  level: quality.focus.level,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricChip(
                  icon: Icons.remove_red_eye_rounded,
                  name: 'Position',
                  label: quality.position.label,
                  level: quality.position.level,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: _buildMetricChip(
                  icon: Icons.screen_lock_rotation_rounded,
                  name: 'Steady',
                  label: quality.stability.label,
                  level: quality.stability.level,
                ),
              ),
            ],
          ),

          // 4. Medical Guidance Limitation Notice
          if (showDisclaimer && !compact) ...[
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.medical_services_outlined,
                  size: 11,
                  color: Colors.white.withValues(alpha: 0.45),
                ),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    'AI Eye Screening Demo • External Camera Imaging Guide',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.45),
                      fontSize: 10,
                      fontWeight: FontWeight.w400,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String name,
    required String label,
    required MetricLevel level,
  }) {
    Color chipColor;
    switch (level) {
      case MetricLevel.good:
        chipColor = AppConstants.primaryColor;
        break;
      case MetricLevel.warning:
        chipColor = Colors.amber.shade600;
        break;
      case MetricLevel.poor:
        chipColor = AppConstants.errorColor;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: chipColor.withValues(alpha: 0.4),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 14, color: chipColor),
          const SizedBox(height: 2),
          Text(
            name,
            style: TextStyle(
              fontSize: 9,
              color: Colors.white.withValues(alpha: 0.6),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 1),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: chipColor,
            ),
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ],
      ),
    );
  }
}
