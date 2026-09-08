import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../utils/constants.dart';
import 'prediction_screen.dart';

/// 5. AI Analysis Screen (Multi-Stage Animated Scanning Workflow)
class AnalysisScreen extends StatefulWidget {
  final String imagePath;
  final Uint8List? imageBytes;
  final String? fileName;

  const AnalysisScreen({
    super.key,
    required this.imagePath,
    this.imageBytes,
    this.fileName,
  });

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> with TickerProviderStateMixin {
  late AnimationController _scanController;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  double _progress = 0.05;
  String _currentStepText = 'Initializing EyeGuard Neural Network...';
  int _activeStageIndex = 0;
  bool _hasError = false;
  String _errorMessage = '';

  final List<String> _stages = [
    'Optical Quality & Resolution Validation',
    'Deep Neural Feature Extraction (EfficientNet-B0)',
    'Grad-CAM Gradient Attention Activation Mapping',
    'Clinical Guidance & Specialist Referral Matching',
  ];

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);

    _pulseAnimation = CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    );

    _startAnalysisProcess();
  }

  void _startAnalysisProcess() async {
    setState(() {
      _hasError = false;
      _errorMessage = '';
      _progress = 0.10;
      _activeStageIndex = 0;
      _currentStepText = 'Validating optical resolution and contrast...';
    });

    try {
      final result = await AIService.analyzeRetinaImage(
        imagePath: widget.imagePath,
        imageBytes: widget.imageBytes,
        fileName: widget.fileName,
        onProgressUpdate: (progress, step) {
          if (mounted) {
            setState(() {
              _progress = progress;
              _currentStepText = step;
              if (progress < 0.30) {
                _activeStageIndex = 0;
              } else if (progress < 0.60) {
                _activeStageIndex = 1;
              } else if (progress < 0.80) {
                _activeStageIndex = 2;
              } else {
                _activeStageIndex = 3;
              }
            });
          }
        },
      );

      await Future.delayed(const Duration(milliseconds: 400));

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => PredictionScreen(scanResult: result),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _hasError = true;
          _errorMessage = e.toString().replaceAll('Exception:', '').trim();
        });
      }
    }
  }

  @override
  void dispose() {
    _scanController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  Widget _buildRetinaImage() {
    if (widget.imageBytes != null) {
      return Image.memory(
        widget.imageBytes!,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    final isNetwork = widget.imagePath.startsWith('http://') ||
        widget.imagePath.startsWith('https://');

    if (isNetwork) {
      return Image.network(
        widget.imagePath,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildPlaceholder(),
      );
    }

    return Image.file(
      File(widget.imagePath),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppConstants.primaryLight,
      child: const Center(
        child: Icon(
          Icons.remove_red_eye_rounded,
          size: 64,
          color: AppConstants.primaryColor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('AI Screening Analysis'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 10),

              // Animated Scanning Frame with Laser Sweep
              AnimatedBuilder(
                animation: Listenable.merge([_scanController, _pulseAnimation]),
                builder: (context, child) {
                  final color = _hasError ? AppConstants.errorColor : AppConstants.primaryColor;

                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Glowing Outer Aura
                      Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: color.withValues(alpha: 0.25 + (_pulseAnimation.value * 0.2)),
                              blurRadius: 28,
                              spreadRadius: 4,
                            ),
                          ],
                        ),
                      ),

                      // Retina Image Circular Viewport
                      Container(
                        width: 190,
                        height: 190,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: color,
                            width: 3.5,
                          ),
                        ),
                        child: ClipOval(
                          child: _buildRetinaImage(),
                        ),
                      ),

                      // Animated Laser Scan Sweep Line
                      if (!_hasError)
                        Positioned(
                          top: 15 + (_scanController.value * 160),
                          child: Container(
                            width: 175,
                            height: 3,
                            decoration: BoxDecoration(
                              color: Colors.cyanAccent,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyanAccent.withValues(alpha: 0.9),
                                  blurRadius: 12,
                                  spreadRadius: 3,
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),

              const SizedBox(height: 28),

              // Title Header
              Text(
                _hasError ? 'Analysis Interrupted' : 'Deep AI Diagnostics Active',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: _hasError ? AppConstants.errorColor : AppConstants.textDark,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _hasError
                    ? _errorMessage
                    : 'Analyzing microvascular arcades, disc excavation & macular architecture',
                style: TextStyle(
                  fontSize: 12,
                  color: _hasError ? AppConstants.errorColor : Colors.grey.shade600,
                  height: 1.35,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 24),

              if (!_hasError) ...[
                // Main Animated Progress Bar
                Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Flexible(
                          child: Text(
                            _currentStepText,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppConstants.primaryColor,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(
                          '${(_progress * 100).toInt()}%',
                          style: const TextStyle(
                            fontSize: 13,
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
                        value: _progress,
                        minHeight: 8,
                        backgroundColor: Colors.grey.shade200,
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppConstants.primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // Multi-Stage Real-Time Pipeline Checklist
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppConstants.surfaceColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.hub_outlined, color: AppConstants.primaryColor, size: 18),
                          SizedBox(width: 8),
                          Text(
                            'Diagnostic Pipeline Execution',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: AppConstants.textDark,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._stages.asMap().entries.map((entry) {
                        final idx = entry.key;
                        final stageName = entry.value;
                        final isCompleted = idx < _activeStageIndex || _progress >= 0.98;
                        final isCurrent = idx == _activeStageIndex && _progress < 0.98;

                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4.5),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isCompleted
                                      ? AppConstants.primaryColor
                                      : (isCurrent
                                          ? AppConstants.primaryLight
                                          : Colors.grey.shade200),
                                  border: Border.all(
                                    color: isCompleted
                                        ? AppConstants.primaryColor
                                        : (isCurrent
                                            ? AppConstants.primaryColor
                                            : Colors.grey.shade400),
                                    width: 1.5,
                                  ),
                                ),
                                child: Center(
                                  child: isCompleted
                                      ? const Icon(Icons.check, size: 12, color: Colors.white)
                                      : (isCurrent
                                          ? const SizedBox(
                                              width: 10,
                                              height: 10,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 1.8,
                                                color: AppConstants.primaryColor,
                                              ),
                                            )
                                          : Text(
                                              '${idx + 1}',
                                              style: TextStyle(
                                                fontSize: 9,
                                                fontWeight: FontWeight.bold,
                                                color: Colors.grey.shade600,
                                              ),
                                            )),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  stageName,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: isCurrent ? FontWeight.bold : (isCompleted ? FontWeight.w500 : FontWeight.normal),
                                    color: isCompleted
                                        ? AppConstants.textDark
                                        : (isCurrent
                                            ? AppConstants.primaryColor
                                            : Colors.grey.shade600),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ] else ...[
                // Error State Actions
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppConstants.errorColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppConstants.errorColor.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    children: [
                      const Icon(Icons.cloud_off_rounded, color: AppConstants.errorColor, size: 36),
                      const SizedBox(height: 10),
                      const Text(
                        'Backend Server Connection Notice',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppConstants.errorColor,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ensure the EyeGuard FastAPI backend is running on ${AppConstants.baseUrl}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade800,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _startAnalysisProcess,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Retry Analysis'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
