import 'package:firebase_auth/firebase_auth.dart';

/// A user-facing auth error.
class AuthFailure implements Exception {
  const AuthFailure(this.message, {this.code});
  final String message;
  final String? code;

  factory AuthFailure.from(Object e) {
    if (e is FirebaseAuthException) {
      return AuthFailure(_messageFor(e.code), code: e.code);
    }
    return const AuthFailure('Something went wrong. Please try again.');
  }

  static String _messageFor(String code) => switch (code) {
        'invalid-email' => 'That email doesn’t look right.',
        'user-disabled' => 'This account has been disabled.',
        'user-not-found' || 'wrong-password' || 'invalid-credential' => 'Email or password is incorrect.',
        'email-already-in-use' => 'An account already exists for that email. Try signing in.',
        'weak-password' => 'Choose a stronger password (at least 6 characters).',
        'too-many-requests' => 'Too many attempts. Please wait a moment and try again.',
        'network-request-failed' => 'No internet connection. Check your network and try again.',
        'requires-recent-login' => 'Please confirm your password to continue.',
        'operation-not-allowed' => 'Email sign-in isn’t enabled for this app yet.',
        _ => 'Something went wrong ($code). Please try again.',
      };

  @override
  String toString() => message;
}

class AuthRepository {
  AuthRepository({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  Stream<User?> authStateChanges() => _auth.authStateChanges();
  User? get currentUser => _auth.currentUser;

  Future<void> signIn({required String email, required String password}) async {
    try {
      await _auth.signInWithEmailAndPassword(email: email.trim(), password: password);
    } catch (e) {
      throw AuthFailure.from(e);
    }
  }

  Future<User> signUp({required String name, required String email, required String password}) async {
    try {
      final cred = await _auth.createUserWithEmailAndPassword(email: email.trim(), password: password);
      final user = cred.user!;
      await user.updateDisplayName(name.trim());
      return user;
    } catch (e) {
      throw AuthFailure.from(e);
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email.trim());
    } catch (e) {
      throw AuthFailure.from(e);
    }
  }

  Future<void> reauthenticate(String password) async {
    final user = _auth.currentUser;
    if (user?.email == null) throw const AuthFailure('You’re not signed in.');
    try {
      await user!.reauthenticateWithCredential(EmailAuthProvider.credential(email: user.email!, password: password));
    } catch (e) {
      throw AuthFailure.from(e);
    }
  }

  Future<void> deleteCurrentUser() async {
    try {
      await _auth.currentUser?.delete();
    } catch (e) {
      throw AuthFailure.from(e);
    }
  }

  Future<void> signOut() => _auth.signOut();
}
