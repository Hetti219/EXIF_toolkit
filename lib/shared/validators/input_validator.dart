class EmailValidator {
  static String? validate(String value) {
    if (value.isEmpty) {
      return 'eMail required';
    }

    if (!RegExp(r'^[\w-.]+@([\w-.]+\.)+[\w-]{2,4}$').hasMatch(value)) {
      return 'Invalid email address';
    }

    return null;
  }
}

class PasswordValidator {
  static String? validate(String value) {
    if (value.isEmpty) {
      return 'Password required';
    }

    if (value.length < 6) {
      return 'Password must contain minimum 6 characters';
    }

    if (!value.contains(RegExp(r'\d'))) {
      return 'Password must contain a numeric value';
    }

    if (!value.contains(RegExp(r'[A-Z]'))) {
      return 'Password must contain minimum 1 uppercase letter';
    }

    if (!value.contains(RegExp(r'[a-z]'))) {
      return 'Password must contain minimum 1 lowercase letter';
    }

    if (!value.contains(RegExp(r'[0-9]'))) {
      return 'Password must contain minimum 1 numeric value';
    }

    if (!value.contains(RegExp(r'[!@#$%^&*()_+-]'))) {
      return 'Password must contain minimum 1 special character (!@#\$%^&*()_-+)';
    }

    return null;
  }
}

class RetypePasswordValidator {
  static String? validate(String value, String password) {
    if (value.isEmpty) {
      return 'Must Retype Password';
    }

    if (!(value == password)) {
      return "Passwords doesn't match";
    }

    return null;
  }
}