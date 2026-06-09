/// Thrown when a scan must be retaken (blur, wrong subject, etc.).
class ScanValidationFailure implements Exception {
  ScanValidationFailure({
    required this.reason,
    required this.title,
    required this.message,
    this.metrics = const {},
  });

  /// `blur` | `wrong_subject` | `uncertain`
  final String reason;
  final String title;
  final String message;
  final Map<String, String> metrics;

  @override
  String toString() => message;
}

class ScanImageMetrics {
  ScanImageMetrics({
    required this.sharpness,
    required this.greenFruitRatio,
    required this.brightness,
  });

  final double sharpness;
  final double greenFruitRatio;
  final double brightness;
}
