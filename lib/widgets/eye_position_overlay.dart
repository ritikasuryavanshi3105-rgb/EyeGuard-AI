import 'dart:math';
import 'package:flutter/material.dart';
import '../services/image_quality_service.dart';
import '../utils/constants.dart';

/// Interactive eye positioning guide overlay for the camera preview
class EyePositionOverlay extends StatefulWidget {
  final QualityAssessment quality;
  final int? countdownSeconds; // 3, 2, 1 or null
  final bool isScanning;

  const EyePositionOverlay({
    super.key,
    required this.quality,
    this.countdownSeconds,
    this.isScanning = false,
  });

  @override
  State<EyePositionOverlay> createState() => _EyePositionOverlayState();
}

class _EyePositionOverlayState extends State<EyePositionOverlay> with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Color _getGuideColor() {
    if (widget.countdownSeconds != null) {
      return Colors.cyanAccent;
    }
    if (widget.quality.isAcceptable) {
      return AppConstants.primaryColor;
    }
    if (widget.quality.lighting.level == MetricLevel.poor ||
        widget.quality.focus.level == MetricLevel.poor) {
      return AppConstants.errorColor;
    }
    return Colors.amber.shade600;
  }

  @override
  Widget build(BuildContext context) {
    final guideColor = _getGuideColor();

    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Stack(
          fit: StackFit.expand,
          children: [
            // 1. Dark Vignette Mask & Oval Guide
            CustomPaint(
              painter: _EyeGuidePainter(
                guideColor: guideColor,
                pulseValue: _pulseAnimation.value,
                isAcceptable: widget.quality.isAcceptable,
                hasCountdown: widget.countdownSeconds != null,
              ),
            ),

            // 2. Center Countdown Display (Auto-Capture 3..2..1)
            if (widget.countdownSeconds != null)
              Center(
                child: Container(
                  width: 100,
                  height: 100,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.65),
                    border: Border.all(
                      color: Colors.cyanAccent,
                      width: 3,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.cyanAccent.withValues(alpha: 0.5),
                        blurRadius: 20,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      '${widget.countdownSeconds}',
                      style: const TextStyle(
                        color: Colors.cyanAccent,
                        fontSize: 48,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1,
                      ),
                    ),
                  ),
                ),
              ),

            // 3. Scanning Animation (When capture is processing)
            if (widget.isScanning)
              Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black.withValues(alpha: 0.7),
                  ),
                  child: const CircularProgressIndicator(
                    strokeWidth: 3,
                    color: AppConstants.primaryColor,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _EyeGuidePainter extends CustomPainter {
  final Color guideColor;
  final double pulseValue;
  final bool isAcceptable;
  final bool hasCountdown;

  _EyeGuidePainter({
    required this.guideColor,
    required this.pulseValue,
    required this.isAcceptable,
    required this.hasCountdown,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double centerX = size.width / 2.0;
    final double centerY = size.height * 0.44; // Slightly above vertical center for natural eye framing

    // Oval Guide Dimensions (Proportional to screen)
    final double ovalWidth = min(size.width * 0.78, 310.0);
    final double ovalHeight = ovalWidth * 0.62; // Eye aspect ratio ~ 1.6 : 1

    final Rect ovalRect = Rect.fromCenter(
      center: Offset(centerX, centerY),
      width: ovalWidth,
      height: ovalHeight,
    );

    // 1. Dark Vignette Background with transparent cutout for the eye
    final Path backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));

    final Path cutoutPath = Path()..addOval(ovalRect);
    final Path maskPath = Path.combine(PathOperation.difference, backgroundPath, cutoutPath);

    final Paint maskPaint = Paint()
      ..color = Colors.black.withValues(alpha: 0.58)
      ..style = PaintingStyle.fill;
    canvas.drawPath(maskPath, maskPaint);

    // 2. Glowing Outer Halo
    final double glowSpread = (hasCountdown ? 14.0 : (isAcceptable ? 10.0 : 5.0)) + (pulseValue * 6.0);
    final Paint glowPaint = Paint()
      ..color = guideColor.withValues(alpha: 0.35 + (pulseValue * 0.25))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0 + (pulseValue * 2.0)
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, glowSpread);
    canvas.drawOval(ovalRect, glowPaint);

    // 3. Main Oval Border
    final Paint borderPaint = Paint()
      ..color = guideColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.8;
    canvas.drawOval(ovalRect, borderPaint);

    // 4. Subtle Dashed Crosshair / Pupil Center Reticle
    final Paint crosshairPaint = Paint()
      ..color = guideColor.withValues(alpha: 0.45)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    const double crosshairLen = 14.0;
    // Horizontal center ticks
    canvas.drawLine(Offset(centerX - crosshairLen, centerY), Offset(centerX - 4, centerY), crosshairPaint);
    canvas.drawLine(Offset(centerX + 4, centerY), Offset(centerX + crosshairLen, centerY), crosshairPaint);
    // Vertical center ticks
    canvas.drawLine(Offset(centerX, centerY - crosshairLen), Offset(centerX, centerY - 4), crosshairPaint);
    canvas.drawLine(Offset(centerX, centerY + 4), Offset(centerX, centerY + crosshairLen), crosshairPaint);

    // Center pupil ring
    final Paint pupilRingPaint = Paint()
      ..color = guideColor.withValues(alpha: isAcceptable ? 0.65 : 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(Offset(centerX, centerY), 16.0, pupilRingPaint);

    // 5. Corner Framing Brackets
    final Paint cornerPaint = Paint()
      ..color = guideColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round;

    final double bracketW = ovalWidth * 0.55;
    final double bracketH = ovalHeight * 0.58;
    const double bLen = 16.0;

    final double left = centerX - bracketW;
    final double right = centerX + bracketW;
    final double top = centerY - bracketH;
    final double bottom = centerY + bracketH;

    // Top-Left
    canvas.drawLine(Offset(left, top + bLen), Offset(left, top), cornerPaint);
    canvas.drawLine(Offset(left, top), Offset(left + bLen, top), cornerPaint);

    // Top-Right
    canvas.drawLine(Offset(right - bLen, top), Offset(right, top), cornerPaint);
    canvas.drawLine(Offset(right, top), Offset(right, top + bLen), cornerPaint);

    // Bottom-Left
    canvas.drawLine(Offset(left, bottom - bLen), Offset(left, bottom), cornerPaint);
    canvas.drawLine(Offset(left, bottom), Offset(left + bLen, bottom), cornerPaint);

    // Bottom-Right
    canvas.drawLine(Offset(right - bLen, bottom), Offset(right, bottom), cornerPaint);
    canvas.drawLine(Offset(right, bottom), Offset(right, bottom - bLen), cornerPaint);
  }

  @override
  bool shouldRepaint(covariant _EyeGuidePainter oldDelegate) {
    return oldDelegate.guideColor != guideColor ||
        oldDelegate.pulseValue != pulseValue ||
        oldDelegate.isAcceptable != isAcceptable ||
        oldDelegate.hasCountdown != hasCountdown;
  }
}
