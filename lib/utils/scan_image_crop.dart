import 'dart:io';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' show Size;

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../core/scan_constants.dart';

/// Saves a user-cropped square image (from the in-app crop editor).
Future<String> saveScanCropBytes(Uint8List bytes) async {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw StateError('Could not read cropped image');
  }
  return _encodeScanImage(decoded);
}

/// Crops to the scan square region — matches the on-screen guide, no extra zoom.
///
/// When [viewportSize] is set (camera capture), maps the overlay square through the
/// same [BoxFit.cover] layout as the live preview. Gallery uploads use a centered
/// [kScanFrameFraction] square only.
Future<String> prepareScanImage(
  String sourcePath, {
  Size? viewportSize,
  double frameFraction = kScanFrameFraction,
}) async {
  final bytes = await File(sourcePath).readAsBytes();
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw StateError('Could not read image');
  }

  final cropped = viewportSize != null
      ? _cropScanFrameFromViewport(decoded, viewportSize, frameFraction)
      : _cropCenterSquare(decoded, frameFraction);

  return _encodeScanImage(cropped);
}

Future<String> _encodeScanImage(img.Image image) async {
  final longest = math.max(image.width, image.height);
  final toSave = longest > kScanCropMaxPixels
      ? img.copyResize(
          image,
          width: image.width > image.height ? kScanCropMaxPixels : null,
          height: image.height >= image.width ? kScanCropMaxPixels : null,
          interpolation: img.Interpolation.average,
        )
      : image;

  final dir = await getTemporaryDirectory();
  final out = File('${dir.path}/scan_${DateTime.now().millisecondsSinceEpoch}.jpg');
  await out.writeAsBytes(img.encodeJpg(toSave, quality: 95));
  return out.path;
}

/// Maps the UI scan square through BoxFit.cover (same as [ScanCameraView]).
img.Image _cropScanFrameFromViewport(
  img.Image image,
  Size viewportSize,
  double frameFraction,
) {
  final vw = viewportSize.width;
  final vh = viewportSize.height;
  final iw = image.width.toDouble();
  final ih = image.height.toDouble();

  final scale = math.max(vw / iw, vh / ih);
  final dispW = iw * scale;
  final dispH = ih * scale;
  final offX = (vw - dispW) / 2;
  final offY = (vh - dispH) / 2;

  final frameSide = math.min(vw, vh) * frameFraction;
  final sqLeft = (vw - frameSide) / 2;
  final sqTop = (vh - frameSide) / 2;

  var cropX = ((sqLeft - offX) / scale).round();
  var cropY = ((sqTop - offY) / scale).round();
  var cropSide = (frameSide / scale).round();

  cropSide = math.min(cropSide, math.min(image.width, image.height));
  cropX = cropX.clamp(0, image.width - cropSide);
  cropY = cropY.clamp(0, image.height - cropSide);

  return img.copyCrop(image, x: cropX, y: cropY, width: cropSide, height: cropSide);
}

img.Image _cropCenterSquare(img.Image image, double frameFraction) {
  final side = (math.min(image.width, image.height) * frameFraction).round();
  final x = (image.width - side) ~/ 2;
  final y = (image.height - side) ~/ 2;
  return img.copyCrop(image, x: x, y: y, width: side, height: side);
}
