import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../services/ai_service.dart';
import '../utils/constants.dart';
import 'prediction_screen.dart';

/// 5. AI Analysis Screen (Animated Scanning Workflow)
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

class _AnalysisScreenState extends State<AnalysisScreen> with SingleTickerProviderStateMixin {
  late AnimationController _scanController;
  double _progress = 0.0;
  String _currentStepText = 'Initializing AI Model...';
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _scanController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);

    _startAnalysisProcess();
  }

  void _startAnalysisProcess() async {
    setState(() {
      _hasError = false;
      _errorMessage = '';
      _progress = 0.05;
      _currentStepText = 'Initializing EyeGuard Neural Network...';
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
            });
          }
        },
      );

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
      appBar: AppBar(
        title: const Text('AI Screening Analysis'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),
              // Animated Scanner Frame
              AnimatedBuilder(
                animation: _scanController,
                builder: (context, child) {
                  return Stack(
                    alignment: Alignment.center,
                    children: [
                      // Retina Image Container
                      Container(
                        width: 220,
                        height: 220,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: _hasError ? AppConstants.errorColor : AppConstants.primaryColor,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (_hasError ? AppConstants.errorColor : AppConstants.primaryColor)
                                  .withValues(alpha: 0.3),
                              blurRadius: 20,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: _buildRetinaImage(),
                        ),
                      ),
                      // Scanning Line Effect
                      if (!_hasError)
                        Positioned(
                          top: 20 + (_scanController.value * 180),
                          child: Container(
                            width: 200,
                            height: 3,
                            decoration: BoxDecoration(
                              color: Colors.cyanAccent,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.cyanAccent.withValues(alpha: 0.8),
                                  blurRadius: 10,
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
              const SizedBox(height: 40),
              Text(
                _hasError ? 'Analysis Failed' : 'AI Analysis in Progress',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: _hasError ? AppConstants.errorColor : AppConstants.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _hasError
                    ? _errorMessage
                    : 'Detecting microaneurysms, hemorrhages, exudates, and disc changes',
                style: TextStyle(
                  fontSize: 13,
                  color: _hasError ? AppConstants.errorColor : Colors.grey.shade600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),

              if (!_hasError) ...[
                // Progress Bar
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: LinearProgressIndicator(
                    value: _progress,
                    minHeight: 10,
                    backgroundColor: Colors.grey.shade200,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppConstants.primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Current Processing Step
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        _currentStepText,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppConstants.primaryColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ] else ...[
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
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Go Back'),
                    ),
                  ],
                ),
              ],
              const Spacer(),
            ],
          ),
        ),
      ),
    );
  }
}
