import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/scan_constants.dart';
import '../core/theme/app_typography.dart';
import '../utils/scan_image_crop.dart';
import 'scan_frame_overlay.dart';

/// In-app live camera preview with square scan guidelines (not the system camera app).
class ScanCameraView extends StatefulWidget {
  const ScanCameraView({super.key});

  @override
  ScanCameraViewState createState() => ScanCameraViewState();
}

class ScanCameraViewState extends State<ScanCameraView> {
  CameraController? _controller;
  String? _error;
  bool _initializing = true;
  Size _viewportSize = Size.zero;

  bool get isReady => _controller?.value.isInitialized ?? false;

  @override
  void initState() {
    super.initState();
    _initCamera();
  }

  Future<void> _initCamera() async {
    setState(() {
      _initializing = true;
      _error = null;
    });

    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (!mounted) return;
      setState(() {
        _error = 'Camera permission is required to scan.';
        _initializing = false;
      });
      return;
    }

    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        throw StateError('No camera found on this device');
      }
      final back = cameras.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.back,
        orElse: () => cameras.first,
      );

      final controller = CameraController(
        back,
        ResolutionPreset.high,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _initializing = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not start camera: $e';
        _initializing = false;
      });
    }
  }

  /// Captures and crops to the on-screen square guide (no extra zoom).
  Future<String?> takePreparedPhoto() async {
    final c = _controller;
    if (c == null || !c.value.isInitialized || c.value.isTakingPicture) return null;
    if (_viewportSize == Size.zero) return null;

    final file = await c.takePicture();
    return prepareScanImage(
      file.path,
      viewportSize: _viewportSize,
      frameFraction: kScanFrameFraction,
    );
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_error!, style: AppTypography.body(14, color: Colors.white70), textAlign: TextAlign.center),
              const SizedBox(height: 12),
              TextButton(onPressed: _initCamera, child: const Text('Try again')),
            ],
          ),
        ),
      );
    }

    if (_initializing || _controller == null || !_controller!.value.isInitialized) {
      return const Center(child: CircularProgressIndicator(color: Colors.white54));
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        _viewportSize = Size(constraints.maxWidth, constraints.maxHeight);
        return ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              FittedBox(
                fit: BoxFit.cover,
                child: SizedBox(
                  width: _controller!.value.previewSize!.height,
                  height: _controller!.value.previewSize!.width,
                  child: CameraPreview(_controller!),
                ),
              ),
              const ScanFrameOverlay(),
            ],
          ),
        );
      },
    );
  }
}
