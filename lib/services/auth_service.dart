import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../core/models.dart';
import 'user_repository.dart';

class AuthService extends ChangeNotifier {
  AuthService({FirebaseAuth? auth, UserRepository? users, GoogleSignIn? googleSignIn})
      : _auth = auth ?? FirebaseAuth.instance,
        _users = users ?? UserRepository(),
        _googleSignIn = googleSignIn ??
            GoogleSignIn(serverClientId: _googleWebClientId);

  static const _googleWebClientId =
      '657565005578-qtlkmumnhb7nph6i8resrrdd6kna6vl5.apps.googleusercontent.com';

  final FirebaseAuth _auth;
  final UserRepository _users;
  final GoogleSignIn _googleSignIn;

  bool loading = false;
  String? errorMessage;

  User? get firebaseUser => _auth.currentUser;

  bool get isLoggedIn => firebaseUser != null;

  bool get isEmailVerified => firebaseUser?.emailVerified ?? false;

  String? get currentUid => firebaseUser?.uid;

  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    String phone = '',
    required bool termsAccepted,
  }) async {
    _setLoading(true);
    try {
      final cred = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) throw FirebaseAuthException(code: 'user-not-found');

      await user.updateDisplayName('${firstName.trim()} ${lastName.trim()}'.trim());
      // Send verification first — must not depend on Firestore rules.
      await user.sendEmailVerification();
      try {
        await _users.createUser(
          uid: user.uid,
          firstName: firstName,
          lastName: lastName,
          email: email,
          phone: phone,
          termsAccepted: termsAccepted,
        );
        errorMessage = null;
      } on FirebaseException catch (e) {
        if (e.code == 'permission-denied') {
          errorMessage =
              'Verification email sent. Publish Firestore rules (firestore.rules in this project), then log in.';
          return;
        }
        rethrow;
      }
    } on FirebaseAuthException catch (e) {
      errorMessage = _mapAuthError(e);
      rethrow;
    } on FirebaseException catch (e) {
      errorMessage = _mapFirestoreError(e);
      rethrow;
    } catch (e) {
      errorMessage = 'Registration failed: $e';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<UserProfile> login({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) throw FirebaseAuthException(code: 'user-not-found');

      await user.reload();
      final refreshed = _auth.currentUser;
      if (refreshed == null) throw FirebaseAuthException(code: 'user-not-found');

      if (!refreshed.emailVerified) {
        await refreshed.sendEmailVerification();
        await _tryEnsureFirestoreProfile(
          uid: refreshed.uid,
          email: refreshed.email ?? email,
          displayName: refreshed.displayName,
          emailVerified: false,
        );
        errorMessage = null;
        throw FirebaseAuthException(code: 'email-not-verified');
      }

      final profile = await _tryEnsureFirestoreProfile(
        uid: refreshed.uid,
        email: refreshed.email ?? email,
        displayName: refreshed.displayName,
        emailVerified: refreshed.emailVerified,
      );
      errorMessage = null;
      return profile;
    } on FirebaseAuthException catch (e) {
      if (e.code != 'email-not-verified') {
        errorMessage = _mapAuthError(e);
      }
      rethrow;
    } on FirebaseException catch (e) {
      errorMessage = _mapFirestoreError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Signs in an existing account and sends a fresh verification email.
  Future<void> signInAndResendVerification({
    required String email,
    required String password,
  }) async {
    _setLoading(true);
    try {
      final cred = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password,
      );
      final user = cred.user;
      if (user == null) throw FirebaseAuthException(code: 'user-not-found');

      await user.reload();
      final refreshed = _auth.currentUser;
      if (refreshed == null) throw FirebaseAuthException(code: 'user-not-found');

      if (refreshed.emailVerified) {
        errorMessage = 'This email is already verified. Use Log in instead.';
        throw FirebaseAuthException(code: 'email-already-verified');
      }

      await refreshed.sendEmailVerification();
      await _tryEnsureFirestoreProfile(
        uid: refreshed.uid,
        email: refreshed.email ?? email,
        displayName: refreshed.displayName,
        emailVerified: false,
      );
      errorMessage = null;
    } on FirebaseAuthException catch (e) {
      if (e.code == 'wrong-password' || e.code == 'invalid-credential') {
        errorMessage =
            'Account exists but the password is incorrect. Tap Forgot password on the login screen.';
      } else if (e.code != 'email-already-verified') {
        errorMessage = _mapAuthError(e);
      }
      rethrow;
    } on FirebaseException catch (e) {
      errorMessage = _mapFirestoreError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendVerificationEmail() async {
    final user = firebaseUser;
    if (user == null) return;
    _setLoading(true);
    try {
      await user.sendEmailVerification();
      errorMessage = null;
    } on FirebaseAuthException catch (e) {
      errorMessage = _mapAuthError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Reloads Auth user; returns true if email is now verified.
  Future<bool> refreshEmailVerified() async {
    final user = firebaseUser;
    if (user == null) return false;
    _setLoading(true);
    try {
      await user.reload();
      final refreshed = _auth.currentUser;
      if (refreshed?.emailVerified == true) {
        await _tryEnsureFirestoreProfile(
          uid: refreshed!.uid,
          email: refreshed.email ?? '',
          displayName: refreshed.displayName,
          emailVerified: true,
        );
        errorMessage = null;
        return true;
      }
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    _setLoading(true);
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
      errorMessage = null;
    } on FirebaseAuthException catch (e) {
      errorMessage = _mapAuthError(e);
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<UserProfile> signInWithGoogle() async {
    _setLoading(true);
    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(code: 'sign-in-cancelled');
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final cred = await _auth.signInWithCredential(credential);
      final user = cred.user;
      if (user == null) throw FirebaseAuthException(code: 'user-not-found');

      final photoUrl = _pickPhotoUrl(
        googleUser.photoUrl,
        user.photoURL,
      );
      if (photoUrl != null && user.photoURL != photoUrl) {
        await user.updatePhotoURL(photoUrl);
      }

      final profile = await _tryEnsureFirestoreProfile(
        uid: user.uid,
        email: user.email ?? googleUser.email,
        displayName: user.displayName ?? googleUser.displayName,
        emailVerified: true,
        photoUrl: photoUrl,
      );
      errorMessage = null;
      return profile;
    } on FirebaseAuthException catch (e) {
      if (e.code != 'sign-in-cancelled') {
        errorMessage = _mapAuthError(e);
      }
      rethrow;
    } on FirebaseException catch (e) {
      errorMessage = _mapFirestoreError(e);
      rethrow;
    } on PlatformException catch (e) {
      errorMessage = _mapGoogleSignInError(e);
      rethrow;
    } catch (e) {
      errorMessage = 'Google sign-in failed: $e';
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    await Future.wait([_auth.signOut(), _googleSignIn.signOut()]);
    errorMessage = null;
    notifyListeners();
  }

  Future<UserProfile?> loadCurrentProfile() async {
    final uid = currentUid;
    if (uid == null) return null;
    return _users.fetchProfile(uid);
  }

  /// Merges Firestore profile with Firebase Auth display name / email.
  Future<UserProfile> resolveCurrentProfile() async {
    final refreshed = firebaseUser;
    if (refreshed == null) {
      throw FirebaseAuthException(code: 'user-not-found');
    }

    final stored = await loadCurrentProfile();
    final (fromNameFirst, fromNameLast) = _splitDisplayName(refreshed.displayName ?? '');
    final email = stored?.email.isNotEmpty == true
        ? stored!.email
        : (refreshed.email ?? '');

    final photoUrl = _pickPhotoUrl(
      stored?.photoUrl,
      refreshed.photoURL,
    );

    return UserProfile(
      first: stored?.first.trim().isNotEmpty == true ? stored!.first : fromNameFirst,
      last: stored?.last.trim().isNotEmpty == true ? stored!.last : fromNameLast,
      email: email,
      phone: stored?.phone ?? '',
      photoUrl: photoUrl,
    );
  }

  String? _pickPhotoUrl(String? a, String? b) {
    final first = a?.trim();
    if (first != null && first.isNotEmpty) return first;
    final second = b?.trim();
    if (second != null && second.isNotEmpty) return second;
    return null;
  }

  void clearError() {
    errorMessage = null;
    notifyListeners();
  }

  void _setLoading(bool value) {
    loading = value;
    notifyListeners();
  }

  String _mapAuthError(FirebaseAuthException e) {
    final msg = e.message ?? '';
    if (msg.contains('CONFIGURATION_NOT_FOUND') || e.code == 'configuration-not-found') {
      return 'Email sign-in is not enabled in Firebase. Open Firebase Console → Authentication → Sign-in method → enable Email/Password, then try again.';
    }

    switch (e.code) {
      case 'email-already-in-use':
        return 'An account with this email already exists.';
      case 'invalid-email':
        return 'Please enter a valid email address.';
      case 'weak-password':
        return 'Password must be at least 6 characters.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential':
        return 'Incorrect email or password.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many attempts. Please try again later.';
      case 'email-not-verified':
        return msg.isNotEmpty ? msg : 'Please verify your email first.';
      case 'sign-in-cancelled':
        return 'Sign in cancelled.';
      case 'account-exists-with-different-credential':
        return 'An account already exists with this email using a different sign-in method.';
      case 'internal-error':
        return msg.contains('CONFIGURATION_NOT_FOUND')
            ? 'Email sign-in is not enabled in Firebase. Enable Email/Password under Authentication → Sign-in method.'
            : (msg.isNotEmpty ? msg : 'Something went wrong. Please try again.');
      default:
        return msg.isNotEmpty ? msg : 'Something went wrong. Please try again.';
    }
  }

  /// Firestore profile when rules allow; otherwise falls back to Auth display data.
  Future<UserProfile> _tryEnsureFirestoreProfile({
    required String uid,
    required String email,
    String? displayName,
    required bool emailVerified,
    String? photoUrl,
  }) async {
    try {
      return await _ensureFirestoreProfile(
        uid: uid,
        email: email,
        displayName: displayName,
        emailVerified: emailVerified,
        photoUrl: photoUrl,
      );
    } on FirebaseException catch (e) {
      if (e.code != 'permission-denied') rethrow;
      final (first, last) = _splitDisplayName(displayName ?? '');
      return UserProfile(first: first, last: last, email: email, photoUrl: photoUrl);
    }
  }

  /// Creates the Firestore profile if Auth exists but `users/{uid}` was never saved.
  Future<UserProfile> _ensureFirestoreProfile({
    required String uid,
    required String email,
    String? displayName,
    required bool emailVerified,
    String? photoUrl,
  }) async {
    var profile = await _users.fetchProfile(uid);
    if (profile != null) {
      if (emailVerified) await _users.setEmailVerified(uid, true);
      if (photoUrl != null && photoUrl.isNotEmpty) {
        await _users.setPhotoUrl(uid, photoUrl);
        profile = UserProfile(
          first: profile.first,
          last: profile.last,
          email: profile.email,
          phone: profile.phone,
          photoUrl: photoUrl,
        );
      }
      return profile;
    }

    final (first, last) = _splitDisplayName(displayName ?? '');
    await _users.createUser(
      uid: uid,
      firstName: first,
      lastName: last,
      email: email,
      termsAccepted: true,
      photoUrl: photoUrl,
    );
    if (emailVerified) await _users.setEmailVerified(uid, true);
    profile = await _users.fetchProfile(uid);
    return profile ??
        UserProfile(
          first: first,
          last: last,
          email: email,
          photoUrl: photoUrl,
        );
  }

  String _mapFirestoreError(FirebaseException e) {
    if (e.code == 'permission-denied') {
      return 'Firestore is locked. Replace rules with firestore.rules in this project (allow users/{uid}), then Publish.';
    }
    return e.message ?? 'Database error. Please try again.';
  }

  String _mapGoogleSignInError(PlatformException e) {
    final msg = e.message ?? '';
    if (e.code == 'sign_in_failed' && (msg.contains('10') || msg.contains('DEVELOPER_ERROR'))) {
      return 'Google Sign-In needs your debug SHA-1 in Firebase. Project settings → Your apps → add fingerprint, Save, then download a new google-services.json.';
    }
    return msg.isNotEmpty ? msg : 'Google sign-in failed.';
  }

  (String, String) _splitDisplayName(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return ('', '');
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) return (parts.first, '');
    return (parts.first, parts.sublist(1).join(' '));
  }
}
