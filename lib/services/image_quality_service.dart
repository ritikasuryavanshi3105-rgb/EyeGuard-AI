import 'dart:math';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Status of individual quality dimensions
enum MetricLevel {
  good,
  warning,
  poor,
}

/// Detailed evaluation of lighting condition
class LightingEvaluation {
  final MetricLevel level;
  final String label;
  final double score; // 0.0 - 100.0
  final double averageLuminance; // 0 - 255

  const LightingEvaluation({
    required this.level,
    required this.label,
    required this.score,
    required this.averageLuminance,
  });

  bool get isGood => level == MetricLevel.good;
}

/// Detailed evaluation of focus / sharpness
class FocusEvaluation {
  final MetricLevel level;
  final String label;
  final double score; // 0.0 - 100.0
  final double laplacianVariance;

  const FocusEvaluation({
    required this.level,
    required this.label,
    required this.score,
    required this.laplacianVariance,
  });

  bool get isGood => level == MetricLevel.good;
}

/// Detailed evaluation of eye positioning & centering
class PositionEvaluation {
  final MetricLevel level;
  final String label;
  final double score; // 0.0 - 100.0
  final double centerOffsetX;
  final double centerOffsetY;
  final double coverageRatio;

  const PositionEvaluation({
    required this.level,
    required this.label,
    required this.score,
    required this.centerOffsetX,
    required this.centerOffsetY,
    required this.coverageRatio,
  });

  bool get isGood => level == MetricLevel.good;
}

/// Detailed evaluation of device/motion stability
class StabilityEvaluation {
  final MetricLevel level;
  final String label;
  final double score; // 0.0 - 100.0
  final double motionDelta;

  const StabilityEvaluation({
    required this.level,
    required this.label,
    required this.score,
    required this.motionDelta,
  });

  bool get isGood => level == MetricLevel.good;
}

/// Complete quality assessment result
class QualityAssessment {
  final double overallScore; // 0.0 - 100.0
  final bool isAcceptable;
  final String primaryGuidance;
  final LightingEvaluation lighting;
  final FocusEvaluation focus;
  final PositionEvaluation position;
  final StabilityEvaluation stability;

  const QualityAssessment({
    required this.overallScore,
    required this.isAcceptable,
    required this.primaryGuidance,
    required this.lighting,
    required this.focus,
    required this.position,
    required this.stability,
  });

  /// Initial placeholder assessment
  factory QualityAssessment.initial() {
    return const QualityAssessment(
      overallScore: 0.0,
      isAcceptable: false,
      primaryGuidance: 'Place your eye inside the guide',
      lighting: LightingEvaluation(
        level: MetricLevel.warning,
        label: 'Checking...',
        score: 50.0,
        averageLuminance: 128.0,
      ),
      focus: FocusEvaluation(
        level: MetricLevel.warning,
        label: 'Checking...',
        score: 50.0,
        laplacianVariance: 0.0,
      ),
      position: PositionEvaluation(
        level: MetricLevel.warning,
        label: 'Align Eye',
        score: 50.0,
        centerOffsetX: 0.0,
        centerOffsetY: 0.0,
        coverageRatio: 0.5,
      ),
      stability: StabilityEvaluation(
        level: MetricLevel.good,
        label: 'Steady',
        score: 100.0,
        motionDelta: 0.0,
      ),
    );
  }
}

/// Service providing real-time and post-capture image quality evaluation
class ImageQualityService {
  // Configurable thresholds
  static const double minAcceptableScore = 70.0;
  static const double optimalMinLuminance = 55.0;
  static const double optimalMaxLuminance = 205.0;
  static const double severeMinLuminance = 35.0;
  static const double severeMaxLuminance = 230.0;
  static const double minFocusVariance = 120.0;
  static const double maxCenterOffset = 0.28;
  static const double minCoverage = 0.25;
  static const double maxCoverage = 0.88;

  // Previous frame luminance cache for motion stability detection
  static Uint8List? _lastSampledLuma;
  static int _lastSampledWidth = 0;
  static int _lastSampledHeight = 0;

  /// Resets temporal state (e.g. when camera restarts or switches)
  static void resetStabilityTracker() {
    _lastSampledLuma = null;
    _lastSampledWidth = 0;
    _lastSampledHeight = 0;
  }

  /// Analyzes a live camera frame (YUV420 on Android, BGRA on iOS/Web)
  static QualityAssessment analyzeCameraImage(CameraImage cameraImage) {
    try {
      final int width = cameraImage.width;
      final int height = cameraImage.height;

      // Extract a downsampled grayscale grid (step sampling for 60fps real-time efficiency)
      final int sampleStep = width > 640 ? 4 : 2;
      final int sampleWidth = width ~/ sampleStep;
      final int sampleHeight = height ~/ sampleStep;
      final Uint8List lumaGrid = Uint8List(sampleWidth * sampleHeight);

      if (cameraImage.format.group == ImageFormatGroup.yuv420) {
        // Plane 0 is the full Y (luminance) plane
        final Plane yPlane = cameraImage.planes[0];
        final Uint8List bytes = yPlane.bytes;
        final int rowStride = yPlane.bytesPerRow;

        for (int sy = 0; sy < sampleHeight; sy++) {
          final int srcY = sy * sampleStep;
          final int rowOffset = srcY * rowStride;
          for (int sx = 0; sx < sampleWidth; sx++) {
            final int srcX = sx * sampleStep;
            lumaGrid[sy * sampleWidth + sx] = bytes[rowOffset + srcX];
          }
        }
      } else if (cameraImage.format.group == ImageFormatGroup.bgra8888) {
        // Plane 0 contains BGRA interleaved
        final Plane plane = cameraImage.planes[0];
        final Uint8List bytes = plane.bytes;
        final int rowStride = plane.bytesPerRow;

        for (int sy = 0; sy < sampleHeight; sy++) {
          final int srcY = sy * sampleStep;
          final int rowOffset = srcY * rowStride;
          for (int sx = 0; sx < sampleWidth; sx++) {
            final int pxOffset = rowOffset + (sx * sampleStep * 4);
            if (pxOffset + 2 < bytes.length) {
              final int b = bytes[pxOffset];
              final int g = bytes[pxOffset + 1];
              final int r = bytes[pxOffset + 2];
              // Standard luminance formula
              final int yVal = (0.299 * r + 0.587 * g + 0.114 * b).round().clamp(0, 255);
              lumaGrid[sy * sampleWidth + sx] = yVal;
            }
          }
        }
      } else {
        // Fallback generic single plane extraction
        final Uint8List bytes = cameraImage.planes[0].bytes;
        final int totalAvailable = bytes.length;
        for (int i = 0; i < lumaGrid.length; i++) {
          final int srcIdx = (i * sampleStep) % totalAvailable;
          lumaGrid[i] = bytes[srcIdx];
        }
      }

      return _evaluateGrayscaleGrid(lumaGrid, sampleWidth, sampleHeight);
    } catch (e) {
      if (kDebugMode) {
        print('ImageQualityService.analyzeCameraImage error: $e');
      }
      return QualityAssessment.initial();
    }
  }

  /// Analyzes a captured image file / bytes buffer (JPEG, PNG, etc.)
  static QualityAssessment analyzeImageBytes(Uint8List bytes) {
    try {
      final img.Image? decoded = img.decodeImage(bytes);
      if (decoded == null) {
        return QualityAssessment.initial();
      }

      // Downscale to ~320px width for fast inspection
      const int targetWidth = 320;
      final int targetHeight = (decoded.height * targetWidth / decoded.width).round();
      final img.Image resized = img.copyResize(decoded, width: targetWidth, height: targetHeight);

      final Uint8List lumaGrid = Uint8List(targetWidth * targetHeight);
      for (int y = 0; y < targetHeight; y++) {
        for (int x = 0; x < targetWidth; x++) {
          final pixel = resized.getPixel(x, y);
          final num r = pixel.r;
          final num g = pixel.g;
          final num b = pixel.b;
          final int luma = (0.299 * r + 0.587 * g + 0.114 * b).round().clamp(0, 255);
          lumaGrid[y * targetWidth + x] = luma;
        }
      }

      return _evaluateGrayscaleGrid(lumaGrid, targetWidth, targetHeight, isStillImage: true);
    } catch (e) {
      if (kDebugMode) {
        print('ImageQualityService.analyzeImageBytes error: $e');
      }
      return QualityAssessment.initial();
    }
  }

  /// Internal evaluation algorithm applied on a 2D luminance array
  static QualityAssessment _evaluateGrayscaleGrid(
    Uint8List lumaGrid,
    int width,
    int height, {
    bool isStillImage = false,
  }) {
    // 1. Define ROI (Center 60% horizontal, 50% vertical representing the oval guide)
    final int roiX1 = (width * 0.20).round();
    final int roiX2 = (width * 0.80).round();
    final int roiY1 = (height * 0.25).round();
    final int roiY2 = (height * 0.75).round();
    final int roiWidth = roiX2 - roiX1;
    final int roiHeight = roiY2 - roiY1;

    double sumLuma = 0.0;
    int pixelCount = 0;

    // Center of mass / contrast calculation
    double weightedX = 0.0;
    double weightedY = 0.0;
    double totalWeight = 0.0;

    // Dark pixel ratio in ROI (pupil/iris presence)
    int darkPixels = 0;

    for (int y = roiY1; y < roiY2; y++) {
      final int rowOffset = y * width;
      for (int x = roiX1; x < roiX2; x++) {
        final int val = lumaGrid[rowOffset + x];
        sumLuma += val;
        pixelCount++;

        // Contrast weight (distance from medium gray)
        final double weight = (128 - val).abs().toDouble();
        weightedX += x * weight;
        weightedY += y * weight;
        totalWeight += weight;

        if (val < 75) {
          darkPixels++;
        }
      }
    }

    final double avgLuma = pixelCount > 0 ? (sumLuma / pixelCount) : 128.0;

    // 2. Lighting Assessment
    LightingEvaluation lighting;
    if (avgLuma < severeMinLuminance) {
      final double score = (avgLuma / severeMinLuminance * 35.0).clamp(0.0, 35.0);
      lighting = LightingEvaluation(
        level: MetricLevel.poor,
        label: 'Too Dark',
        score: score,
        averageLuminance: avgLuma,
      );
    } else if (avgLuma < optimalMinLuminance) {
      final double score = 35.0 + ((avgLuma - severeMinLuminance) / (optimalMinLuminance - severeMinLuminance) * 35.0);
      lighting = LightingEvaluation(
        level: MetricLevel.warning,
        label: 'Low Light',
        score: score.clamp(35.0, 70.0),
        averageLuminance: avgLuma,
      );
    } else if (avgLuma > severeMaxLuminance) {
      final double score = max(0.0, 100.0 - (avgLuma - severeMaxLuminance) * 3.0);
      lighting = LightingEvaluation(
        level: MetricLevel.poor,
        label: 'Overexposed',
        score: score.clamp(0.0, 40.0),
        averageLuminance: avgLuma,
      );
    } else if (avgLuma > optimalMaxLuminance) {
      final double score = 70.0 + (1.0 - (avgLuma - optimalMaxLuminance) / (severeMaxLuminance - optimalMaxLuminance)) * 25.0;
      lighting = LightingEvaluation(
        level: MetricLevel.warning,
        label: 'Glare Risk',
        score: score.clamp(60.0, 85.0),
        averageLuminance: avgLuma,
      );
    } else {
      // Optimal range
      final double distFromCenter = (avgLuma - 130.0).abs();
      final double score = 100.0 - (distFromCenter / 75.0 * 15.0);
      lighting = LightingEvaluation(
        level: MetricLevel.good,
        label: 'Good ✓',
        score: score.clamp(85.0, 100.0),
        averageLuminance: avgLuma,
      );
    }

    // 3. Focus / Sharpness Assessment via Laplacian Variance
    // Kernel:
    //  0  1  0
    //  1 -4  1
    //  0  1  0
    double laplacianSum = 0.0;
    double laplacianSqSum = 0.0;
    int laplacianCount = 0;

    for (int y = roiY1 + 1; y < roiY2 - 1; y += 2) {
      final int rowOffset = y * width;
      for (int x = roiX1 + 1; x < roiX2 - 1; x += 2) {
        final int center = lumaGrid[rowOffset + x];
        final int top = lumaGrid[(y - 1) * width + x];
        final int bottom = lumaGrid[(y + 1) * width + x];
        final int left = lumaGrid[rowOffset + (x - 1)];
        final int right = lumaGrid[rowOffset + (x + 1)];

        final int lap = (top + bottom + left + right) - (4 * center);
        laplacianSum += lap;
        laplacianSqSum += (lap * lap);
        laplacianCount++;
      }
    }

    double variance = 0.0;
    if (laplacianCount > 0) {
      final double mean = laplacianSum / laplacianCount;
      variance = (laplacianSqSum / laplacianCount) - (mean * mean);
    }

    FocusEvaluation focus;
    if (variance < 40.0) {
      final double score = (variance / 40.0 * 40.0).clamp(0.0, 40.0);
      focus = FocusEvaluation(
        level: MetricLevel.poor,
        label: 'Blurry',
        score: score,
        laplacianVariance: variance,
      );
    } else if (variance < minFocusVariance) {
      final double score = 40.0 + ((variance - 40.0) / (minFocusVariance - 40.0) * 35.0);
      focus = FocusEvaluation(
        level: MetricLevel.warning,
        label: 'Soft Focus',
        score: score.clamp(40.0, 75.0),
        laplacianVariance: variance,
      );
    } else {
      final double score = (75.0 + (min(variance, 600.0) - minFocusVariance) / (600.0 - minFocusVariance) * 25.0).clamp(75.0, 100.0);
      focus = FocusEvaluation(
        level: MetricLevel.good,
        label: 'Sharp ✓',
        score: score,
        laplacianVariance: variance,
      );
    }

    // 4. Centering & Eye Positioning Assessment
    final double centerX = width / 2.0;
    final double centerY = height / 2.0;
    double measuredCenterX = centerX;
    double measuredCenterY = centerY;

    if (totalWeight > 0.0) {
      measuredCenterX = weightedX / totalWeight;
      measuredCenterY = weightedY / totalWeight;
    }

    final double offsetX = (measuredCenterX - centerX) / (roiWidth / 2.0);
    final double offsetY = (measuredCenterY - centerY) / (roiHeight / 2.0);
    final double offsetDist = sqrt(offsetX * offsetX + offsetY * offsetY);

    final double darkRatio = pixelCount > 0 ? (darkPixels / pixelCount) : 0.0;
    final double coverageRatio = darkRatio * 3.5; // Approximate eye coverage indicator

    PositionEvaluation position;
    if (coverageRatio < minCoverage && darkRatio < 0.04) {
      // Too far or nothing in view
      final double score = max(20.0, 60.0 * (coverageRatio / minCoverage));
      position = PositionEvaluation(
        level: MetricLevel.warning,
        label: 'Move Closer',
        score: score,
        centerOffsetX: offsetX,
        centerOffsetY: offsetY,
        coverageRatio: coverageRatio,
      );
    } else if (coverageRatio > maxCoverage && darkRatio > 0.50) {
      // Too close / obstructing view
      position = PositionEvaluation(
        level: MetricLevel.warning,
        label: 'Move Back',
        score: 55.0,
        centerOffsetX: offsetX,
        centerOffsetY: offsetY,
        coverageRatio: coverageRatio,
      );
    } else if (offsetDist > maxCenterOffset) {
      // Not centered
      final double score = max(30.0, 80.0 - (offsetDist * 50.0));
      position = PositionEvaluation(
        level: MetricLevel.warning,
        label: 'Center Eye',
        score: score.clamp(30.0, 70.0),
        centerOffsetX: offsetX,
        centerOffsetY: offsetY,
        coverageRatio: coverageRatio,
      );
    } else {
      // Well centered & good distance
      final double score = 100.0 - (offsetDist * 30.0);
      position = PositionEvaluation(
        level: MetricLevel.good,
        label: 'Centered ✓',
        score: score.clamp(80.0, 100.0),
        centerOffsetX: offsetX,
        centerOffsetY: offsetY,
        coverageRatio: coverageRatio,
      );
    }

    // 5. Motion Stability Assessment
    StabilityEvaluation stability;
    if (isStillImage || _lastSampledLuma == null || _lastSampledWidth != width || _lastSampledHeight != height) {
      stability = const StabilityEvaluation(
        level: MetricLevel.good,
        label: 'Steady ✓',
        score: 95.0,
        motionDelta: 0.0,
      );
    } else {
      double totalDiff = 0.0;
      int diffCount = 0;
      final Uint8List prev = _lastSampledLuma!;

      for (int i = 0; i < lumaGrid.length; i += 4) {
        totalDiff += (lumaGrid[i] - prev[i]).abs();
        diffCount++;
      }

      final double avgDiff = diffCount > 0 ? (totalDiff / diffCount) : 0.0;

      if (avgDiff > 28.0) {
        stability = StabilityEvaluation(
          level: MetricLevel.poor,
          label: 'Moving Fast',
          score: max(20.0, 60.0 - avgDiff),
          motionDelta: avgDiff,
        );
      } else if (avgDiff > 12.0) {
        stability = StabilityEvaluation(
          level: MetricLevel.warning,
          label: 'Hold Steady',
          score: (80.0 - (avgDiff - 12.0) * 2.5).clamp(40.0, 75.0),
          motionDelta: avgDiff,
        );
      } else {
        stability = StabilityEvaluation(
          level: MetricLevel.good,
          label: 'Steady ✓',
          score: (90.0 + (12.0 - avgDiff)).clamp(85.0, 100.0),
          motionDelta: avgDiff,
        );
      }
    }

    // Update last frame cache
    if (!isStillImage) {
      _lastSampledLuma = Uint8List.fromList(lumaGrid);
      _lastSampledWidth = width;
      _lastSampledHeight = height;
    }

    // 6. Overall Composite Score (0–100)
    final double overallScore = (
      lighting.score * 0.30 +
      focus.score * 0.30 +
      position.score * 0.25 +
      stability.score * 0.15
    ).clamp(0.0, 100.0);

    // Determine primary actionable guidance message
    String guidance;
    if (lighting.level == MetricLevel.poor || lighting.score < 50.0) {
      guidance = avgLuma < 50.0 ? 'Improve lighting (Too dark)' : 'Reduce glare & reflections';
    } else if (focus.level == MetricLevel.poor || focus.score < 55.0) {
      guidance = 'Hold the phone steady (Adjust focus)';
    } else if (position.label == 'Move Closer') {
      guidance = 'Move closer to the eye';
    } else if (position.label == 'Move Back') {
      guidance = 'Move back slightly';
    } else if (position.label == 'Center Eye') {
      guidance = 'Center your eye inside the guide';
    } else if (stability.level != MetricLevel.good) {
      guidance = 'Hold steady...';
    } else if (overallScore >= minAcceptableScore &&
               lighting.level == MetricLevel.good &&
               focus.level == MetricLevel.good) {
      guidance = '✓ Image quality good — Ready to scan';
    } else {
      guidance = 'Keep your eye open and steady';
    }

    final bool isAcceptable = overallScore >= minAcceptableScore &&
        lighting.level != MetricLevel.poor &&
        focus.level != MetricLevel.poor &&
        position.level != MetricLevel.poor;

    return QualityAssessment(
      overallScore: double.parse(overallScore.toStringAsFixed(1)),
      isAcceptable: isAcceptable,
      primaryGuidance: guidance,
      lighting: lighting,
      focus: focus,
      position: position,
      stability: stability,
    );
  }
}
