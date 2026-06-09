// Firebase options for bananacavendishproject (Android).
// Generated from google-services.json — run `flutterfire configure` to refresh.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError('Firebase is configured for Android only.');
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      default:
        throw UnsupportedError('Firebase is configured for Android only.');
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyD8SEj9cIe1pGI-WriJXx-Xl9uW9piZaes',
    appId: '1:657565005578:android:344f9f8bba9309f8352cf3',
    messagingSenderId: '657565005578',
    projectId: 'bananacavendish-43fbd',
    storageBucket: 'bananacavendish-43fbd.firebasestorage.app',
  );
}
