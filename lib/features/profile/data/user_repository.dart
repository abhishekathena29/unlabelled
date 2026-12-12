import 'package:cloud_firestore/cloud_firestore.dart';

import '../domain/user_profile.dart';

/// Reads and writes `users/{uid}`.
class UserRepository {
  UserRepository({FirebaseFirestore? firestore}) : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  DocumentReference<Map<String, dynamic>> _doc(String uid) => _db.collection('users').doc(uid);

  /// Emits null while the document doesn't exist yet (e.g. straight after
  /// sign-up, before onboarding is saved).
  Stream<UserProfile?> watch(String uid) => _doc(uid).snapshots().map((s) => s.exists ? UserProfile.fromMap(uid, s.data()!) : null);

  Future<void> createIfMissing(String uid, {required String name, required String email}) async {
    final ref = _doc(uid);
    final snap = await ref.get();
    if (snap.exists) return;
    await ref.set({
      'name': name,
      'email': email,
      'avoid': ['gluten'],
      'onboardingComplete': false,
      'notifications': true,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> completeOnboarding(
    String uid, {
    required String name,
    required String email,
    required String condition,
    required Set<String> avoid,
    required List<String> customAvoid,
  }) {
    return _doc(uid).set({
      'name': name,
      'email': email,
      'condition': condition,
      'avoid': avoid.toList(),
      'customAvoid': customAvoid,
      'onboardingComplete': true,
      'onboardedAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> update(String uid, Map<String, Object?> fields) =>
      _doc(uid).set({...fields, 'updatedAt': FieldValue.serverTimestamp()}, SetOptions(merge: true));

  Future<void> setFavouriteAlternative(String uid, String name, bool favourite) => _doc(uid).set({
    'favouriteAlternatives': favourite ? FieldValue.arrayUnion([name]) : FieldValue.arrayRemove([name]),
  }, SetOptions(merge: true));

  /// Deletes the profile and every saved scan.
  Future<void> deleteAll(String uid) async {
    final scans = _doc(uid).collection('scans');
    while (true) {
      final page = await scans.limit(400).get();
      if (page.docs.isEmpty) break;
      final batch = _db.batch();
      for (final d in page.docs) {
        batch.delete(d.reference);
      }
      await batch.commit();
    }
    await _doc(uid).delete();
  }
}
