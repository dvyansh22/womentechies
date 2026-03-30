abstract final class AppValidators {
  static String? requiredField(String? value, {String label = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }

  static String? email(String? value) {
    final empty = requiredField(value, label: 'Email');
    if (empty != null) {
      return empty;
    }

    final regex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!regex.hasMatch(value!.trim())) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? phone(String? value) {
    final empty = requiredField(value, label: 'Phone number');
    if (empty != null) {
      return empty;
    }

    final digits = value!.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 10) {
      return 'Enter a valid mobile number.';
    }
    return null;
  }

  static String? emailOrPhone(String? value) {
    final empty = requiredField(value, label: 'Email or mobile');
    if (empty != null) {
      return empty;
    }

    final input = value!.trim();
    final digits = input.replaceAll(RegExp(r'\D'), '');
    final isEmail = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(input);
    final isPhone = digits.length >= 10;

    if (!isEmail && !isPhone) {
      return 'Use a valid email or mobile number.';
    }
    return null;
  }

  static String? password(String? value) {
    final empty = requiredField(value, label: 'Password');
    if (empty != null) {
      return empty;
    }

    if (value!.trim().length < 6) {
      return 'Password must be at least 6 characters.';
    }
    return null;
  }
}
