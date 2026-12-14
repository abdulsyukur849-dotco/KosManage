// lib/features/auth/pages/register_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/kos_toast.dart';
import '../controllers/register_controller.dart';

/// Halaman Daftar Akun (`Register`) yang seragam penuh dengan halaman `Login`
/// (gradien hijau-krem, motif rumah & dedaunan, logo KosManage, input berbayangan,
/// dan tombol gradien emerald).
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  late final RegisterController _registerController;

  static const Color _inputIconColor = Color(0xFF6B7873);

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<RegisterController>()) {
      Get.delete<RegisterController>(force: true);
    }
    _registerController = Get.put<RegisterController>(RegisterController());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    if (Get.isRegistered<RegisterController>()) {
      Get.delete<RegisterController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Obx(() {
          return Container(
            decoration: const BoxDecoration(
              gradient: AppColors.loginBackgroundGradient,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildBackgroundMotifs(),
                SafeArea(
                  child: Stack(
                    children: [
                      Center(
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            24,
                            24,
                            24,
                            24 + keyboardInset,
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: Form(
                              key: _formKey,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const SizedBox(height: 18),
                                  _buildBrandHeader(),
                                  const SizedBox(height: 24),
                                  const Text(
                                    'Buat akun baru',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.heading,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Daftar untuk mulai mengelola kos Anda',
                                    textAlign: TextAlign.center,
                                    style: AppTextStyles.body.copyWith(
                                      color: AppColors.textSubtitleLogin,
                                      letterSpacing: -0.42,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                  if (_registerController.errorMessage !=
                                      null) ...[
                                    _buildErrorBanner(
                                      _registerController.errorMessage!,
                                    ),
                                    const SizedBox(height: 16),
                                  ],
                                  _buildFieldLabel('Nama Lengkap'),
                                  const SizedBox(height: 6),
                                  _buildStyledInput(
                                    controller: _nameController,
                                    hintText: 'Nama pengelola kos',
                                    prefixIcon: Icons.person_outline_rounded,
                                    keyboardType: TextInputType.name,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.name],
                                    enabled: !_registerController.isLoading,
                                    validator: (value) {
                                      final text = value?.trim() ?? '';
                                      if (text.isEmpty) {
                                        return 'Nama lengkap wajib diisi';
                                      }
                                      if (text.length > 100) {
                                        return 'Nama maksimal 100 karakter';
                                      }
                                      return null;
                                    },
                                    onChanged: (_) =>
                                        _registerController.clearError(),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildFieldLabel('Email'),
                                  const SizedBox(height: 6),
                                  _buildStyledInput(
                                    controller: _emailController,
                                    hintText: 'nama@email.com',
                                    prefixIcon: Icons.mail_outline_rounded,
                                    keyboardType: TextInputType.emailAddress,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [AutofillHints.email],
                                    enabled: !_registerController.isLoading,
                                    validator: Validators.email,
                                    onChanged: (_) =>
                                        _registerController.clearError(),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildFieldLabel('Kata Sandi'),
                                  const SizedBox(height: 6),
                                  _buildStyledInput(
                                    controller: _passwordController,
                                    hintText: 'Minimal 6 karakter',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    obscureText:
                                        _registerController.obscurePassword,
                                    textInputAction: TextInputAction.next,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    enabled: !_registerController.isLoading,
                                    validator: (value) {
                                      final text = value ?? '';
                                      if (text.trim().isEmpty) {
                                        return 'Kata sandi wajib diisi';
                                      }
                                      if (text.trim().length < 6) {
                                        return 'Kata sandi minimal 6 karakter';
                                      }
                                      return null;
                                    },
                                    onChanged: (_) =>
                                        _registerController.clearError(),
                                    suffixIcon: IconButton(
                                      onPressed: _registerController.isLoading
                                          ? null
                                          : _registerController
                                              .togglePasswordVisibility,
                                      tooltip:
                                          _registerController.obscurePassword
                                              ? 'Tampilkan kata sandi'
                                              : 'Sembunyikan kata sandi',
                                      icon: Icon(
                                        _registerController.obscurePassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 22,
                                        color: _inputIconColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  _buildFieldLabel('Konfirmasi Kata Sandi'),
                                  const SizedBox(height: 6),
                                  _buildStyledInput(
                                    controller: _confirmPasswordController,
                                    hintText: 'Ulangi kata sandi',
                                    prefixIcon: Icons.lock_outline_rounded,
                                    obscureText: _registerController
                                        .obscureConfirmPassword,
                                    textInputAction: TextInputAction.done,
                                    autofillHints: const [
                                      AutofillHints.newPassword,
                                    ],
                                    enabled: !_registerController.isLoading,
                                    validator: (value) {
                                      final text = value ?? '';
                                      if (text.trim().isEmpty) {
                                        return 'Konfirmasi kata sandi wajib diisi';
                                      }
                                      if (text != _passwordController.text) {
                                        return 'Konfirmasi kata sandi tidak cocok';
                                      }
                                      return null;
                                    },
                                    onChanged: (_) =>
                                        _registerController.clearError(),
                                    onFieldSubmitted: (_) => _handleRegister(),
                                    suffixIcon: IconButton(
                                      onPressed: _registerController.isLoading
                                          ? null
                                          : _registerController
                                              .toggleConfirmPasswordVisibility,
                                      tooltip: _registerController
                                              .obscureConfirmPassword
                                          ? 'Tampilkan kata sandi'
                                          : 'Sembunyikan kata sandi',
                                      icon: Icon(
                                        _registerController
                                                .obscureConfirmPassword
                                            ? Icons.visibility_outlined
                                            : Icons.visibility_off_outlined,
                                        size: 22,
                                        color: _inputIconColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 26),
                                  _buildRegisterButton(),
                                  const SizedBox(height: 18),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Sudah punya akun? ',
                                        style: AppTextStyles.custom(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w400,
                                          color: AppColors.textFooterLogin,
                                          letterSpacing: -0.39,
                                        ),
                                      ),
                                      InkWell(
                                        onTap: _registerController.isLoading
                                            ? null
                                            : () => Navigator.maybePop(context),
                                        borderRadius: BorderRadius.circular(6),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 2,
                                            vertical: 2,
                                          ),
                                          child: Text(
                                            'Masuk',
                                            style: AppTextStyles.custom(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.link,
                                              letterSpacing: -0.39,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        top: 8,
                        left: 12,
                        child: Material(
                          color: AppColors.surface.withValues(alpha: 0.18),
                          borderRadius: BorderRadius.circular(10),
                          child: InkWell(
                            onTap: _registerController.isLoading
                                ? null
                                : () => Navigator.maybePop(context),
                            borderRadius: BorderRadius.circular(10),
                            child: const SizedBox(
                              width: 38,
                              height: 38,
                              child: Icon(
                                Icons.arrow_back_rounded,
                                color: AppColors.surface,
                                size: 20,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
    );
  }

  Widget _buildBackgroundMotifs() {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Image.asset(
              AppAssets.bgHouseMotifs,
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Image.asset(
              AppAssets.bgBotanicalMotifs,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: -12,
            right: -6,
            width: 80,
            height: 154,
            child: Opacity(
              opacity: 0.42,
              child: Image.asset(
                AppAssets.bgBranchTopRight,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: 292,
            right: -8,
            width: 64,
            height: 132,
            child: Opacity(
              opacity: 0.55,
              child: Image.asset(
                AppAssets.bgBranchMidRight,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: 500,
            left: -9,
            width: 63,
            height: 103,
            child: Opacity(
              opacity: 0.52,
              child: Image.asset(
                AppAssets.bgBranchMidLeft,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBrandHeader() {
    return Column(
      children: [
        Image.asset(
          AppAssets.logoGreen,
          width: 84,
          height: 104,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 4),
        Text(
          'KosManage',
          textAlign: TextAlign.center,
          style: AppTextStyles.brandWordmark.copyWith(fontSize: 30),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        label,
        style: AppTextStyles.label,
      ),
    );
  }

  Widget _buildStyledInput({
    required TextEditingController controller,
    required String hintText,
    required IconData prefixIcon,
    TextInputType? keyboardType,
    TextInputAction? textInputAction,
    Iterable<String>? autofillHints,
    bool obscureText = false,
    bool enabled = true,
    String? Function(String?)? validator,
    ValueChanged<String>? onChanged,
    ValueChanged<String>? onFieldSubmitted,
    Widget? suffixIcon,
  }) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.inputLogin),
        boxShadow: AppShadows.input,
      ),
      child: TextFormField(
        controller: controller,
        enabled: enabled,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        autofillHints: autofillHints,
        validator: validator,
        onChanged: onChanged,
        onFieldSubmitted: onFieldSubmitted,
        style: AppTextStyles.label.copyWith(color: AppColors.textPrimary),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: AppTextStyles.label.copyWith(color: AppColors.textHint),
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 15,
          ),
          prefixIcon: Icon(
            prefixIcon,
            size: 20,
            color: _inputIconColor,
          ),
          suffixIcon: suffixIcon,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.inputLogin),
            borderSide: const BorderSide(
              color: AppColors.borderInput,
              width: 1,
            ),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.inputLogin),
            borderSide: const BorderSide(
              color: AppColors.borderInput,
              width: 1,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.inputLogin),
            borderSide: const BorderSide(
              color: AppColors.primary,
              width: 1.5,
            ),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.inputLogin),
            borderSide: const BorderSide(
              color: AppColors.danger,
              width: 1,
            ),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppRadius.inputLogin),
            borderSide: const BorderSide(
              color: AppColors.danger,
              width: 1.5,
            ),
          ),
          errorStyle: AppTextStyles.caption.copyWith(
            color: AppColors.danger,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterButton() {
    final isLoading = _registerController.isLoading;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: isLoading ? null : AppColors.loginButtonGradient,
        color: isLoading ? AppColors.primary.withValues(alpha: 0.72) : null,
        borderRadius: BorderRadius.circular(AppRadius.buttonLogin),
        boxShadow: isLoading ? const [] : AppShadows.loginButton,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : _handleRegister,
          borderRadius: BorderRadius.circular(AppRadius.buttonLogin),
          child: SizedBox(
            height: 50,
            child: Center(
              child: isLoading
                  ? const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              AppColors.surface,
                            ),
                          ),
                        ),
                        SizedBox(width: 12),
                        Text(
                          'Mendaftarkan...',
                          style: AppTextStyles.buttonLarge,
                        ),
                      ],
                    )
                  : const Text(
                      'Daftar',
                      style: AppTextStyles.buttonLarge,
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorBanner(String message) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(AppRadius.inputLogin),
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 1),
            child: Icon(
              Icons.error_outline_rounded,
              color: AppColors.danger,
              size: 18,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.danger,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          InkWell(
            onTap: _registerController.clearError,
            borderRadius: BorderRadius.circular(12),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Icon(
                Icons.close_rounded,
                color: AppColors.danger,
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleRegister() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final session = await _registerController.submitRegister(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted || session == null) return;

    KosToast.show(
      context,
      title: 'Pendaftaran Berhasil',
      message:
          'Akun berhasil dibuat! Silakan masuk menggunakan email dan kata sandi Anda.',
      type: KosToastType.success,
    );

    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.login,
        (_) => false,
      );
    }
  }
}
