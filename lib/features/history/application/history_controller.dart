import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../profile/domain/user_profile.dart';
import '../../scan/domain/label_analyser.dart';
import '../../scan/domain/scan_result.dart';
import '../../scan/domain/verdict.dart';
import '../data/scan_repository.dart';

/// Live list of the signed-in user's scans.
class HistoryController extends ChangeNotifier {
  HistoryController(this._repo);

  final ScanRepository _repo;
  StreamSubscription<List<ScanResult>>? _sub;
  String? _uid;
  UserProfile? _profile;
  String _listsKey = '';

  /// Scans as stored (checked against the lists at scan time).
  List<ScanResult> _stored = const [];

  /// Scans re-checked against the user's current lists, so marking an
  /// ingredient updates every result straight away.
  List<ScanResult> scans = const [];
  bool loading = true;
  Object? error;

  /// Called by the provider whenever the session changes. Must not notify
  /// synchronously because it runs during a build.
  void bind(String? uid, UserProfile? profile) {
    _bindProfile(profile);
    if (uid == _uid) return;
    _uid = uid;
    _sub?.cancel();
    _stored = scans = const [];
    error = null;
    loading = uid != null;
    if (uid == null) return;
    _sub = _repo
        .watch(uid)
        .listen(
          (list) {
            _stored = list;
            scans = _recheck(list);
            loading = false;
            error = null;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('History stream error: $e');
            error = e;
            loading = false;
            notifyListeners();
          },
        );
  }

  void _bindProfile(UserProfile? p) {
    final key = p == null ? '' : '${(p.avoid.toList()..sort()).join(',')}|${p.customAllergens.join(',')}|${p.customAvoid.join(',')}';
    _profile = p;
    if (key == _listsKey) return;
    _listsKey = key;
    if (_stored.isEmpty) return;
    scans = _recheck(_stored);
    scheduleMicrotask(() {
      if (!_disposed) notifyListeners();
    });
  }

  List<ScanResult> _recheck(List<ScanResult> list) {
    final p = _profile;
    if (p == null) return list;
    return [for (final s in list) s.withLists(selectedAllergens: p.avoid, customAllergens: p.customAllergens, customAvoid: p.customAvoid)];
  }

  ScanResult? byId(String id) {
    for (final s in scans) {
      if (s.id == id) return s;
    }
    return null;
  }

  List<ScanResult> get favourites => scans.where((s) => s.favourite).toList();

  /// Persists a new scan and returns it with its Firestore id.
  ScanResult save(ScanResult r) {
    final uid = _uid;
    if (uid == null) return r;
    return r.copyWith(id: _repo.save(uid, r));
  }

  Future<void> toggleFavourite(ScanResult r) async {
    final uid = _uid;
    if (uid == null || r.id.isEmpty) return;
    await _repo.setFavourite(uid, r.id, !r.favourite);
  }

  Future<void> delete(ScanResult r) async {
    final uid = _uid;
    if (uid == null || r.id.isEmpty) return;
    await _repo.delete(uid, r.id);
  }

  int get glutenFlagsFound => scans.fold(0, (n, r) => n + r.byVerdict(Verdict.contains).length + r.byVerdict(Verdict.hidden).length);
  int get falseAlarmsCalmed => scans.fold(0, (n, r) => n + r.byVerdict(Verdict.usuallyFine).length);
  int get safeFinds => scans.where((r) => r.statusVerdict == Verdict.notFlagged).length;

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
