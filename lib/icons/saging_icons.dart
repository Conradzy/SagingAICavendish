import 'package:flutter/material.dart';

class SagingIcon extends StatelessWidget {
  const SagingIcon({
    super.key,
    required this.child,
    this.size = 22,
    this.color,
    this.stroke = 1.8,
  });

  final Widget child;
  final double size;
  final Color? color;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: IconTheme(
        data: IconThemeData(color: color, size: size),
        child: child,
      ),
    );
  }
}

class _StrokePainter extends CustomPainter {
  _StrokePainter({required this.paths, required this.color, required this.stroke});

  final List<Path> paths;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * (size.width / 24)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final p in paths) {
      canvas.drawPath(p, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _StrokePainter old) =>
      old.color != color || old.stroke != stroke;
}

Widget _strokeIcon(List<Path Function(Size)> builders, {double size = 22, Color? color, double stroke = 1.8}) {
  return CustomPaint(
    size: Size(size, size),
    painter: _StrokePainter(
      paths: builders.map((b) => b(Size(size, size))).toList(),
      color: color ?? Colors.black,
      stroke: stroke,
    ),
  );
}

Path _p(Size s, void Function(Path path, Size sz) draw) {
  final path = Path();
  draw(path, s);
  return path;
}

class IconHome extends StatelessWidget {
  const IconHome({super.key, this.size = 22, this.color, this.stroke = 1.8});
  final double size;
  final Color? color;
  final double stroke;
  @override
  Widget build(BuildContext context) => _strokeIcon([
        (s) => _p(s, (p, sz) {
          p.moveTo(sz.width * 3 / 24, sz.height * 11 / 24);
          p.lineTo(sz.width * 12 / 24, sz.height * 3 / 24);
          p.lineTo(sz.width * 21 / 24, sz.height * 11 / 24);
          p.moveTo(sz.width * 5 / 24, sz.height * 10 / 24);
          p.lineTo(sz.width * 5 / 24, sz.height * 21 / 24);
          p.lineTo(sz.width * 19 / 24, sz.height * 21 / 24);
          p.lineTo(sz.width * 19 / 24, sz.height * 10 / 24);
          p.moveTo(sz.width * 10 / 24, sz.height * 21 / 24);
          p.lineTo(sz.width * 10 / 24, sz.height * 15 / 24);
          p.lineTo(sz.width * 14 / 24, sz.height * 15 / 24);
          p.lineTo(sz.width * 14 / 24, sz.height * 21 / 24);
        }),
      ], size: size, color: color, stroke: stroke);
}

class IconScan extends StatelessWidget {
  const IconScan({super.key, this.size = 22, this.color, this.stroke = 1.8});
  final double size;
  final Color? color;
  final double stroke;
  @override
  Widget build(BuildContext context) => _strokeIcon([
        (s) => _p(s, (p, sz) {
          final sx = sz.width / 24;
          final sy = sz.height / 24;
          p.moveTo(3 * sx, 7 * sy);
          p.lineTo(3 * sx, 5 * sy);
          p.moveTo(17 * sx, 3 * sy);
          p.lineTo(19 * sx, 3 * sy);
          p.moveTo(21 * sx, 17 * sy);
          p.lineTo(21 * sx, 19 * sy);
          p.moveTo(7 * sx, 21 * sy);
          p.lineTo(5 * sx, 21 * sy);
          p.moveTo(7 * sx, 12 * sy);
          p.lineTo(17 * sx, 12 * sy);
        }),
      ], size: size, color: color, stroke: stroke);
}

// Simplified icons using Material where close enough + custom banana/leaf
class IconHistory extends StatelessWidget {
  const IconHistory({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) =>
      Icon(Icons.history, size: size, color: color);
}

class IconUser extends StatelessWidget {
  const IconUser({super.key, this.size = 22, this.color, this.stroke = 1.8});
  final double size;
  final Color? color;
  final double stroke;
  @override
  Widget build(BuildContext context) => _strokeIcon([
        (s) => _p(s, (p, sz) {
          p.addOval(Rect.fromCircle(center: Offset(sz.width / 2, sz.height * 8 / 24), radius: sz.width * 4 / 24));
          p.moveTo(sz.width * 4 / 24, sz.height * 21 / 24);
          p.arcToPoint(Offset(sz.width * 20 / 24, sz.height * 21 / 24), radius: const Radius.circular(40), clockwise: false);
        }),
      ], size: size, color: color, stroke: stroke);
}

class IconBack extends StatelessWidget {
  const IconBack({super.key, this.size = 22, this.color, this.stroke = 1.8});
  final double size;
  final Color? color;
  final double stroke;
  @override
  Widget build(BuildContext context) => Icon(Icons.chevron_left, size: size + 4, color: color);
}

class IconChev extends StatelessWidget {
  const IconChev({super.key, this.size = 22, this.color, this.stroke = 1.8});
  final double size;
  final Color? color;
  final double stroke;
  @override
  Widget build(BuildContext context) => Icon(Icons.chevron_right, size: size, color: color);
}

class IconClose extends StatelessWidget {
  const IconClose({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.close, size: size, color: color);
}

class IconCheck extends StatelessWidget {
  const IconCheck({super.key, this.size = 22, this.color, this.stroke = 1.8});
  final double size;
  final Color? color;
  final double stroke;
  @override
  Widget build(BuildContext context) => Icon(Icons.check, size: size, color: color);
}

class IconMail extends StatelessWidget {
  const IconMail({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.mail_outline, size: size, color: color);
}

class IconLock extends StatelessWidget {
  const IconLock({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.lock_outline, size: size, color: color);
}

class IconEye extends StatelessWidget {
  const IconEye({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.visibility_outlined, size: size, color: color);
}

class IconUserOutline extends StatelessWidget {
  const IconUserOutline({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.person_outline, size: size, color: color);
}

class IconCamera extends StatelessWidget {
  const IconCamera({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.camera_alt_outlined, size: size, color: color);
}

class IconUpload extends StatelessWidget {
  const IconUpload({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.upload, size: size, color: color);
}

class IconGallery extends StatelessWidget {
  const IconGallery({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.photo_library_outlined, size: size, color: color);
}

class IconBell extends StatelessWidget {
  const IconBell({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.notifications_outlined, size: size, color: color);
}

class IconShield extends StatelessWidget {
  const IconShield({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.shield_outlined, size: size, color: color);
}

class IconBolt extends StatelessWidget {
  const IconBolt({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.bolt, size: size, color: color);
}

class IconSparkle extends StatelessWidget {
  const IconSparkle({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.auto_awesome, size: size, color: color);
}

class IconWifiOff extends StatelessWidget {
  const IconWifiOff({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.wifi_off, size: size, color: color);
}

class IconLeaf extends StatelessWidget {
  const IconLeaf({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.eco_outlined, size: size, color: color);
}

class IconAlert extends StatelessWidget {
  const IconAlert({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.warning_amber_rounded, size: size, color: color);
}

class IconInfo extends StatelessWidget {
  const IconInfo({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.info_outline, size: size, color: color);
}

class IconCog extends StatelessWidget {
  const IconCog({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.settings_outlined, size: size, color: color);
}

class IconLogout extends StatelessWidget {
  const IconLogout({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.logout, size: size, color: color);
}

class IconEdit extends StatelessWidget {
  const IconEdit({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.edit_outlined, size: size, color: color);
}

class IconTrash extends StatelessWidget {
  const IconTrash({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.delete_outline, size: size, color: color);
}

class IconHeart extends StatelessWidget {
  const IconHeart({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.favorite_border, size: size, color: color);
}

class IconFilter extends StatelessWidget {
  const IconFilter({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.filter_list, size: size, color: color);
}

class IconPlus extends StatelessWidget {
  const IconPlus({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.add, size: size, color: color);
}

class IconStat extends StatelessWidget {
  const IconStat({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(Icons.show_chart, size: size, color: color);
}

class IconGoogle extends StatelessWidget {
  const IconGoogle({super.key, this.size = 20});

  final double size;

  static const _asset = 'assets/images/google_logo.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      _asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      filterQuality: FilterQuality.high,
    );
  }
}

class BananaIcon extends StatelessWidget {
  const BananaIcon({super.key, this.size = 28, this.color = const Color(0xFFF7C948)});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _BananaIconPainter(color: color)),
    );
  }
}

class _BananaIconPainter extends CustomPainter {
  _BananaIconPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 32;
    canvas.scale(scale);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = const Color(0xFF14532D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeJoin = StrokeJoin.round;
    final path1 = Path()
      ..moveTo(5, 18)
      ..cubicTo(5, 24, 10, 27, 16, 27)
      ..cubicTo(23, 27, 28, 22, 28, 16)
      ..cubicTo(28, 15, 27.6, 14, 27, 13.5)
      ..cubicTo(26.5, 18, 22, 23, 16, 23.5)
      ..cubicTo(10, 24, 5, 22, 3, 18)
      ..close();
    final path2 = Path()
      ..moveTo(4, 17)
      ..cubicTo(4, 18.5, 4.5, 20, 5.5, 21)
      ..cubicTo(8.5, 21.5, 12, 20.8, 14.5, 18.8)
      ..cubicTo(17, 16.8, 18.5, 14.3, 18.7, 11)
      ..cubicTo(18.8, 9.5, 18.3, 8.5, 17.5, 7.8)
      ..cubicTo(16.5, 12.3, 13, 15.3, 8.5, 16.5)
      ..cubicTo(5.5, 17.3, 4, 16.8, 3.5, 16);
    canvas.drawPath(path1, fill);
    canvas.drawPath(path1, stroke);
    canvas.drawPath(path2, fill..color = color.withValues(alpha: 0.85));
    canvas.drawPath(path2, stroke);
    final stem = Path()
      ..moveTo(17.5, 8.2)
      ..cubicTo(18, 7.4, 19.2, 6.8, 20.2, 6.7)
      ..lineTo(21.2, 7.5)
      ..cubicTo(20.9, 8.2, 20.1, 8.7, 19.5, 9);
    canvas.drawPath(stem, Paint()..color = const Color(0xFF3B2A1A));
    canvas.drawPath(stem, stroke);
  }

  @override
  bool shouldRepaint(covariant _BananaIconPainter old) => old.color != color;
}

class LeafIcon extends StatelessWidget {
  const LeafIcon({super.key, this.size = 28, this.color = const Color(0xFF2ECC71)});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _LeafIconPainter(color: color)),
    );
  }
}

class _LeafIconPainter extends CustomPainter {
  _LeafIconPainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 32;
    canvas.scale(scale);
    final fill = Paint()..color = color;
    final stroke = Paint()
      ..color = const Color(0xFF14532D)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;
    final leaf = Path()
      ..moveTo(27, 5)
      ..cubicTo(13, 5, 5, 12, 5, 23)
      ..cubicTo(5, 24.5, 5.2, 25.8, 5.5, 27)
      ..cubicTo(10, 26, 20, 24, 27, 15)
      ..close();
    canvas.drawPath(leaf, fill);
    canvas.drawPath(leaf, stroke);
  }

  @override
  bool shouldRepaint(covariant _LeafIconPainter old) => old.color != color;
}
