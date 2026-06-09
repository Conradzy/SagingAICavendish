import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/models.dart';

/// Firestore `users` collection — one document per Firebase Auth uid.
///
/// | Field           | Type      | Description                    |
/// |-----------------|-----------|--------------------------------|
/// | firstName       | string    | Given name                     |
/// | lastName        | string    | Family name                    |
/// | email           | string    | Login email (lowercase)        |
/// | phone           | string    | Optional phone                 |
/// | photoUrl        | string    | Profile image URL (e.g. Google)|
/// | emailVerified   | boolean   | Mirrors Auth emailVerified     |
/// | termsAccepted   | boolean   | Terms accepted at registration |
/// | createdAt       | timestamp | Account created                |
/// | updatedAt       | timestamp | Last profile update            |
class UserRepository {
  UserRepository({FirebaseFirestore? firestore}) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> get _users => _db.collection('users');

  Future<void> createUser({
    required String uid,
    required String firstName,
    required String lastName,
    required String email,
    String phone = '',
    required bool termsAccepted,
    String? photoUrl,
  }) async {
    final now = FieldValue.serverTimestamp();
    await _users.doc(uid).set({
      'firstName': firstName.trim(),
      'lastName': lastName.trim(),
      'email': email.trim().toLowerCase(),
      'phone': phone.trim(),
      if (photoUrl != null && photoUrl.trim().isNotEmpty) 'photoUrl': photoUrl.trim(),
      'emailVerified': false,
      'termsAccepted': termsAccepted,
      'createdAt': now,
      'updatedAt': now,
    });
  }

  Future<UserProfile?> fetchProfile(String uid) async {
    final snap = await _users.doc(uid).get();
    if (!snap.exists || snap.data() == null) return null;
    final d = snap.data()!;
    return UserProfile(
      first: d['firstName'] as String? ?? '',
      last: d['lastName'] as String? ?? '',
      email: d['email'] as String? ?? '',
      phone: d['phone'] as String? ?? '',
      photoUrl: d['photoUrl'] as String?,
    );
  }

  Future<void> setPhotoUrl(String uid, String photoUrl) async {
    final url = photoUrl.trim();
    if (url.isEmpty) return;
    await _users.doc(uid).set({
      'photoUrl': url,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> setEmailVerified(String uid, bool verified) async {
    await _users.doc(uid).set({
      'emailVerified': verified,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> updateProfile(String uid, UserProfile profile) async {
    await _users.doc(uid).update({
      'firstName': profile.first.trim(),
      'lastName': profile.last.trim(),
      'email': profile.email.trim().toLowerCase(),
      'phone': profile.phone.trim(),
      if (profile.photoUrl != null && profile.photoUrl!.trim().isNotEmpty)
        'photoUrl': profile.photoUrl!.trim(),
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
