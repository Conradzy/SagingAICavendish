import 'dart:ui' show Color;

/// Output from on-device TFLite inference.
class ScanInferenceResult {
  ScanInferenceResult({
    required this.mode,
    required this.labelKey,
    required this.displayName,
    required this.confidence,
    required this.allScores,
    this.wrongModeHint,
  });

  final String mode;
  final String labelKey;
  final String displayName;
  final double confidence;
  final Map<String, double> allScores;
  final String? wrongModeHint;

  bool get isDiseaseKind => mode == 'leaf' || mode == 'fruit';
  bool get isRipenessKind => mode == 'ripeness';
}

class DiseaseResultView {
  DiseaseResultView({
    required this.name,
    required this.conf,
    required this.severity,
    required this.part,
    required this.rec,
    required this.accent,
    this.grade,
  });

  final String name;
  final double conf;
  final String severity;
  final String part;
  final String rec;
  final Color accent;
  final String? grade;
}

class RipenessResultView {
  RipenessResultView({
    required this.stage,
    required this.label,
    required this.conf,
    required this.severity,
    required this.rec,
    required this.accent,
  });

  final String stage;
  final String label;
  final double conf;
  final String severity;
  final String rec;
  final Color accent;
}
