import 'package:flutter/foundation.dart';

import '../../data/models/user_model.dart';
import '../../features/auth/auth_controller.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({required this.controller});

  final AuthController controller;

  UserModel? _currentUser;
  bool _isLoading = false;
  bool _isInitialized = false;
  String? _errorMessage;

  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _currentUser != null;
  bool get isInitialized => _isInitialized;
  String? get errorMessage => _errorMessage;

  Future<void> hydrateSession() async {
    if (_isInitialized) {
      return;
    }

    _isLoading = true;
    notifyListeners();
    try {
      _currentUser = await controller.restoreSession();
    } catch (_) {
      _errorMessage = 'Unable to restore session.';
    } finally {
      _isLoading = false;
      _isInitialized = true;
      notifyListeners();
    }
  }

  Future<bool> login({
    required String identifier,
    required String password,
  }) async {
    _setLoading(true);
    try {
      _errorMessage = null;
      _currentUser = await controller.login(
        identifier: identifier,
        password: password,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Sign in failed. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signup({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    _setLoading(true);
    try {
      _errorMessage = null;
      _currentUser = await controller.signup(
        fullName: fullName,
        email: email,
        phone: phone,
        password: password,
      );
      return true;
    } catch (_) {
      _errorMessage = 'Account creation failed. Please try again.';
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> signOut() async {
    _setLoading(true);
    try {
      await controller.logout();
      _currentUser = null;
      _errorMessage = null;
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
