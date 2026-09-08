import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/image_quality_service.dart';
import '../utils/constants.dart';
import '../widgets/custom_button.dart';
import '../widgets/custom_card.dart';
import '../widgets/quality_indicator.dart';
import 'analysis_screen.dart';
import 'guided_camera_screen.dart';

/// 4. Scan Eye Screen with Guided Camera Scanner & Post-Capture Quality Verification
class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});

  @override
  State<ScanScreen> createState() => _ScanScreenState();
}

class _ScanScreenState extends State<ScanScreen> {
  final ImagePicker _picker = ImagePicker();

  XFile? _selectedImage;
  Uint8List? _imageBytes;
  ImageSource? _imageSource;
  int? _imageSizeBytes;

  bool _isCheckingQuality = false;
  QualityAssessment? _qualityAssessment;
  bool _isCapturing = false;

  /// Open the Advanced Guided Camera Scanner
  Future<void> _openGuidedCamera() async {
    if (_isCapturing) return;

    setState(() => _isCapturing = true);

    try {
      final result = await Navigator.push<GuidedCaptureResult>(
        context,
        MaterialPageRoute(
          builder: (context) => const GuidedCameraScreen(
            initialAutoCapture: true,
          ),
        ),
      );

      if (result != null) {
        _setSelectedImage(
          result.file,
          result.bytes,
          source: ImageSource.camera,
          precomputedQuality: result.quality,
        );
      }
    } catch (e) {
      _showError('Unable to open guided camera: $e');
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
    }
  }

  /// Select image from device photo gallery
  Future<void> _pickFromGallery() async {
    if (_isCapturing) return;

    setState(() => _isCapturing = true);

    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 98,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();
      _setSelectedImage(image, bytes, source: ImageSource.gallery);
    } catch (e) {
      _showError('Unable to open gallery: $e');
    } finally {
      if (mounted) {
        setState(() => _isCapturing = false);
      }
    }
  }

  /// Store selected/captured image and perform comprehensive quality analysis
  void _setSelectedImage(
    XFile image,
    Uint8List bytes, {
    required ImageSource source,
    QualityAssessment? precomputedQuality,
  }) {
    setState(() {
      _selectedImage = image;
      _imageBytes = bytes;
      _imageSource = source;
      _imageSizeBytes = bytes.lengthInBytes;
      _isCheckingQuality = precomputedQuality == null;
      _qualityAssessment = precomputedQuality;
    });

    if (precomputedQuality == null) {
      // Analyze uploaded gallery image in background
      Future.delayed(const Duration(milliseconds: 300), () {
        if (!mounted) return;
        final quality = ImageQualityService.analyzeImageBytes(bytes);
        setState(() {
          _isCheckingQuality = false;
          _qualityAssessment = quality;
        });
      });
    }
  }

  /// Remove selected image and reset to initial state
  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _imageBytes = null;
      _imageSource = null;
      _imageSizeBytes = null;
      _isCheckingQuality = false;
      _qualityAssessment = null;
    });
  }

  /// Retake action
  void _retakeImage() {
    if (_imageSource == ImageSource.gallery) {
      _pickFromGallery();
    } else {
      _openGuidedCamera();
    }
  }

  /// Format file size for display
  String _formatFileSize(int? bytes) {
    if (bytes == null) return '';
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  /// Start AI analysis pipeline with the existing backend
  void _startAIAnalysis() {
    if (_selectedImage == null) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AnalysisScreen(
          imagePath: _selectedImage!.path,
          imageBytes: _imageBytes,
          fileName: _selectedImage!.name,
        ),
      ),
    );
  }

  /// Open full-screen zoomable preview
  void _showFullscreenPreview() {
    if (_imageBytes == null && _selectedImage == null) return;

    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.9),
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: InteractiveViewer(
                  panEnabled: true,
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: _imageBytes != null
                      ? Image.memory(
                          _imageBytes!,
                          fit: BoxFit.contain,
                        )
                      : (!kIsWeb
                          ? Image.file(
                              File(_selectedImage!.path),
                              fit: BoxFit.contain,
                            )
                          : const SizedBox.shrink()),
                ),
              ),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black54,
                radius: 20,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showError(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppConstants.errorColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool hasImage = _selectedImage != null;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Retina'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!hasImage) ...[
              // Pre-capture: Capture & Upload Options Card
              _buildCaptureOptionsCard(),
              const SizedBox(height: 20),
              // Camera photography clinical guidelines
              _buildGuidelinesCard(),
            ] else ...[
              // Post-capture: Image Preview with Retake & Analyze
              _buildPreviewCard(),
              const SizedBox(height: 16),
              // Quality Check Status Card
              _buildQualityCard(),
              const SizedBox(height: 24),
              // Action Buttons: Retake & Analyze with AI
              _buildActionButtons(),
            ],
          ],
        ),
      ),
    );
  }

  /// Initial state: Guided Camera Capture and Gallery Upload options
  Widget _buildCaptureOptionsCard() {
    return CustomCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppConstants.primaryLight,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppConstants.primaryColor.withValues(alpha: 0.15),
                  blurRadius: 16,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: const Icon(
              Icons.center_focus_strong_rounded,
              size: 44,
              color: AppConstants.primaryColor,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Guided Eye Camera Scanner',
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: AppConstants.textDark,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            'Align your eye inside the real-time optical guide. The scanner performs live quality checks and captures when optimal.',
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),

          // Primary: Launch Guided Camera Scanner Button
          CustomButton(
            text: 'Launch Guided Scanner',
            icon: Icons.camera_alt_outlined,
            isLoading: _isCapturing && _imageSource == ImageSource.camera,
            onPressed: _isCapturing ? null : _openGuidedCamera,
          ),

          const SizedBox(height: 12),

          // Secondary: Upload from Gallery Button
          CustomButton(
            text: 'Upload from Gallery',
            icon: Icons.photo_library_outlined,
            isOutlined: true,
            isLoading: _isCapturing && _imageSource == ImageSource.gallery,
            onPressed: _isCapturing ? null : _pickFromGallery,
          ),
        ],
      ),
    );
  }

  /// Best-practice guidelines for high-quality retinal imaging
  Widget _buildGuidelinesCard() {
    return CustomCard(
      color: Colors.white,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppConstants.primaryLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.tips_and_updates_rounded,
                  size: 20,
                  color: AppConstants.primaryColor,
                ),
              ),
              const SizedBox(width: 10),
              const Text(
                'Guided Scanning Tips',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppConstants.textDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildGuidelineRow(
            icon: Icons.center_focus_strong_rounded,
            title: 'Align in Oval Guide',
            description: 'Position your eye inside the oval frame until the target border glows green.',
          ),
          const SizedBox(height: 10),
          _buildGuidelineRow(
            icon: Icons.wb_sunny_outlined,
            title: 'Optimal Lighting',
            description: 'Capture in a well-lit room or toggle the flash torch in low-light environments.',
          ),
          const SizedBox(height: 10),
          _buildGuidelineRow(
            icon: Icons.screen_lock_rotation_rounded,
            title: 'Auto-Capture Countdown',
            description: 'Hold steady for 1 second when aligned; the 3-2-1 timer will trigger automatic capture.',
          ),
        ],
      ),
    );
  }

  Widget _buildGuidelineRow({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: AppConstants.primaryColor),
        const SizedBox(width: 10),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: const TextStyle(fontSize: 12, color: AppConstants.textDark, height: 1.35),
              children: [
                TextSpan(
                  text: '$title: ',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                TextSpan(
                  text: description,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Post-capture: Prominent Image Preview with Zoom & Metadata
  Widget _buildPreviewCard() {
    final isFromCamera = _imageSource == ImageSource.camera;

    return CustomCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Preview Container
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Stack(
              children: [
                GestureDetector(
                  onTap: _showFullscreenPreview,
                  child: Container(
                    height: 260,
                    width: double.infinity,
                    color: Colors.black,
                    child: _imageBytes != null
                        ? Image.memory(
                            _imageBytes!,
                            fit: BoxFit.cover,
                          )
                        : (!kIsWeb
                            ? Image.file(
                                File(_selectedImage!.path),
                                fit: BoxFit.cover,
                              )
                            : const SizedBox.shrink()),
                  ),
                ),

                // Source Badge (Camera vs Gallery)
                Positioned(
                  top: 12,
                  left: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: isFromCamera
                          ? AppConstants.primaryColor.withValues(alpha: 0.9)
                          : Colors.blue.shade700.withValues(alpha: 0.9),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.2),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isFromCamera ? Icons.camera_alt_rounded : Icons.photo_library_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          isFromCamera ? 'Guided Scanner Capture' : 'Gallery Upload',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Top right: Close/Discard button
                Positioned(
                  top: 12,
                  right: 12,
                  child: CircleAvatar(
                    backgroundColor: Colors.black54,
                    radius: 18,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: Colors.white,
                        size: 18,
                      ),
                      tooltip: 'Discard image',
                      onPressed: _removeImage,
                    ),
                  ),
                ),

                // Bottom right: Zoom hint button
                Positioned(
                  bottom: 12,
                  right: 12,
                  child: GestureDetector(
                    onTap: _showFullscreenPreview,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.zoom_in_rounded, size: 16, color: Colors.white),
                          SizedBox(width: 4),
                          Text(
                            'Tap to zoom',
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Image Metadata row
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.insert_drive_file_outlined, size: 16, color: Colors.grey.shade600),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          _selectedImage?.name ?? 'retina_scan.jpg',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Colors.grey.shade800,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                if (_imageSizeBytes != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      _formatFileSize(_imageSizeBytes),
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade700,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Quality Check Verification Card with QualityIndicator HUD
  Widget _buildQualityCard() {
    if (_isCheckingQuality) {
      return const CustomCard(
        color: Colors.white,
        child: Row(
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppConstants.primaryColor,
              ),
            ),
            SizedBox(width: 14),
            Expanded(
              child: Text(
                'Analyzing image resolution, contrast & illumination...',
                style: TextStyle(
                  fontSize: 13,
                  color: AppConstants.textDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_qualityAssessment != null) {
      return QualityIndicator(
        quality: _qualityAssessment!,
        showDisclaimer: true,
        compact: false,
      );
    }

    return const SizedBox.shrink();
  }

  /// Retake and Analyze Action Buttons
  Widget _buildActionButtons() {
    final isCamera = _imageSource == ImageSource.camera;
    final isPassed = _qualityAssessment?.isAcceptable ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Primary: Analyze with AI
        CustomButton(
          text: isPassed ? 'Analyze with EyeGuard AI' : 'Analyze Image (Advisory: Low Quality)',
          icon: Icons.auto_awesome_rounded,
          isLoading: _isCheckingQuality,
          onPressed: _startAIAnalysis,
        ),

        const SizedBox(height: 12),

        // Secondary: Retake button
        Row(
          children: [
            Expanded(
              child: CustomButton(
                text: isCamera ? 'Retake Photo' : 'Choose Again',
                icon: Icons.replay_rounded,
                isOutlined: true,
                height: 48,
                onPressed: _retakeImage,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: CustomButton(
                text: isCamera ? 'From Gallery' : 'Use Guided Camera',
                icon: isCamera ? Icons.photo_library_outlined : Icons.camera_alt_outlined,
                isOutlined: true,
                height: 48,
                onPressed: isCamera ? _pickFromGallery : _openGuidedCamera,
              ),
            ),
          ],
        ),
      ],
    );
  }
}