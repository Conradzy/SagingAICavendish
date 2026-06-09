// ignore_for_file: avoid_print

import 'dart:io';

import 'package:image/image.dart' as img;

/// Scales the launcher icon down slightly and centers it on the same canvas.
void main() {
  const path = 'assets/images/saging_app_icon.png';
  /// Fraction of canvas used by the icon (lower = more zoomed out).
  const scale = 0.85;

  final file = File(path);
  if (!file.existsSync()) {
    stderr.writeln('Missing $path');
    exit(1);
  }

  final src = img.decodeImage(file.readAsBytesSync())!;
  final size = src.width;
  final target = (size * scale).round();
  final resized = img.copyResize(
    src,
    width: target,
    height: target,
    interpolation: img.Interpolation.linear,
  );

  final out = img.Image(width: size, height: size);
  img.fill(out, color: src.getPixel(0, 0));
  img.compositeImage(out, resized, dstX: (size - target) ~/ 2, dstY: (size - target) ~/ 2);

  file.writeAsBytesSync(img.encodePng(out));
  print('Zoomed out launcher icon to ${(scale * 100).round()}% ($path)');
}
