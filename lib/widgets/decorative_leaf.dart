import 'package:flutter/material.dart';

/// Background leaf watermark from SagingAI splash (icons.jsx / screens-onboarding.jsx).
class DecorativeLeaf extends StatelessWidget {
  const DecorativeLeaf({
    super.key,
    this.size = 280,
    this.opacity = 0.13,
    this.color = Colors.white,
    this.rotation = 0,
  });

  final double size;
  final double opacity;
  final Color color;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: rotation,
        child: CustomPaint(
          size: Size(size, size),
          painter: _DecorativeLeafPainter(color: color),
        ),
      ),
    );
  }
}

class _DecorativeLeafPainter extends CustomPainter {
  _DecorativeLeafPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 200;
    canvas.scale(scale);
    final paint = Paint()..color = color;
    final path = Path()
      ..moveTo(180, 20)
      ..cubicTo(90, 20, 30, 60, 30, 140)
      ..cubicTo(30, 152, 32, 162, 35, 172)
      ..cubicTo(65, 166, 130, 150, 165, 82)
      ..close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DecorativeLeafPainter old) => old.color != color;
}
