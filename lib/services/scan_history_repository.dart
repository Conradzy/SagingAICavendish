import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/models.dart';
import '../utils/scan_time_format.dart';
import 'scan_image_storage.dart';

/// Firestore: `users/{uid}/scans/{scanId}`
///
/// Fields: kind, scanMode, label, confidence, severity, stage, accent,
/// imageUrl, imageStoragePath, createdAt
class ScanHistoryRepository {
  ScanHistoryRepository({
    FirebaseFirestore? firestore,
    ScanImageStorage? imageStorage,
  })  : _db = firestore ?? FirebaseFirestore.instance,
        _imageStorage = imageStorage ?? ScanImageStorage();

  final FirebaseFirestore _db;
  final ScanImageStorage _imageStorage;

  CollectionReference<Map<String, dynamic>> _scans(String uid) =>
      _db.collection('users').doc(uid).collection('scans');

  Future<List<ScanHistoryItem>> fetchHistory(String uid, {int limit = 50}) async {
    final snap = await _scans(uid).get();
    final items = snap.docs.map(_fromDoc).toList();
    items.sort((a, b) {
      final at = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final bt = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bt.compareTo(at);
    });
    return items.take(limit).toList();
  }

  Future<ScanHistoryItem> addScan(
    String uid,
    ScanHistoryItem item, {
    String? localImagePath,
  }) async {
    final docRef = _scans(uid).doc();
    String? imageUrl;
    String? imageStoragePath;

    if (localImagePath != null && File(localImagePath).existsSync()) {
      try {
        final uploaded = await _imageStorage.uploadScanImage(
          uid: uid,
          scanId: docRef.id,
          localPath: localImagePath,
        );
        imageUrl = uploaded.downloadUrl;
        imageStoragePath = uploaded.storagePath;
      } catch (e) {
        assert(() {
          // ignore: avoid_print
          print('Scan image upload failed: $e');
          return true;
        }());
      }
    }

    final data = <String, dynamic>{
      'kind': item.kind,
      'scanMode': item.scanMode ?? item.captureMode,
      'label': item.label,
      'confidence': item.confidence,
      'severity': item.severity,
      'stage': item.stage,
      'accent': item.accent,
      'createdAt': FieldValue.serverTimestamp(),
    };
    if (imageUrl != null) data['imageUrl'] = imageUrl;
    if (imageStoragePath != null) data['imageStoragePath'] = imageStoragePath;
    await docRef.set(data);

    return ScanHistoryItem(
      id: docRef.id,
      kind: item.kind,
      label: item.label,
      confidence: item.confidence,
      severity: item.severity,
      stage: item.stage,
      when: item.when,
      accent: item.accent,
      scanMode: item.scanMode ?? item.captureMode,
      imageUrl: imageUrl,
      localImagePath: localImagePath,
      imageStoragePath: imageStoragePath,
      createdAt: item.createdAt ?? DateTime.now(),
    );
  }

  Future<void> clearHistory(String uid) async {
    final snap = await _scans(uid).get();
    if (snap.docs.isEmpty) return;

    for (final doc in snap.docs) {
      final path = doc.data()['imageStoragePath'] as String?;
      if (path != null && path.isNotEmpty) {
        await _imageStorage.deleteScanImage(path);
      }
    }

    final batch = _db.batch();
    for (final doc in snap.docs) {
      batch.delete(doc.reference);
    }
    await batch.commit();
  }

  ScanHistoryItem _fromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data();
    final createdAt = (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();
    final kind = d['kind'] as String? ?? 'disease';
    final scanMode = d['scanMode'] as String?;
    return ScanHistoryItem(
      id: doc.id,
      kind: kind,
      label: d['label'] as String? ?? '',
      confidence: (d['confidence'] as num?)?.toDouble() ?? 0,
      severity: d['severity'] as String? ?? '',
      stage: d['stage'] as String? ?? 'leaf',
      when: formatScanWhen(createdAt),
      accent: (d['accent'] as num?)?.toInt() ?? 0xFF0EAD69,
      scanMode: scanMode,
      imageUrl: d['imageUrl'] as String?,
      imageStoragePath: d['imageStoragePath'] as String?,
      createdAt: createdAt,
    );
  }
}
