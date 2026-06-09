import 'dart:io';

import 'package:firebase_storage/firebase_storage.dart';

/// Firebase Storage: `users/{uid}/scans/{scanId}/scan.jpg`
class ScanImageStorage {
  ScanImageStorage({FirebaseStorage? storage}) : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  Reference _ref(String uid, String scanId) =>
      _storage.ref().child('users').child(uid).child('scans').child(scanId).child('scan.jpg');

  Future<({String downloadUrl, String storagePath})> uploadScanImage({
    required String uid,
    required String scanId,
    required String localPath,
  }) async {
    final file = File(localPath);
    if (!await file.exists()) {
      throw StateError('Scan image file not found: $localPath');
    }
    final ref = _ref(uid, scanId);
    await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
    final url = await ref.getDownloadURL();
    return (downloadUrl: url, storagePath: ref.fullPath);
  }

  Future<void> deleteScanImage(String storagePath) async {
    if (storagePath.isEmpty) return;
    try {
      await _storage.ref(storagePath).delete();
    } on FirebaseException catch (e) {
      if (e.code != 'object-not-found') rethrow;
    }
  }
}
