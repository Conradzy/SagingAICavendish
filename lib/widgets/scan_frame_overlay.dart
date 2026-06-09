import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../core/scan_constants.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

/// Square scan frame with dimmed mask — marks the region used for 224×224 analysis.
class ScanFrameOverlay extends StatelessWidget {
  const ScanFrameOverlay({
    super.key,
    this.frameFraction = kScanFrameFraction,
    this.showHint = true,
  });

  /// Fraction of the shorter side used for the square frame.
  final double frameFraction;
  final bool showHint;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = math.min(constraints.maxWidth, constraints.maxHeight) * frameFraction;
        return CustomPaint(
          painter: _ScanMaskPainter(frameSide: side),
          child: Center(
            child: SizedBox(
              width: side,
              height: side,
              child: Stack(
                children: [
                  ..._corners(),
                  if (showHint)
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.black.withValues(alpha: 0.55),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Fit in square · ${kScanInputSize}x$kScanInputSize',
                            style: AppTypography.mono(size: 10, color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _corners() => [
        const Positioned(top: 0, left: 0, child: _ScanCorner()),
        const Positioned(top: 0, right: 0, child: _ScanCorner(flipH: true)),
        const Positioned(bottom: 0, left: 0, child: _ScanCorner(flipV: true)),
        const Positioned(bottom: 0, right: 0, child: _ScanCorner(flipH: true, flipV: true)),
      ];

}

class _ScanMaskPainter extends CustomPainter {
  _ScanMaskPainter({required this.frameSide});

  final double frameSide;

  @override
  void paint(Canvas canvas, Size size) {
    final hole = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: frameSide,
      height: frameSide,
    );
    final overlay = Path()..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final cut = Path()..addRRect(RRect.fromRectAndRadius(hole, const Radius.circular(4)));
    final mask = Path.combine(PathOperation.difference, overlay, cut);
    canvas.drawPath(mask, Paint()..color = Colors.black.withValues(alpha: 0.52));

    final border = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawRRect(RRect.fromRectAndRadius(hole, const Radius.circular(4)), border);
  }

  @override
  bool shouldRepaint(covariant _ScanMaskPainter oldDelegate) => oldDelegate.frameSide != frameSide;
}

class _ScanCorner extends StatelessWidget {
  const _ScanCorner({this.flipH = false, this.flipV = false});

  final bool flipH;
  final bool flipV;

  @override
  Widget build(BuildContext context) {
    return Transform(
      alignment: Alignment.center,
      transform: Matrix4.diagonal3Values(flipH ? -1.0 : 1.0, flipV ? -1.0 : 1.0, 1.0),
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AppColors.yBanana, width: 3),
            left: BorderSide(color: AppColors.yBanana, width: 3),
          ),
        ),
      ),
    );
  }
}
