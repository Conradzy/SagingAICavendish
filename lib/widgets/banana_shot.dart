import 'package:flutter/material.dart';

import '../core/theme/app_colors.dart';
import '../core/theme/app_typography.dart';

class BananaStageColors {
  const BananaStageColors(this.a, this.b, this.spot);
  final Color a;
  final Color b;
  final Color spot;
}

const _stageMap = <String, BananaStageColors>{
  'unripe': BananaStageColors(Color(0xFF7CB342), Color(0xFF33691E), Color(0xFF558B2F)),
  'partial': BananaStageColors(Color(0xFFC5D940), Color(0xFF7CB342), Color(0xFF33691E)),
  'ripe': BananaStageColors(Color(0xFFFFD166), Color(0xFFF7C948), Color(0xFFA37200)),
  'overripe': BananaStageColors(Color(0xFFE8A33A), Color(0xFF7C4A0A), Color(0xFF3B2A0F)),
  'rotten': BananaStageColors(Color(0xFF8B6F47), Color(0xFF3B2A0F), Color(0xFF1A1208)),
  'diseased': BananaStageColors(Color(0xFFD4B95A), Color(0xFF7C4A0A), Color(0xFF1A1208)),
  'leaf': BananaStageColors(Color(0xFF2ECC71), Color(0xFF14532D), Color(0xFF7C4A0A)),
};

class BananaShot extends StatelessWidget {
  const BananaShot({
    super.key,
    this.stage = 'ripe',
    this.size = 180,
    this.label,
    this.expandWidth = false,
  });

  final String stage;
  final double size;
  final String? label;
  final bool expandWidth;

  @override
  Widget build(BuildContext context) {
    final c = _stageMap[stage] ?? _stageMap['ripe']!;

    return Container(
      width: expandWidth ? double.infinity : size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: RadialGradient(
          center: const Alignment(-0.4, -0.4),
          radius: 1.1,
          colors: [c.a, c.b],
        ),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox(
            width: size * 0.8,
            height: size * 0.8,
            child: CustomPaint(
              painter: stage == 'leaf'
                  ? _LeafArtPainter(c)
                  : _BananaArtPainter(c, showSpots: stage == 'diseased' || stage == 'overripe' || stage == 'rotten'),
            ),
          ),
          if (label != null)
            Positioned(
              left: 10,
              bottom: 10,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.92),
                  borderRadius: BorderRadius.circular(100),
                ),
                child: Text(
                  label!,
                  style: AppTypography.mono(size: 10, color: AppColors.gDark, letterSpacing: 0.3),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _BananaArtPainter extends CustomPainter {
  _BananaArtPainter(this.c, {required this.showSpots});
  final BananaStageColors c;
  final bool showSpots;

  @override
  void paint(Canvas canvas, Size size) {
    final fill = Paint()..color = c.a;
    final stroke = Paint()
      ..color = AppColors.gDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeJoin = StrokeJoin.round;
    final s = size.width / 120;
    canvas.scale(s);
    final p1 = Path()
      ..moveTo(14, 70)
      ..cubicTo(14, 92, 32, 103, 55, 103)
      ..cubicTo(81, 103, 100, 84, 100, 62)
      ..cubicTo(100, 58, 99, 55, 97, 53)
      ..cubicTo(95, 70, 82, 83, 64, 85)
      ..cubicTo(42, 87, 23, 81, 14, 70)
      ..close();
    canvas.drawPath(p1, fill);
    canvas.drawPath(p1, stroke);
    if (showSpots) {
      final spot = Paint()..color = c.spot.withValues(alpha: 0.7);
      canvas.drawOval(const Rect.fromLTWH(44, 55, 12, 6), spot);
      canvas.drawOval(const Rect.fromLTWH(65, 75, 10, 6), spot);
      canvas.drawOval(const Rect.fromLTWH(31, 70, 8, 4), spot);
    }
  }

  @override
  bool shouldRepaint(covariant _BananaArtPainter old) => old.c != c || old.showSpots != showSpots;
}

class _LeafArtPainter extends CustomPainter {
  _LeafArtPainter(this.c);
  final BananaStageColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 100;
    canvas.scale(s);
    final fill = Paint()..color = const Color(0xFF43A047);
    final stroke = Paint()
      ..color = AppColors.gDark
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final leaf = Path()
      ..moveTo(85, 15)
      ..cubicTo(45, 15, 25, 33, 20, 65)
      ..cubicTo(20, 70, 21, 74, 22, 78)
      ..cubicTo(36, 75, 64, 68, 80, 41)
      ..close();
    canvas.drawPath(leaf, fill);
    canvas.drawPath(leaf, stroke);
    final spot = Paint()..color = c.spot.withValues(alpha: 0.7);
    canvas.drawCircle(const Offset(58, 42), 2.5, spot);
    canvas.drawCircle(const Offset(48, 58), 3, spot);
    canvas.drawCircle(const Offset(40, 72), 2, spot);
  }

  @override
  bool shouldRepaint(covariant _LeafArtPainter old) => false;
}
