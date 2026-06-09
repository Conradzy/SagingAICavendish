import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:flutter/material.dart';

import '../core/scan_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';
import '../icons/saging_icons.dart';
import '../utils/scan_image_crop.dart';
import '../widgets/saging_widgets.dart';

/// In-app square crop editor for gallery uploads (224×224 scan area).
class ScanImageCropScreen extends StatefulWidget {
  const ScanImageCropScreen({super.key, required this.imagePath});

  final String imagePath;

  static Future<String?> open(BuildContext context, String imagePath) {
    return Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => ScanImageCropScreen(imagePath: imagePath),
        fullscreenDialog: true,
      ),
    );
  }

  @override
  State<ScanImageCropScreen> createState() => _ScanImageCropScreenState();
}

class _ScanImageCropScreenState extends State<ScanImageCropScreen> {
  final _cropController = CropController();
  Uint8List? _imageBytes;
  bool _loading = true;
  bool _cropping = false;
  bool _undoEnabled = false;
  bool _redoEnabled = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadImage();
  }

  Future<void> _loadImage() async {
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      if (!mounted) return;
      setState(() {
        _imageBytes = bytes;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load image: $e';
        _loading = false;
      });
    }
  }

  void _onCropped(CropResult result) {
    if (!mounted) return;
    switch (result) {
      case CropSuccess(:final croppedImage):
        _saveAndClose(croppedImage);
      case CropFailure(:final cause):
        setState(() {
          _cropping = false;
          _error = 'Crop failed: $cause';
        });
    }
  }

  Future<void> _saveAndClose(Uint8List bytes) async {
    try {
      final path = await saveScanCropBytes(bytes);
      if (!mounted) return;
      Navigator.of(context).pop(path);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cropping = false;
        _error = e.toString();
      });
    }
  }

  void _applyCrop() {
    setState(() {
      _cropping = true;
      _error = null;
    });
    _cropController.crop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.captureBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              child: Row(
                children: [
                  BackButtonCircle(onTap: () => Navigator.of(context).pop()),
                  Expanded(
                    child: Text(
                      'Crop for scan',
                      style: AppTypography.section(16, color: Colors.white),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 42),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 0),
              child: Text(
                'Pinch to zoom, drag to position. Square crop matches the scan frame ($kScanInputSize×$kScanInputSize).',
                style: AppTypography.body(13, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: _buildCropArea(),
                ),
              ),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                child: Text(_error!, style: AppTypography.body(12, color: AppColors.orange), textAlign: TextAlign.center),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton.icon(
                    onPressed: _undoEnabled ? _cropController.undo : null,
                    icon: const Icon(Icons.undo, color: Colors.white70, size: 20),
                    label: Text('Undo', style: AppTypography.poppins(size: 13, color: Colors.white70)),
                  ),
                  const SizedBox(width: 16),
                  TextButton.icon(
                    onPressed: _redoEnabled ? _cropController.redo : null,
                    icon: const Icon(Icons.redo, color: Colors.white70, size: 20),
                    label: Text('Redo', style: AppTypography.poppins(size: 13, color: Colors.white70)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  Expanded(
                    child: SecondaryButton(
                      onPressed: _cropping ? null : () => Navigator.of(context).pop(),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: PrimaryButton(
                      onPressed: _cropping || _imageBytes == null ? null : _applyCrop,
                      child: _cropping
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [IconCheck(color: Colors.white), SizedBox(width: 8), Text('Use photo')],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCropArea() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.yBanana));
    }
    if (_error != null && _imageBytes == null) {
      return Center(child: Text(_error!, style: AppTypography.body(14, color: Colors.white70), textAlign: TextAlign.center));
    }
    final bytes = _imageBytes;
    if (bytes == null) return const SizedBox.shrink();

    return Stack(
      fit: StackFit.expand,
      children: [
        Crop(
          controller: _cropController,
          image: bytes,
          aspectRatio: 1,
          interactive: true,
          fixCropRect: true,
          maskColor: Colors.black.withValues(alpha: 0.55),
          radius: 4,
          onCropped: _onCropped,
          onHistoryChanged: (history) {
            setState(() {
              _undoEnabled = history.undoCount > 0;
              _redoEnabled = history.redoCount > 0;
            });
          },
          initialRectBuilder: InitialRectBuilder.withBuilder((viewport, image) {
            final side = math.min(viewport.width, viewport.height) * kScanFrameFraction;
            return Rect.fromCenter(
              center: viewport.center,
              width: side,
              height: side,
            );
          }),
          cornerDotBuilder: (size, edge) => Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              color: AppColors.yBanana,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
          ),
          overlayBuilder: (context, rect) {
            return CustomPaint(
              size: Size(rect.width, rect.height),
              painter: _CropGridPainter(),
            );
          },
        ),
      ],
    );
  }
}

class _CropGridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final dx = size.width * i / 3;
      final dy = size.height * i / 3;
      canvas.drawLine(Offset(dx, 0), Offset(dx, size.height), paint);
      canvas.drawLine(Offset(0, dy), Offset(size.width, dy), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
