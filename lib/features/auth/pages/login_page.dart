// lib/features/auth/pages/login_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/utils/validators.dart';
import '../controllers/login_controller.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  late final LoginController _loginController;

  static const Color _inputIconColor = Color(0xFF6B7873);

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<LoginController>()) {
      Get.delete<LoginController>(force: true);
    }
    _loginController = Get.put<LoginController>(LoginController());
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    if (Get.isRegistered<LoginController>()) {
      Get.delete<LoginController>();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.loginBackgroundGradient,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildBackgroundMotifs(),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.only(bottom: keyboardInset),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final isKeyboardOpen = keyboardInset > 0;

                    return SingleChildScrollView(
                      physics: isKeyboardOpen
                          ? const ClampingScrollPhysics()
                          : const NeverScrollableScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 16,
                      ),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 32).clamp(
                            0.0,
                            double.infinity,
                          ),
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 400),
                            child: Form(
                              key: _formKey,
                              child: Obx(
                                () => Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    _buildBrandHeader(),
                                    const SizedBox(height: 22),
                                    const Text(
                                      'Selamat datang kembali',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.heading,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Masuk untuk mengelola kos Anda',
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.body.copyWith(
                                        color: AppColors.textSubtitleLogin,
                                        letterSpacing: -0.42,
                                      ),
                                    ),
                                    const SizedBox(height: 24),
                                    if (_loginController.errorMessage !=
                                        null) ...[
                                      _buildErrorBanner(
                                        _loginController.errorMessage!,
                                      ),
                                      const SizedBox(height: 14),
                                    ],
                                    _buildFieldLabel('Email'),
                                    const SizedBox(height: 6),
                                    _buildStyledInput(
                                      controller: _emailController,
                                      hintText: 'nama@email.com',
                                      prefixIcon: Icons.mail_outline_rounded,
                                      keyboardType: TextInputType.emailAddress,
                                      textInputAction: TextInputAction.next,
                                      autofillHints: const [
                                        AutofillHints.email,
                                      ],
                                      enabled: !_loginController.isLoading,
                                      validator: Validators.email,
                                      onChanged: (_) =>
                                          _loginController.clearError(),
                                    ),
                                    const SizedBox(height: 14),
                                    _buildFieldLabel('Kata Sandi'),
                                    const SizedBox(height: 6),
                                    _buildStyledInput(
                                      controller: _passwordController,
                                      hintText: 'Masukkan kata sandi',
                                      prefixIcon: Icons.lock_outline_rounded,
                                      obscureText:
                                          _loginController.obscurePassword,
                                      textInputAction: TextInputAction.done,
                                      autofillHints: const [
                                        AutofillHints.password,
                                      ],
                                      enabled: !_loginController.isLoading,
                                      validator: Validators.password,
                                      onChanged: (_) =>
                                          _loginController.clearError(),
                                      onFieldSubmitted: (_) => _handleLogin(),
                                      suffixIcon: IconButton(
                                        onPressed: _loginController.isLoading
                                            ? null
                                            : _loginController
                                                .togglePasswordVisibility,
                                        tooltip:
                                            _loginController.obscurePassword
                                                ? 'Tampilkan kata sandi'
                                                : 'Sembunyikan kata sandi',
                                        icon: Icon(
                                          _loginController.obscurePassword
                                              ? Icons.visibility_outlined
                                              : Icons.visibility_off_outlined,
                                          size: 22,
                                          color: _inputIconColor,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: InkWell(
                                        onTap: _loginController.isLoading
                                            ? null
                                            : _showForgotPasswordDialog,
                                        borderRadius: BorderRadius.circular(6),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 4,
                                            vertical: 4,
                                          ),
                                          child: Text(
                                            'Lupa kata sandi?',
                                            style: AppTextStyles.custom(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                              color: AppColors.link,
                                              letterSpacing: -0.39,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    _buildLoginButton(),
                                    const SizedBox(height: 16),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Belum punya akun? ',
                                          style: AppTextStyles.custom(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w400,
                                            color: AppColors.textFooterLogin,
                                            letterSpacing: -0.39,
                                          ),
                                        ),
                                        InkWell(
                                          onTap: _loginController.isLoading
                                              ? null
                                              : () {
                                                  Navigator.pushNamed(
                                                    context,
                                                    AppRoutes.register,
                                                  );
                                                },
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 2,
                                              vertical: 2,
                                            ),
                                            child: Text(
                                              'Daftar sekarang',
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
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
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
          width: 96,
          height: 118,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 4),
        const Text(
          'KosManage',
          textAlign: TextAlign.center,
          style: AppTextStyles.brandWordmark,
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

  Widget _buildLoginButton() {
    final isLoading = _loginController.isLoading;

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
          onTap: isLoading ? null : _handleLogin,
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
                          'Memproses...',
                          style: AppTextStyles.buttonLarge,
                        ),
                      ],
                    )
                  : const Text(
                      'Masuk',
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
            onTap: _loginController.clearError,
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

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) return;

    final session = await _loginController.submitLogin(
      email: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (!mounted || session == null) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.dashboard,
      (_) => false,
    );
  }

  Future<void> _showForgotPasswordDialog() async {
    FocusScope.of(context).unfocus();

    final openRegister = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Lupa Kata Sandi'),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pengaturan ulang kata sandi dilakukan melalui admin pengelola kos.',
                style: AppTextStyles.body,
              ),
              SizedBox(height: 10),
              Text(
                'Silakan hubungi admin untuk memperbarui kata sandi akun Anda, atau buat akun baru jika belum terdaftar.',
                style: AppTextStyles.caption,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Daftar Akun'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Mengerti'),
            ),
          ],
        );
      },
    );

    if (openRegister == true && mounted) {
      Navigator.pushNamed(context, AppRoutes.register);
    }
  }
}
