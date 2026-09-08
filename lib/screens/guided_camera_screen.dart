import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/image_quality_service.dart';
import '../utils/constants.dart';
import '../widgets/eye_position_overlay.dart';
import '../widgets/quality_indicator.dart';

/// Result object returned by GuidedCameraScreen
class GuidedCaptureResult {
  final XFile file;
  final Uint8List bytes;
  final QualityAssessment quality;

  const GuidedCaptureResult({
    required this.file,
    required this.bytes,
    required this.quality,
  });
}

/// Advanced Guided Camera Screen for Eye Screening
class GuidedCameraScreen extends StatefulWidget {
  final bool initialAutoCapture;

  const GuidedCameraScreen({
    super.key,
    this.initialAutoCapture = true,
  });

  @override
  State<GuidedCameraScreen> createState() => _GuidedCameraScreenState();
}

class _GuidedCameraScreenState extends State<GuidedCameraScreen> with WidgetsBindingObserver {
  List<CameraDescription> _cameras = [];
  CameraController? _controller;
  int _selectedCameraIndex = 0;

  bool _isInitializing = true;
  bool _hasPermissionError = false;
  String _errorMessage = '';

  bool _isTorchOn = false;
  bool _isAutoCaptureEnabled = true;
  bool _isCapturing = false;

  QualityAssessment _currentQuality = QualityAssessment.initial();
  bool _isProcessingFrame = false;
  DateTime _lastFrameTime = DateTime.now();

  // Auto-capture countdown management
  Timer? _countdownTimer;
  int? _countdownSeconds;
  DateTime? _acceptableSince;
  static const Duration _requiredStableDuration = Duration(milliseconds: 1000);

  final ImagePicker _fallbackPicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _isAutoCaptureEnabled = widget.initialAutoCapture;
    _initCameras();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final CameraController? cameraController = _controller;
    if (cameraController == null || !cameraController.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.inactive) {
      cameraController.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initCameraController(_cameras[_selectedCameraIndex]);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _cancelCountdown();
    _stopImageStream();
    _controller?.dispose();
    ImageQualityService.resetStabilityTracker();
    super.dispose();
  }

  /// Initialize available device cameras
  Future<void> _initCameras() async {
    setState(() {
      _isInitializing = true;
      _hasPermissionError = false;
      _errorMessage = '';
    });

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        setState(() {
          _isInitializing = false;
          _hasPermissionError = true;
          _errorMessage = 'No optical camera device found on this system.';
        });
        return;
      }

      // Default to rear camera if available
      int initialIndex = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
      );
      if (initialIndex == -1) initialIndex = 0;
      _selectedCameraIndex = initialIndex;

      await _initCameraController(_cameras[_selectedCameraIndex]);
    } catch (e) {
      if (mounted) {
        setState(() {
          _isInitializing = false;
          _hasPermissionError = true;
          _errorMessage = 'Camera initialization failed: $e';
        });
      }
    }
  }

  /// Configure and start the camera controller
  Future<void> _initCameraController(CameraDescription cameraDescription) async {
    final prevController = _controller;
    if (prevController != null) {
      await _stopImageStream();
      await prevController.dispose();
    }

    final CameraController newController = CameraController(
      cameraDescription,
      ResolutionPreset.high,
      enableAudio: false,
      imageFormatGroup: Platform.isIOS
          ? ImageFormatGroup.bgra8888
          : ImageFormatGroup.yuv420,
    );

    _controller = newController;

    try {
      await newController.initialize();
      ImageQualityService.resetStabilityTracker();

      if (mounted) {
        setState(() {
          _isInitializing = false;
          _hasPermissionError = false;
          _isTorchOn = false;
        });
      }

      // Start live stream for real-time quality analysis
      await _startImageStream();
    } on CameraException catch (e) {
      if (mounted) {
        setState(() {
          _isInitializing = false;
          _hasPermissionError = true;
          _errorMessage = e.code == 'CameraAccessDenied'
              ? 'Camera permission was denied. Please allow camera access in settings.'
              : 'Camera error: ${e.description ?? e.code}';
        });
      }
    }
  }

  /// Start camera frame image stream
  Future<void> _startImageStream() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      await _controller!.startImageStream((CameraImage image) {
        final now = DateTime.now();
        // Throttle frame processing to ~8-10 fps (every 110ms) to ensure lightweight UI
        if (_isProcessingFrame || _isCapturing || now.difference(_lastFrameTime).inMilliseconds < 110) {
          return;
        }

        _isProcessingFrame = true;
        _lastFrameTime = now;

        try {
          final assessment = ImageQualityService.analyzeCameraImage(image);
          if (mounted) {
            setState(() {
              _currentQuality = assessment;
            });
            _evaluateAutoCapture(assessment);
          }
        } catch (e) {
          if (kDebugMode) {
            print('Image stream processing error: $e');
          }
        } finally {
          _isProcessingFrame = false;
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print('Error starting image stream: $e');
      }
    }
  }

  /// Stop frame stream safely
  Future<void> _stopImageStream() async {
    if (_controller != null && _controller!.value.isInitialized && _controller!.value.isStreamingImages) {
      try {
        await _controller!.stopImageStream();
      } catch (e) {
        if (kDebugMode) {
          print('Error stopping image stream: $e');
        }
      }
    }
  }

  /// Handle auto-capture countdown logic
  void _evaluateAutoCapture(QualityAssessment quality) {
    if (!_isAutoCaptureEnabled || _isCapturing) return;

    if (quality.isAcceptable) {
      _acceptableSince ??= DateTime.now();

      final elapsed = DateTime.now().difference(_acceptableSince!);
      if (elapsed >= _requiredStableDuration && _countdownTimer == null && _countdownSeconds == null) {
        _startCountdown();
      }
    } else {
      // Quality fell below threshold: reset stability timer & cancel active countdown
      _acceptableSince = null;
      if (_countdownTimer != null) {
        _cancelCountdown();
      }
    }
  }

  void _startCountdown() {
    _countdownSeconds = 3;
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      setState(() {
        if (_countdownSeconds != null && _countdownSeconds! > 1) {
          _countdownSeconds = _countdownSeconds! - 1;
        } else {
          _cancelCountdown();
          _triggerCapture();
        }
      });
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    _countdownTimer = null;
    if (mounted) {
      setState(() {
        _countdownSeconds = null;
      });
    }
  }

  /// Toggle torch / flash for low light environments
  Future<void> _toggleTorch() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final newTorch = !_isTorchOn;
      await _controller!.setFlashMode(newTorch ? FlashMode.torch : FlashMode.off);
      setState(() {
        _isTorchOn = newTorch;
      });
    } catch (e) {
      _showSnackbar('Torch not supported on this lens');
    }
  }

  /// Switch between rear and front cameras
  Future<void> _switchCamera() async {
    if (_cameras.length < 2) return;

    _cancelCountdown();
    final nextIndex = (_selectedCameraIndex + 1) % _cameras.length;
    setState(() {
      _selectedCameraIndex = nextIndex;
      _isInitializing = true;
    });

    await _initCameraController(_cameras[_selectedCameraIndex]);
  }

  /// Capture photo either via auto-countdown or manual trigger
  Future<void> _triggerCapture({bool forceManual = false}) async {
    if (_isCapturing || _controller == null || !_controller!.value.isInitialized) return;

    if (!forceManual && !_currentQuality.isAcceptable) {
      _showSnackbar('Please adjust your position and lighting first.');
      return;
    }

    setState(() {
      _isCapturing = true;
    });

    try {
      await _stopImageStream();
      final XFile photo = await _controller!.takePicture();
      final Uint8List bytes = await photo.readAsBytes();

      // Perform a final comprehensive quality assessment on the full-resolution photo
      final fullResQuality = ImageQualityService.analyzeImageBytes(bytes);

      if (mounted) {
        Navigator.pop(
          context,
          GuidedCaptureResult(
            file: photo,
            bytes: bytes,
            quality: fullResQuality,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isCapturing = false;
        });
        _showSnackbar('Failed to capture photo: $e');
        _startImageStream();
      }
    }
  }

  /// Gallery upload fallback
  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _fallbackPicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 98,
      );

      if (image == null) return;

      final bytes = await image.readAsBytes();
      final quality = ImageQualityService.analyzeImageBytes(bytes);

      if (mounted) {
        Navigator.pop(
          context,
          GuidedCaptureResult(
            file: image,
            bytes: bytes,
            quality: quality,
          ),
        );
      }
    } catch (e) {
      _showSnackbar('Could not open gallery: $e');
    }
  }

  void _showSnackbar(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: AppConstants.textDark,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: _isInitializing
            ? _buildLoadingView()
            : (_hasPermissionError ? _buildErrorView() : _buildLiveScannerView()),
      ),
    );
  }

  /// Loading state view
  Widget _buildLoadingView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppConstants.primaryColor.withValues(alpha: 0.15),
            ),
            child: const CircularProgressIndicator(
              color: AppConstants.primaryColor,
              strokeWidth: 3,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Starting Optical Camera...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Calibrating real-time image quality sensors',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  /// Permission denied / error state view
  Widget _buildErrorView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 28.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppConstants.errorColor.withValues(alpha: 0.15),
              ),
              child: const Icon(
                Icons.no_photography_rounded,
                color: AppConstants.errorColor,
                size: 52,
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              'Camera Unavailable',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.75),
                fontSize: 13,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            // Retry Camera Button
            ElevatedButton.icon(
              onPressed: _initCameras,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Retry Camera Access'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppConstants.primaryColor,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            // Gallery Upload Fallback
            OutlinedButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('Upload Eye Image from Gallery'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 14),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back to Scanner Menu', style: TextStyle(color: Colors.grey)),
            ),
          ],
        ),
      ),
    );
  }

  /// Live Scanner Main View
  Widget _buildLiveScannerView() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return _buildLoadingView();
    }

    final isAcceptable = _currentQuality.isAcceptable;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Live Camera Preview (Clipped and centered)
        Center(
          child: CameraPreview(controller),
        ),

        // 2. Eye Position Overlay & Countdown
        EyePositionOverlay(
          quality: _currentQuality,
          countdownSeconds: _countdownSeconds,
          isScanning: _isCapturing,
        ),

        // 3. Top Header Controls Bar
        Positioned(
          top: 12,
          left: 16,
          right: 16,
          child: _buildTopHeaderBar(),
        ),

        // 4. Bottom Quality HUD & Shutter Controls
        Positioned(
          left: 16,
          right: 16,
          bottom: 20,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Real-time HUD Quality Indicator
              QualityIndicator(
                quality: _currentQuality,
                showDisclaimer: true,
              ),

              const SizedBox(height: 18),

              // Bottom Shutter & Controls Row
              _buildBottomControlsRow(isAcceptable),
            ],
          ),
        ),
      ],
    );
  }

  /// Top Header Bar
  Widget _buildTopHeaderBar() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        // Close Button
        CircleAvatar(
          backgroundColor: Colors.black54,
          radius: 20,
          child: IconButton(
            icon: const Icon(Icons.close_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Cancel scan',
          ),
        ),

        // Header Title Badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white24, width: 1),
          ),
          child: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.remove_red_eye_rounded, color: AppConstants.primaryColor, size: 16),
              SizedBox(width: 6),
              Text(
                'Guided Eye Scanner',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.3,
                ),
              ),
            ],
          ),
        ),

        // Torch / Flash Toggle Button
        CircleAvatar(
          backgroundColor: _isTorchOn ? AppConstants.primaryColor : Colors.black54,
          radius: 20,
          child: IconButton(
            icon: Icon(
              _isTorchOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              color: Colors.white,
              size: 20,
            ),
            onPressed: _toggleTorch,
            tooltip: 'Toggle illumination torch',
          ),
        ),
      ],
    );
  }

  /// Bottom Shutter Row with Auto-Capture toggle, Switch Lens, and Gallery
  Widget _buildBottomControlsRow(bool isAcceptable) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        // Gallery Upload Quick Button
        _buildCircularToolButton(
          icon: Icons.photo_library_outlined,
          tooltip: 'Select from Gallery',
          onTap: _pickFromGallery,
        ),

        // Central Shutter Button (Manual Capture / Trigger)
        GestureDetector(
          onTap: () => _triggerCapture(forceManual: true),
          child: Container(
            width: 76,
            height: 76,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: isAcceptable ? AppConstants.primaryColor : Colors.white.withValues(alpha: 0.6),
                width: 3.5,
              ),
              boxShadow: isAcceptable
                  ? [
                      BoxShadow(
                        color: AppConstants.primaryColor.withValues(alpha: 0.6),
                        blurRadius: 18,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isAcceptable ? AppConstants.primaryColor : Colors.white.withValues(alpha: 0.85),
              ),
              child: Center(
                child: _isCapturing
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2.5,
                        ),
                      )
                    : Icon(
                        Icons.camera_alt_rounded,
                        color: isAcceptable ? Colors.white : AppConstants.textDark,
                        size: 32,
                      ),
              ),
            ),
          ),
        ),

        // Switch Lens Button (Rear vs Front)
        if (_cameras.length > 1)
          _buildCircularToolButton(
            icon: Icons.cameraswitch_rounded,
            tooltip: 'Switch Camera',
            onTap: _switchCamera,
          )
        else
          // Auto-Capture Mode Toggle
          _buildCircularToolButton(
            icon: _isAutoCaptureEnabled ? Icons.timer_rounded : Icons.timer_off_outlined,
            tooltip: _isAutoCaptureEnabled ? 'Auto-capture ON' : 'Auto-capture OFF',
            isActive: _isAutoCaptureEnabled,
            onTap: () {
              setState(() {
                _isAutoCaptureEnabled = !_isAutoCaptureEnabled;
                if (!_isAutoCaptureEnabled) _cancelCountdown();
              });
              _showSnackbar(_isAutoCaptureEnabled ? 'Auto-capture enabled' : 'Auto-capture disabled');
            },
          ),
      ],
    );
  }

  Widget _buildCircularToolButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return CircleAvatar(
      radius: 24,
      backgroundColor: isActive
          ? AppConstants.primaryColor.withValues(alpha: 0.8)
          : Colors.black.withValues(alpha: 0.65),
      child: IconButton(
        icon: Icon(icon, color: Colors.white, size: 22),
        tooltip: tooltip,
        onPressed: onTap,
      ),
    );
  }
}
