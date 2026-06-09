import 'dart:ui' show Color;

class ScanHistoryItem {
  ScanHistoryItem({
    this.id,
    required this.kind,
    required this.label,
    required this.confidence,
    required this.severity,
    required this.stage,
    required this.when,
    required this.accent,
    this.scanMode,
    this.imageUrl,
    this.localImagePath,
    this.imageStoragePath,
    this.createdAt,
  });

  final String? id;
  /// `disease` or `ripeness`
  final String kind;
  final String label;
  final double confidence;
  final String severity;
  /// Ripeness stage key or `leaf` / `fruit` for disease scans.
  final String stage;
  final String when;
  final int accent;
  /// Capture mode: `leaf`, `fruit`, or `ripeness`.
  final String? scanMode;
  final String? imageUrl;
  final String? localImagePath;
  final String? imageStoragePath;
  final DateTime? createdAt;

  Color get accentColor => Color(accent);

  String get captureMode => scanMode ?? (kind == 'ripeness' ? 'ripeness' : stage);

  bool get hasImage =>
      (imageUrl != null && imageUrl!.isNotEmpty) ||
      (localImagePath != null && localImagePath!.isNotEmpty);
}

class UserProfile {
  UserProfile({
    required this.first,
    required this.last,
    required this.email,
    this.phone = '',
    this.photoUrl,
  });

  String first;
  String last;
  String email;
  String phone;
  String? photoUrl;

  bool get hasPhoto => photoUrl != null && photoUrl!.trim().isNotEmpty;

  /// Safe avatar initials — never indexes an empty string.
  String get initials {
    final f = first.trim();
    final l = last.trim();
    if (f.isEmpty && l.isEmpty) {
      final mail = email.trim();
      if (mail.contains('@')) return mail[0].toUpperCase();
      return '?';
    }
    final a = f.isNotEmpty ? f[0].toUpperCase() : '';
    final b = l.isNotEmpty ? l[0].toUpperCase() : '';
    return '$a$b';
  }

  /// Short name for greetings (e.g. "Conrad.").
  String get displayFirst {
    final f = first.trim();
    if (f.isNotEmpty) return '$f.';
    final mail = email.trim();
    if (mail.contains('@')) return '${mail.split('@').first}.';
    return 'there';
  }
}

class AppSettings {
  AppSettings({
    this.offline = true,
    this.autosave = true,
    this.strict = false,
    this.push = true,
    this.email = false,
  });

  bool offline;
  bool autosave;
  bool strict;
  bool push;
  bool email;
}
