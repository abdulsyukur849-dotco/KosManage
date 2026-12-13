import 'package:get/get.dart';

import '../models/auth_session_model.dart';
import '../services/auth_service.dart';

/// Controller state berbasis GetX untuk halaman Daftar Akun (Register).
class RegisterController extends GetxController {
  final AuthService _authService;

  RegisterController({AuthService? authService})
      : _authService = authService ?? AuthService.instance;

  final RxBool isLoadingRx = false.obs;
  final RxBool obscurePasswordRx = true.obs;
  final RxBool obscureConfirmPasswordRx = true.obs;
  final RxnString errorMessageRx = RxnString();

  bool get isLoading => isLoadingRx.value;
  bool get obscurePassword => obscurePasswordRx.value;
  bool get obscureConfirmPassword => obscureConfirmPasswordRx.value;
  String? get errorMessage => errorMessageRx.value;

  void togglePasswordVisibility() {
    obscurePasswordRx.toggle();
  }

  void toggleConfirmPasswordVisibility() {
    obscureConfirmPasswordRx.toggle();
  }

  void clearError() {
    if (errorMessageRx.value == null) return;
    errorMessageRx.value = null;
  }

  Future<AuthSessionModel?> submitRegister({
    required String name,
    required String email,
    required String password,
  }) async {
    if (isLoadingRx.value) return null;

    isLoadingRx.value = true;
    errorMessageRx.value = null;

    try {
      final session = await _authService.register(
        name: name,
        email: email,
        password: password,
      );
      return session;
    } catch (exception) {
      errorMessageRx.value = exception
          .toString()
          .replaceFirst('Exception: ', '')
          .replaceFirst('FormatException: ', '');
      return null;
    } finally {
      isLoadingRx.value = false;
    }
  }
}
