abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  static String? email(String? v) {
    final value = v?.trim() ?? '';
    if (value.isEmpty) return 'Enter your email';
    if (!_email.hasMatch(value)) return 'That email doesn’t look right';
    return null;
  }

  static String? password(String? v) {
    if ((v ?? '').isEmpty) return 'Enter your password';
    if (v!.length < 6) return 'Use at least 6 characters';
    return null;
  }

  static String? name(String? v) {
    if ((v?.trim() ?? '').isEmpty) return 'Tell us what to call you';
    if (v!.trim().length > 40) return 'Keep it under 40 characters';
    return null;
  }
}
