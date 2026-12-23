import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/local_storage_service.dart';
import '../data/seed_records.dart';
import '../data/seed_resources.dart';
import '../models/awareness_resource.dart';
import '../models/record_update.dart';
import '../models/status_summary.dart';
import '../models/tracker_record.dart';
import '../services/auth_service.dart';

class TrackivaController extends ChangeNotifier {
  final LocalStorageService? _storage;
  final AuthService _authService;
  StreamSubscription<AuthUser?>? _authSubscription;

  List<TrackerRecord> _records = [];
  List<AwarenessResource> _resources = kSeedResources;
  Set<String> _checkedResponsibilities = {};
  Set<String> _bookmarks = {};
  ThemeMode _themeMode = ThemeMode.system;
  AuthUser? _currentUser;
  bool _initialized = false;

  TrackivaController({this._storage, AuthService? authService})
    : _authService = authService ?? SupabaseAuthService();

  bool get initialized => _initialized;

  bool get isSignedIn => _currentUser != null;
  AuthUser? get currentUser => _currentUser;
  String? get userEmail => _currentUser?.email;
  String? get username => _currentUser?.username;
  String get displayName => _currentUser?.displayName ?? '';

  List<TrackerRecord> get records => List.unmodifiable(_records);
  List<AwarenessResource> get resources => List.unmodifiable(_resources);
  Set<String> get checkedResponsibilities =>
      Set.unmodifiable(_checkedResponsibilities);
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);
  ThemeMode get themeMode => _themeMode;

  List<AwarenessResource> resourcesOfType(ResourceType type) =>
      _resources.where((r) => r.type == type).toList(growable: false);

  int get totalResponsibilities =>
      _resources.where((r) => r.type == ResourceType.responsibility).length;

  StatusSummary get summary => StatusSummary.compute(
    records: _records,
    checkedResponsibilities: _checkedResponsibilities.length,
    totalResponsibilities: totalResponsibilities,
    bookmarkedResources: _bookmarks.length,
  );

  List<({TrackerRecord record, RecordUpdate update})> recentUpdates({
    int limit = 6,
  }) {
    final entries = <({TrackerRecord record, RecordUpdate update})>[];
    for (final record in _records) {
      for (final update in record.updates) {
        entries.add((record: record, update: update));
      }
    }
    entries.sort((a, b) => b.update.timestamp.compareTo(a.update.timestamp));
    return entries.take(limit).toList(growable: false);
  }

  TrackerRecord? findRecord(String id) {
    for (final r in _records) {
      if (r.id == id) return r;
    }
    return null;
  }

  bool isBookmarked(String resourceId) => _bookmarks.contains(resourceId);
  bool isResponsibilityChecked(String resourceId) =>
      _checkedResponsibilities.contains(resourceId);

  Future<void> initialize() async {
    _resources = kSeedResources;
    if (_storage != null) {
      final storedRecords = _storage.loadRecords();
      if (storedRecords != null) {
        _records = storedRecords;
      } else {
        _records = buildSeedRecords();
        await _storage.saveRecords(_records);
      }
      _checkedResponsibilities = _storage.loadCheckedResponsibilities();
      if (_checkedResponsibilities.isEmpty && storedRecords == null) {
        // Seed two completed starter checks for a realistic initial experience
        _checkedResponsibilities = {
          'resp-accurate-entries',
          'resp-protect-privacy',
        };
        await _storage.saveCheckedResponsibilities(_checkedResponsibilities);
      }
      _bookmarks = _storage.loadBookmarks();
      if (_bookmarks.isEmpty && storedRecords == null) {
        _bookmarks = {'def-awareness-tracker', 'right-clear-info'};
        await _storage.saveBookmarks(_bookmarks);
      }
      _themeMode = _storage.loadThemeMode();
    } else {
      _records = buildSeedRecords();
      _checkedResponsibilities = {
        'resp-accurate-entries',
        'resp-protect-privacy',
      };
      _bookmarks = {'def-awareness-tracker', 'right-clear-info'};
    }
    _bindAuthState();
    _updateAuthUser(_authService.currentUser);
    _initialized = true;
    notifyListeners();
  }

  String _generateId(String prefix) =>
      '$prefix-${DateTime.now().microsecondsSinceEpoch}';

  Future<TrackerRecord> addRecord({
    required String title,
    required RecordCategory category,
    required RecordStatus status,
    required RecordPriority priority,
    required String summary,
    String ownerOrSource = '',
    DateTime? targetDate,
    String? initialNote,
  }) async {
    final now = DateTime.now();
    final record = TrackerRecord(
      id: _generateId('rec'),
      title: title.trim(),
      category: category,
      status: status,
      priority: priority,
      summary: summary.trim(),
      ownerOrSource: ownerOrSource.trim(),
      targetDate: targetDate,
      createdAt: now,
      updatedAt: now,
      updates: [
        RecordUpdate(
          id: _generateId('upd'),
          timestamp: now,
          note: (initialNote?.trim().isNotEmpty ?? false)
              ? initialNote!.trim()
              : 'Record created with status "${status.label}".',
          newStatus: status,
        ),
      ],
    );
    _records = [record, ..._records];
    await _persistRecords();
    notifyListeners();
    return record;
  }

  Future<void> updateRecord(
    String id, {
    required String title,
    required RecordCategory category,
    required RecordStatus status,
    required RecordPriority priority,
    required String summary,
    required String ownerOrSource,
    DateTime? targetDate,
    bool clearTargetDate = false,
  }) async {
    final idx = _records.indexWhere((r) => r.id == id);
    if (idx == -1) return;

    final existing = _records[idx];
    final now = DateTime.now();
    final updates = List<RecordUpdate>.from(existing.updates);
    if (existing.status != status) {
      updates.add(
        RecordUpdate(
          id: _generateId('upd'),
          timestamp: now,
          note:
              'Status updated from "${existing.status.label}" to "${status.label}".',
          previousStatus: existing.status,
          newStatus: status,
        ),
      );
    } else {
      updates.add(
        RecordUpdate(
          id: _generateId('upd'),
          timestamp: now,
          note: 'Record details updated.',
        ),
      );
    }

    _records = List<TrackerRecord>.from(_records)
      ..[idx] = existing.copyWith(
        title: title.trim(),
        category: category,
        status: status,
        priority: priority,
        summary: summary.trim(),
        ownerOrSource: ownerOrSource.trim(),
        targetDate: targetDate,
        clearTargetDate: clearTargetDate,
        updatedAt: now,
        updates: updates,
      );

    await _persistRecords();
    notifyListeners();
  }

  Future<void> addUpdateNote(
    String recordId, {
    required String note,
    RecordStatus? newStatus,
  }) async {
    final idx = _records.indexWhere((r) => r.id == recordId);
    if (idx == -1) return;
    final trimmed = note.trim();
    if (trimmed.isEmpty &&
        (newStatus == null || newStatus == _records[idx].status)) {
      return;
    }

    final existing = _records[idx];
    final now = DateTime.now();
    final targetStatus = newStatus ?? existing.status;
    final statusChanged = targetStatus != existing.status;

    final update = RecordUpdate(
      id: _generateId('upd'),
      timestamp: now,
      note: trimmed.isNotEmpty
          ? trimmed
          : 'Changed status from "${existing.status.label}" to "${targetStatus.label}".',
      previousStatus: statusChanged ? existing.status : null,
      newStatus: statusChanged ? targetStatus : null,
    );

    _records = List<TrackerRecord>.from(_records)
      ..[idx] = existing.copyWith(
        status: targetStatus,
        updatedAt: now,
        updates: [...existing.updates, update],
      );

    await _persistRecords();
    notifyListeners();
  }

  Future<void> deleteRecord(String id) async {
    _records = _records.where((r) => r.id != id).toList();
    await _persistRecords();
    notifyListeners();
  }

  Future<void> toggleResponsibility(String resourceId) async {
    if (_checkedResponsibilities.contains(resourceId)) {
      _checkedResponsibilities = Set<String>.from(_checkedResponsibilities)
        ..remove(resourceId);
    } else {
      _checkedResponsibilities = Set<String>.from(_checkedResponsibilities)
        ..add(resourceId);
    }
    await _storage?.saveCheckedResponsibilities(_checkedResponsibilities);
    notifyListeners();
  }

  Future<void> toggleBookmark(String resourceId) async {
    if (_bookmarks.contains(resourceId)) {
      _bookmarks = Set<String>.from(_bookmarks)..remove(resourceId);
    } else {
      _bookmarks = Set<String>.from(_bookmarks)..add(resourceId);
    }
    await _storage?.saveBookmarks(_bookmarks);
    notifyListeners();
  }

  Future<void> signIn({required String email, required String password}) async {
    await _authService.signIn(email: email, password: password);
    _updateAuthUser(_authService.currentUser);
  }

  Future<void> signUp({
    required String email,
    required String password,
    String? username,
  }) async {
    await _authService.signUp(
      email: email,
      password: password,
      username: username,
    );
    _updateAuthUser(_authService.currentUser);
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _authService.sendPasswordResetEmail(email);
  }

  Future<void> signOut() async {
    await _authService.signOut();
    _updateAuthUser(null);
  }

  void _bindAuthState() {
    _authSubscription?.cancel();
    _authSubscription = _authService.authStateChanges.listen(_updateAuthUser);
  }

  void _updateAuthUser(AuthUser? user) {
    if (_currentUser == user) return;
    _currentUser = user;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    super.dispose();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _storage?.saveThemeMode(mode);
    notifyListeners();
  }

  Future<void> resetDemoData() async {
    _records = buildSeedRecords();
    _checkedResponsibilities = {
      'resp-accurate-entries',
      'resp-protect-privacy',
    };
    _bookmarks = {'def-awareness-tracker', 'right-clear-info'};
    await _storage?.saveRecords(_records);
    await _storage?.saveCheckedResponsibilities(_checkedResponsibilities);
    await _storage?.saveBookmarks(_bookmarks);
    notifyListeners();
  }

  Future<void> _persistRecords() async {
    await _storage?.saveRecords(_records);
  }
}
