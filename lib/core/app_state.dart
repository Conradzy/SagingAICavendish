import 'package:flutter/foundation.dart';

import '../services/scan_history_repository.dart';
import 'models.dart';
import 'scan_models.dart';

class AppState extends ChangeNotifier {
  AppState({ScanHistoryRepository? historyRepository})
      : _historyRepository = historyRepository ?? ScanHistoryRepository();

  final ScanHistoryRepository _historyRepository;
  String? _uid;

  String screen = 'splash';
  Map<String, dynamic> params = {};
  String tab = 'home';

  UserProfile user = UserProfile(
    first: '',
    last: '',
    email: '',
  );

  AppSettings settings = AppSettings();

  ScanInferenceResult? lastScan;
  String? lastScanImagePath;

  /// Per-account scan history (loaded from Firestore).
  List<ScanHistoryItem> history = [];

  bool historyLoading = false;

  void go(String id, [Map<String, dynamic>? p]) {
    screen = id;
    params = p ?? {};
    if (id == 'dashboard') tab = 'home';
    if (id == 'history') tab = 'history';
    if (id == 'profile' || id == 'edit-profile' || id == 'settings') {
      tab = 'profile';
    }
    if (id == 'scan-mode' || id == 'capture' || id == 'analyzing') {
      tab = 'scan';
    }
    notifyListeners();
  }

  void onTab(String t) {
    tab = t;
    switch (t) {
      case 'home':
        go('dashboard');
      case 'history':
        go('history');
      case 'profile':
        go('profile');
      case 'scan':
        go('scan-mode', {'preset': 'leaf'});
    }
  }

  /// Attach signed-in user and load their scan history from Firestore.
  Future<void> bindUser(String? uid) async {
    _uid = uid;
    if (uid == null) {
      history = [];
      historyLoading = false;
      notifyListeners();
      return;
    }

    historyLoading = true;
    notifyListeners();
    try {
      history = await _historyRepository.fetchHistory(uid);
    } catch (e) {
      debugPrint('Failed to load scan history: $e');
      history = [];
    } finally {
      historyLoading = false;
      notifyListeners();
    }
  }

  /// Clears local session data on sign-out.
  void clearUserSession() {
    _uid = null;
    history = [];
    historyLoading = false;
    lastScan = null;
    lastScanImagePath = null;
    notifyListeners();
  }

  Future<void> addHistory(ScanHistoryItem item, {String? imagePath}) async {
    final withTime = ScanHistoryItem(
      id: item.id,
      kind: item.kind,
      label: item.label,
      confidence: item.confidence,
      severity: item.severity,
      stage: item.stage,
      when: item.when,
      accent: item.accent,
      scanMode: item.scanMode,
      imageUrl: item.imageUrl,
      localImagePath: imagePath ?? item.localImagePath,
      imageStoragePath: item.imageStoragePath,
      createdAt: item.createdAt ?? DateTime.now(),
    );

    history = [withTime, ...history].take(50).toList();
    notifyListeners();

    if (_uid == null || !settings.autosave) return;

    try {
      final saved = await _historyRepository.addScan(
        _uid!,
        withTime,
        localImagePath: imagePath,
      );
      history = [
        saved,
        ...history.skip(1),
      ].take(50).toList();
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to save scan history: $e');
    }
  }

  Future<void> clearAllHistory() async {
    history = [];
    notifyListeners();
    final uid = _uid;
    if (uid == null) return;
    try {
      await _historyRepository.clearHistory(uid);
    } catch (e) {
      debugPrint('Failed to clear scan history: $e');
    }
  }

  void updateUser(UserProfile u) {
    user = u;
    notifyListeners();
  }

  void setScanResult(ScanInferenceResult result, {String? imagePath}) {
    lastScan = result;
    lastScanImagePath = imagePath;
    notifyListeners();
  }

  void clearScanResult() {
    lastScan = null;
    lastScanImagePath = null;
    notifyListeners();
  }

  Future<void> bootstrapFromAuth({required bool loggedIn, required bool emailVerified}) async {
    if (loggedIn && emailVerified) {
      go('dashboard');
    } else if (loggedIn && !emailVerified) {
      go('verify-email');
    } else {
      go('onboarding');
    }
  }

  void toggleSetting(String key) {
    switch (key) {
      case 'offline':
        settings.offline = !settings.offline;
      case 'autosave':
        settings.autosave = !settings.autosave;
      case 'strict':
        settings.strict = !settings.strict;
      case 'push':
        settings.push = !settings.push;
      case 'email':
        settings.email = !settings.email;
    }
    notifyListeners();
  }
}
