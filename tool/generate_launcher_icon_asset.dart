// ignore_for_file: avoid_print

import 'dart:io';
import 'dart:math' as math;

import 'package:image/image.dart' as img;

/// Launcher icon matching splash: gradPrimary + glass squircle + BananaIcon paths.
void main() {
  const size = 1024;
  final out = img.Image(width: size, height: size);

  const yellow = 0xFFFFD166;
  const green = 0xFF2ECC71;

  for (var y = 0; y < size; y++) {
    for (var x = 0; x < size; x++) {
      final t = ((x / size) + (y / size)) / 2;
      final rgb = _lerpRgb(yellow, green, t);
      out.setPixelRgb(x, y, rgb[0], rgb[1], rgb[2]);
    }
  }

  _drawLeafWatermark(out, size * 0.72, -size * 0.08, size * 0.55, 0.10);
  _drawLeafWatermark(out, -size * 0.12, size * 0.78, size * 0.5, 0.10);

  const cx = size ~/ 2;
  const cy = size ~/ 2;
  const ring = 760;
  const glass = 640;
  final ringRad = (ring * 0.33).round();
  final glassRad = (glass * 0.30).round();

  _drawRoundedRectBorder(
    out,
    cx - ring ~/ 2,
    cy - ring ~/ 2,
    ring,
    ring,
    ringRad,
    red: 255,
    green: 255,
    blue: 255,
    alpha: 115,
    stroke: (ring * 0.014).round().clamp(8, 14),
  );

  _drawRoundedRectFill(
    out,
    cx - glass ~/ 2,
    cy - glass ~/ 2,
    glass,
    glass,
    glassRad,
    red: 255,
    green: 255,
    blue: 255,
    alpha: 71,
  );
  _drawRoundedRectBorder(
    out,
    cx - glass ~/ 2,
    cy - glass ~/ 2,
    glass,
    glass,
    glassRad,
    red: 255,
    green: 255,
    blue: 255,
    alpha: 115,
    stroke: (glass * 0.016).round().clamp(8, 12),
  );

  _drawBananaIcon(out, cx: cx, cy: cy + 20, scale: 9.2);

  final path = 'assets/images/saging_app_icon.png';
  File(path).writeAsBytesSync(img.encodePng(out));
  print('Wrote $path (${size}x$size)');
}

List<int> _lerpRgb(int a, int b, double t) {
  final ar = (a >> 16) & 0xff, ag = (a >> 8) & 0xff, ab = a & 0xff;
  final br = (b >> 16) & 0xff, bg = (b >> 8) & 0xff, bb = b & 0xff;
  return [
    (ar + (br - ar) * t).round(),
    (ag + (bg - ag) * t).round(),
    (ab + (bb - ab) * t).round(),
  ];
}

void _drawLeafWatermark(img.Image c, double ox, double oy, double s, double opacity) {
  for (var y = 0; y < c.height; y++) {
    for (var x = 0; x < c.width; x++) {
      final nx = (x - ox) / s;
      final ny = (y - oy) / s;
      if (nx < 0 || nx > 1 || ny < 0 || ny > 1) continue;
      if (nx * 0.8 + ny * 0.5 < 0.35 || nx > 0.95) continue;
      final p = c.getPixel(x, y);
      final blend = opacity;
      c.setPixelRgb(
        x,
        y,
        (p.r * (1 - blend) + 255 * blend).round(),
        (p.g * (1 - blend) + 255 * blend).round(),
        (p.b * (1 - blend) + 255 * blend).round(),
      );
    }
  }
}

void _drawRoundedRectFill(
  img.Image c,
  int x,
  int y,
  int w,
  int h,
  int rad, {
  required int red,
  required int green,
  required int blue,
  required int alpha,
}) {
  for (var py = y; py < y + h; py++) {
    for (var px = x; px < x + w; px++) {
      if (px < 0 || py < 0 || px >= c.width || py >= c.height) continue;
      if (_insideRoundedRect(px, py, x, y, w, h, rad)) {
        _blendPixel(c, px, py, red, green, blue, alpha / 255);
      }
    }
  }
}

void _drawRoundedRectBorder(
  img.Image c,
  int x,
  int y,
  int w,
  int h,
  int rad, {
  required int red,
  required int green,
  required int blue,
  required int alpha,
  required int stroke,
}) {
  for (var py = y - stroke; py < y + h + stroke; py++) {
    for (var px = x - stroke; px < x + w + stroke; px++) {
      if (px < 0 || py < 0 || px >= c.width || py >= c.height) continue;
      final outer = _insideRoundedRect(px, py, x - stroke, y - stroke, w + stroke * 2, h + stroke * 2, rad + stroke);
      final inner = _insideRoundedRect(px, py, x + stroke, y + stroke, w - stroke * 2, h - stroke * 2, (rad - stroke).clamp(0, rad));
      if (outer && !inner) _blendPixel(c, px, py, red, green, blue, alpha / 255);
    }
  }
}

bool _insideRoundedRect(int px, int py, int x, int y, int w, int h, int r) {
  if (px < x || py < y || px >= x + w || py >= y + h) return false;
  if (px < x + r && py < y + r) return _dist(px, py, x + r, y + r) <= r;
  if (px >= x + w - r && py < y + r) return _dist(px, py, x + w - r - 1, y + r) <= r;
  if (px < x + r && py >= y + h - r) return _dist(px, py, x + r, y + h - r - 1) <= r;
  if (px >= x + w - r && py >= y + h - r) return _dist(px, py, x + w - r - 1, y + h - r - 1) <= r;
  return true;
}

double _dist(int x1, int y1, int x2, int y2) => math.sqrt(math.pow(x1 - x2, 2) + math.pow(y1 - y2, 2));

void _blendPixel(img.Image c, int x, int y, int r, int g, int b, double a) {
  final p = c.getPixel(x, y);
  c.setPixelRgb(
    x,
    y,
    (p.r * (1 - a) + r * a).round(),
    (p.g * (1 - a) + g * a).round(),
    (p.b * (1 - a) + b * a).round(),
  );
}

void _drawBananaIcon(img.Image c, {required int cx, required int cy, required double scale}) {
  const cream = 0xFFFFF8E7;
  const dark = 0xFF14532D;
  const stem = 0xFF3B2A1A;

  void plot(double x, double y, int color, {bool stroke = false}) {
    final px = (cx + (x - 16) * scale).round();
    final py = (cy + (y - 16) * scale).round();
    for (var dy = -2; dy <= 2; dy++) {
      for (var dx = -2; dx <= 2; dx++) {
        final tx = px + dx, ty = py + dy;
        if (tx < 0 || ty < 0 || tx >= c.width || ty >= c.height) continue;
        if (stroke) {
          c.setPixelRgb(tx, ty, (dark >> 16) & 0xff, (dark >> 8) & 0xff, dark & 0xff);
        } else if (color == stem) {
          c.setPixelRgb(tx, ty, (stem >> 16) & 0xff, (stem >> 8) & 0xff, stem & 0xff);
        } else {
          c.setPixelRgb(tx, ty, (cream >> 16) & 0xff, (cream >> 8) & 0xff, cream & 0xff);
        }
      }
    }
  }

  void fillPath(List<List<double>> pts) {
    final minX = pts.map((p) => p[0]).reduce(math.min);
    final maxX = pts.map((p) => p[0]).reduce(math.max);
    final minY = pts.map((p) => p[1]).reduce(math.min);
    final maxY = pts.map((p) => p[1]).reduce(math.max);
    for (var sy = minY; sy <= maxY; sy += 0.12) {
      for (var sx = minX; sx <= maxX; sx += 0.12) {
        if (_pointInPoly(sx, sy, pts)) plot(sx, sy, cream);
      }
    }
  }

  final banana1 = _samplePath([
    [5, 18], [5, 24], [10, 27], [16, 27], [23, 27], [28, 22], [28, 16], [27, 13.5], [26.5, 18], [22, 23], [16, 23.5], [10, 24], [3, 18], [5, 18],
  ]);
  final banana2 = _samplePath([
    [4, 17], [5.5, 21], [14.5, 18.8], [18.7, 11], [17.5, 7.8], [8.5, 16.5], [3.5, 16], [4, 17],
  ]);

  fillPath(banana1);
  fillPath(banana2);
  for (final p in [...banana1, ...banana2]) {
    plot(p[0], p[1], dark, stroke: true);
  }
  plot(17.5, 8.2, stem);
  plot(20.2, 6.7, stem);
  plot(21.2, 7.5, stem);
}

List<List<double>> _samplePath(List<List<double>> anchors) {
  final out = <List<double>>[];
  for (var i = 0; i < anchors.length - 1; i++) {
    final a = anchors[i];
    final b = anchors[i + 1];
    for (var t = 0.0; t <= 1; t += 0.06) {
      out.add([a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t]);
    }
  }
  return out;
}

bool _pointInPoly(double x, double y, List<List<double>> poly) {
  var inside = false;
  for (var i = 0, j = poly.length - 1; i < poly.length; j = i++) {
    final xi = poly[i][0], yi = poly[i][1];
    final xj = poly[j][0], yj = poly[j][1];
    if ((yi > y) != (yj > y) && x < (xj - xi) * (y - yi) / (yj - yi) + xi) {
      inside = !inside;
    }
  }
  return inside;
}
