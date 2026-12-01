import 'package:flutter/foundation.dart';

import '../models/auth_session_model.dart';
import '../services/auth_service.dart';

/// Controller state untuk halaman Daftar Akun (Register).
class RegisterController extends ChangeNotifier {
  final AuthService _authService;

  RegisterController({AuthService? authService})
      : _authService = authService ?? AuthService.instance;

  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get obscurePassword => _obscurePassword;
  bool get obscureConfirmPassword => _obscureConfirmPassword;
  String? get errorMessage => _errorMessage;

  void togglePasswordVisibility() {
    _obscurePassword = !_obscurePassword;
    notifyListeners();
  }

  void toggleConfirmPasswordVisibility() {
    _obscureConfirmPassword = !_obscureConfirmPassword;
    notifyListeners();
  }

  void clearError() {
    if (_errorMessage == null) return;
    _errorMessage = null;
    notifyListeners();
  }

  Future<AuthSessionModel?> submitRegister({
    required String name,
    required String email,
    required String password,
  }) async {
    if (_isLoading) return null;

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final session = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      return session;
    } catch (exception) {
      _errorMessage = exception
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('FormatException: ', '');
      return null;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
