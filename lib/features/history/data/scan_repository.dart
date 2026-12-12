import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../../scan/domain/label_analyser.dart';
import '../../scan/domain/scan_result.dart';
import '../../scan/domain/verdict.dart';

/// Reads and writes `users/{uid}/scans/{scanId}`.
class ScanRepository {
  ScanRepository({FirebaseFirestore? firestore}) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _scans(String uid) => _db.collection('users').doc(uid).collection('scans');

  Stream<List<ScanResult>> watch(String uid, {int limit = 200}) =>
      _scans(uid)
          .orderBy('scannedAt', descending: true)
          .limit(limit)
          .snapshots()
          .map((q) => q.docs.map((d) => _fromMap(d.id, d.data())).toList());

  /// Saves a scan and returns its id straight away. The write is applied to
  /// the local cache immediately (so history updates offline) and synced to
  /// the server in the background.
  String save(String uid, ScanResult r) {
    final ref = _scans(uid).doc();
    unawaited(ref.set(_toMap(r)).catchError((Object e) => debugPrint('Saving scan failed: $e')));
    return ref.id;
  }

  Future<void> setFavourite(String uid, String id, bool favourite) => _scans(uid).doc(id).update({'favourite': favourite});

  Future<void> delete(String uid, String id) => _scans(uid).doc(id).delete();

  static Map<String, Object?> _toMap(ScanResult r) => {
    'productName': r.productName,
    'rawText': r.rawText,
    'selectedAllergens': r.selectedAllergens.toList(),
    'customAvoid': r.customAvoid,
    'customAllergens': r.customAllergens,
    'emoji': r.emoji,
    'tint': r.tint,
    'favourite': r.favourite,
    'source': r.source.name,
    'scannedAt': Timestamp.fromDate(r.scannedAt),
    // Denormalised summary – handy for the Firebase console & analytics.
    'status': switch (r.statusVerdict) {
      Verdict.contains => 'avoid',
      Verdict.notFlagged => 'safe',
      _ => 'check',
    },
    'flagCount': r.flags.length,
  };

  static ScanResult _fromMap(String id, Map<String, dynamic> m) => analyseLabel(
    id: id,
    productName: m['productName'] as String? ?? 'Unnamed product',
    rawText: m['rawText'] as String? ?? '',
    selectedAllergens: {
      ...(m['selectedAllergens'] as List? ?? const ['gluten']).cast<String>(),
    },
    customAvoid: [...(m['customAvoid'] as List? ?? const []).cast<String>()],
    customAllergens: [...(m['customAllergens'] as List? ?? const []).cast<String>()],
    emoji: m['emoji'] as String? ?? '🍪',
    tint: (m['tint'] as num?)?.toInt() ?? 0xFFE9D9B8,
    favourite: m['favourite'] as bool? ?? false,
    source: ScanSource.values.asNameMap()[m['source']] ?? ScanSource.paste,
    scannedAt: (m['scannedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
  );
}
