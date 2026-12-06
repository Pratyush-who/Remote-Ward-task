/// Pure validation functions. Return an error message, or null when valid.
abstract final class Validators {
  static final _emailRegex =
      RegExp(r'^[A-Za-z0-9._%+\-]+@[A-Za-z0-9.\-]+\.[A-Za-z]{2,}$');

  static String? email(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Email is required';
    if (!_emailRegex.hasMatch(v)) return 'Enter a valid email address';
    return null;
  }

  static String? fullName(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Full name is required';
    if (v.length < 2) return 'Name is too short';
    if (RegExp(r'[0-9]').hasMatch(v)) return 'Name cannot contain numbers';
    return null;
  }

  static String? phone(String value) {
    final v = value.trim();
    if (v.isEmpty) return 'Contact number is required';
    if (!RegExp(r'^\+?[0-9\s\-().]+$').hasMatch(v)) {
      return 'Use digits only (optionally starting with +)';
    }
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Enter a valid phone number (7–15 digits)';
    }
    return null;
  }

  static String? required(String value, String label) =>
      value.trim().isEmpty ? '$label is required' : null;
}
