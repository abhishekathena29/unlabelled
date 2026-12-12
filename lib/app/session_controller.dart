import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../features/auth/data/auth_repository.dart';
import '../features/profile/data/user_repository.dart';
import '../features/profile/domain/user_profile.dart';
import '../features/scan/domain/allergen.dart';

enum SessionStatus { initializing, signedOut, loadingProfile, needsOnboarding, ready, error }

/// Combines the Firebase auth state with the user's Firestore profile and
/// decides where the app should be: welcome, onboarding or home.
class SessionController extends ChangeNotifier {
  SessionController(this._auth, this._users) {
    _authSub = _auth.authStateChanges().listen(_onAuthChanged);
  }

  final AuthRepository _auth;
  final UserRepository _users;
  StreamSubscription<User?>? _authSub;
  StreamSubscription<UserProfile?>? _profileSub;

  SessionStatus status = SessionStatus.initializing;
  User? user;
  UserProfile? profile;
  String? errorMessage;

  String? get uid => user?.uid;

  /// Name to greet with, even before the profile document exists.
  String get displayName {
    final n = profile?.name ?? '';
    return n.isNotEmpty ? n : (user?.displayName ?? '');
  }

  void _onAuthChanged(User? u) {
    _profileSub?.cancel();
    user = u;
    profile = null;
    errorMessage = null;
    if (u == null) {
      status = SessionStatus.signedOut;
      notifyListeners();
      return;
    }
    status = SessionStatus.loadingProfile;
    notifyListeners();
    _listenToProfile(u.uid);
  }

  void _listenToProfile(String uid) {
    _profileSub = _users
        .watch(uid)
        .listen(
          (p) {
            profile = p;
            status = (p?.onboardingComplete ?? false) ? SessionStatus.ready : SessionStatus.needsOnboarding;
            notifyListeners();
          },
          onError: (Object e) {
            debugPrint('Profile stream error: $e');
            errorMessage = e.toString().contains('permission-denied')
                ? 'We couldn’t load your profile (permission denied). Make sure Firestore is enabled and the security rules are deployed.'
                : 'We couldn’t load your profile. Check your connection and try again.';
            status = SessionStatus.error;
            notifyListeners();
          },
        );
  }

  void retry() {
    final u = user;
    if (u == null) return;
    _onAuthChanged(u);
  }

  // ── Profile mutations ────────────────────────────────────────────────

  Future<void> completeOnboarding({
    required String name,
    required String condition,
    required Set<String> avoid,
    required List<String> customAvoid,
  }) {
    final u = user!;
    if (name != u.displayName) unawaited(u.updateDisplayName(name).catchError((_) {}));
    return _users.completeOnboarding(u.uid, name: name, email: u.email ?? '', condition: condition, avoid: avoid, customAvoid: customAvoid);
  }

  Future<void> updateProfile({
    String? name,
    String? condition,
    Set<String>? avoid,
    List<String>? customAvoid,
    List<String>? customAllergens,
    bool? notifications,
  }) {
    if (name != null) unawaited(user?.updateDisplayName(name).catchError((_) {}));
    return _users.update(uid!, {
      'name': ?name,
      'condition': ?condition,
      'avoid': ?avoid?.toList(),
      'customAvoid': ?customAvoid,
      'customAllergens': ?customAllergens,
      'notifications': ?notifications,
    });
  }

  /// Puts [word] on exactly one of the user's lists, or takes it off both.
  Future<void> markIngredient(String word, IngredientMark mark) {
    final w = word.trim().toLowerCase();
    final allergenWords = [...?profile?.customAllergens]..remove(w);
    final avoidWords = [...?profile?.customAvoid]..remove(w);
    if (mark == IngredientMark.allergen) allergenWords.add(w);
    if (mark == IngredientMark.avoid) avoidWords.add(w);
    return updateProfile(customAllergens: allergenWords, customAvoid: avoidWords);
  }

  Future<void> toggleFavouriteAlternative(String name) {
    final fav = profile?.favouriteAlternatives.contains(name) ?? false;
    return _users.setFavouriteAlternative(uid!, name, !fav);
  }

  Future<void> recordChallengeScore(int score) async {
    if (score > (profile?.challengeBest ?? 0)) await _users.update(uid!, {'challengeBest': score});
  }

  // ── Account ──────────────────────────────────────────────────────────

  Future<void> signOut() => _auth.signOut();

  /// Re-authenticates, wipes Firestore data, then deletes the auth user.
  Future<void> deleteAccount(String password) async {
    final id = uid;
    if (id == null) return;
    await _auth.reauthenticate(password);
    await _profileSub?.cancel();
    await _users.deleteAll(id);
    await _auth.deleteCurrentUser();
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _profileSub?.cancel();
    super.dispose();
  }
}
