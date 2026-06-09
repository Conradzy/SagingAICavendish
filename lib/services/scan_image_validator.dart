import 'package:image/image.dart' as img;

import '../core/scan_models.dart';
import '../core/scan_validation.dart';

/// Quality and subject checks before accepting a scan result.
class ScanImageValidator {
  static const double minSharpness = 95;
  static const double fruitScarringReject = 0.12;
  static const double leafDiseaseOnFruitReject = 0.22;
  static const double minConfidence = 0.52;

  static ScanImageMetrics measure(img.Image image) {
    final sample = image.width > 320 || image.height > 320
        ? img.copyResize(image, width: 224, height: 224)
        : image;
    return ScanImageMetrics(
      sharpness: _laplacianVariance(sample),
      greenFruitRatio: _greenFruitRatio(sample),
      brightness: _meanBrightness(sample),
    );
  }

  static void validateBeforeAnalysis({
    required String mode,
    required img.Image image,
  }) {
    final m = measure(image);

    if (m.sharpness < minSharpness) {
      throw ScanValidationFailure(
        reason: 'blur',
        title: 'Photo is too blurry',
        message: 'The image is not sharp enough for analysis. Hold steady, tap to focus, and retake in good light.',
        metrics: {
          'Sharpness': 'Blurry',
          'Lighting': m.brightness < 0.28 ? 'Dim' : 'OK',
          'Tip': 'Hold still',
        },
      );
    }

    if (m.brightness < 0.18) {
      throw ScanValidationFailure(
        reason: 'blur',
        title: 'Photo is too dark',
        message: 'Move to brighter light or turn on the flash, then retake the photo.',
        metrics: {
          'Lighting': 'Dim',
          'Sharpness': m.sharpness < minSharpness ? 'Blurry' : 'OK',
          'Tip': 'More light',
        },
      );
    }
  }

  static void validateAfterAnalysis({
    required String mode,
    required ScanInferenceResult result,
    required img.Image image,
  }) {
    final m = measure(image);
    final scores = result.allScores;
    final global = _globalBest(scores);

    if (result.confidence / 100 < minConfidence) {
      throw ScanValidationFailure(
        reason: 'uncertain',
        title: 'Result not confident enough',
        message: 'The model is unsure about this photo. Retake with the subject filling the square frame.',
        metrics: {
          'Confidence': '${result.confidence.toStringAsFixed(0)}%',
          'Sharpness': m.sharpness < minSharpness ? 'Blurry' : 'OK',
          'Subject': 'Unclear',
        },
      );
    }

    if (mode == 'leaf') {
      _validateLeafScan(result, scores, global, m);
    } else if (mode == 'fruit') {
      _validateFruitScan(result, scores, global, m);
    } else if (mode == 'ripeness') {
      _validateRipenessScan(result, m);
    }
  }

  static void _validateLeafScan(
    ScanInferenceResult result,
    Map<String, double> scores,
    MapEntry<String, double> global,
    ScanImageMetrics m,
  ) {
    final fruitScore = scores['fruit_scarring'] ?? 0;

    if (global.key == 'fruit_scarring' && global.value >= fruitScarringReject) {
      throw _wrongSubject(
        'This looks like banana fruit',
        'Leaf disease scan needs a clear photo of a Cavendish banana leaf — not the fruit bunch.',
        m,
        subject: 'Fruit detected',
      );
    }

    if (fruitScore >= fruitScarringReject) {
      throw _wrongSubject(
        'Banana fruit detected',
        'You selected leaf disease detection, but the photo appears to show fruit. Use Fruit defect or Ripeness scan instead.',
        m,
        subject: 'Fruit detected',
      );
    }

    // Heuristic: smooth green peel (common on unripe bunches) misclassified as healthy leaf.
    final looksLikeFruit = m.greenFruitRatio >= 0.30 &&
        m.sharpness >= minSharpness &&
        result.labelKey == 'healthy' &&
        result.confidence >= 82;

    if (looksLikeFruit) {
      throw _wrongSubject(
        'Not a banana leaf',
        'This photo looks like Cavendish banana fruit, not a leaf. Switch to Fruit defect or Ripeness, or photograph a leaf instead.',
        m,
        subject: 'Fruit (not leaf)',
      );
    }
  }

  static void _validateFruitScan(
    ScanInferenceResult result,
    Map<String, double> scores,
    MapEntry<String, double> global,
    ScanImageMetrics m,
  ) {
    const leafDiseases = {'black_sigatoka', 'panama_wilt', 'anthracnose'};

    if (leafDiseases.contains(global.key) && global.value >= leafDiseaseOnFruitReject) {
      throw _wrongSubject(
        'This looks like a leaf',
        'Fruit defect scan needs a photo of the banana fruit surface — not a leaf.',
        m,
        subject: 'Leaf detected',
      );
    }

    if (leafDiseases.contains(result.labelKey) &&
        (scores[result.labelKey] ?? 0) >= leafDiseaseOnFruitReject) {
      throw _wrongSubject(
        'Leaf disease detected',
        'The photo appears to show leaf disease signs. Use Leaf disease scan mode instead.',
        m,
        subject: 'Leaf detected',
      );
    }

    if (m.greenFruitRatio < 0.06 && m.brightness > 0.2 && result.labelKey == 'healthy') {
      throw _wrongSubject(
        'Fruit not clearly visible',
        'Center a Cavendish banana fruit in the square frame so peel or defects are visible.',
        m,
        subject: 'No clear fruit',
      );
    }
  }

  static void _validateRipenessScan(ScanInferenceResult result, ScanImageMetrics m) {
    if (m.greenFruitRatio < 0.05 && result.labelKey != 'rotten') {
      throw _wrongSubject(
        'Banana fruit not detected',
        'Ripeness scan needs a clear photo of Cavendish banana fruit inside the square frame.',
        m,
        subject: 'Fruit unclear',
      );
    }
  }

  static ScanValidationFailure _wrongSubject(
    String title,
    String message,
    ScanImageMetrics m, {
    required String subject,
  }) {
    return ScanValidationFailure(
      reason: 'wrong_subject',
      title: title,
      message: message,
      metrics: {
        'Subject': subject,
        'Sharpness': m.sharpness < minSharpness ? 'Blurry' : 'Sharp',
        'Scan mode': 'Mismatch',
      },
    );
  }

  static MapEntry<String, double> _globalBest(Map<String, double> scores) {
    return scores.entries.reduce((a, b) => a.value >= b.value ? a : b);
  }

  static double _laplacianVariance(img.Image gray) {
    final w = gray.width;
    final h = gray.height;
    if (w < 3 || h < 3) return 0;

    var sum = 0.0;
    var sumSq = 0.0;
    var count = 0;

    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final c = _lum(gray.getPixel(x, y));
        final lap = -4 * c +
            _lum(gray.getPixel(x - 1, y)) +
            _lum(gray.getPixel(x + 1, y)) +
            _lum(gray.getPixel(x, y - 1)) +
            _lum(gray.getPixel(x, y + 1));
        sum += lap;
        sumSq += lap * lap;
        count++;
      }
    }

    if (count == 0) return 0;
    final mean = sum / count;
    return (sumSq / count) - (mean * mean);
  }

  static double _lum(img.Pixel p) => 0.299 * p.r + 0.587 * p.g + 0.114 * p.b;

  static double _greenFruitRatio(img.Image image) {
    var match = 0;
    final total = image.width * image.height;
    if (total == 0) return 0;

    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        final p = image.getPixel(x, y);
        final r = p.r.toInt();
        final g = p.g.toInt();
        final b = p.b.toInt();
        if (g > 75 && g > r * 1.08 && g > b * 1.05 && g < 230) {
          match++;
        }
      }
    }
    return match / total;
  }

  static double _meanBrightness(img.Image image) {
    var sum = 0.0;
    final total = image.width * image.height;
    if (total == 0) return 0;
    for (var y = 0; y < image.height; y++) {
      for (var x = 0; x < image.width; x++) {
        sum += _lum(image.getPixel(x, y)) / 255.0;
      }
    }
    return sum / total;
  }
}
