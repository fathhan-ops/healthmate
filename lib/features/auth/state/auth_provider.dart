import 'package:flutter/material.dart';

class AuthProvider extends ChangeNotifier {
  String? _email;
  String? _password;

  String? get email => _email;

  /// Save new account (simple in-memory auth for this app)
  void register(String email, String password) {
    _email = email.trim();
    _password = password.trim();
    notifyListeners();
  }

  /// Check login against registered credentials
  bool login(String email, String password) {
    if (_email == null || _password == null) return false;
    return _email == email.trim() && _password == password.trim();
  }

  bool get hasAccount => _email != null;
}
