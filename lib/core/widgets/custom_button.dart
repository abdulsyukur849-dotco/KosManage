import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

/// Tombol terpusat KosManage sesuai gaya tombol Figma (`borderRadius: 14`,
/// tinggi `48`, warna utama `#176B5B`, variasi outlined, hangat, dan danger).
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool? loading;
  final IconData? icon;
  final bool outlined;
  final bool warm;
  final bool danger;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.loading,
    this.icon,
    this.outlined = false,
    this.warm = false,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final showLoading = loading ?? isLoading;
    final disabled = showLoading || onPressed == null;

    if (danger) {
      return Container(
        height: 46,
        decoration: BoxDecoration(
          color: const Color(0xFFFCE8E6),
          borderRadius: BorderRadius.circular(AppRadius.button),
          border: Border.all(
            color: const Color(0xFFF3C6C2),
            width: 1,
          ),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: InkWell(
            onTap: disabled ? null : onPressed,
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: Center(
              child: _buildChild(
                showLoading: showLoading,
                color: const Color(0xFFC72929),
              ),
            ),
          ),
        ),
      );
    }

    if (warm || outlined) {
      final bg = warm ? AppColors.emptyActionBg : AppColors.surface;
      final borderColor =
          warm ? AppColors.emptyActionBorder : AppColors.border;
      final fg = warm ? AppColors.statusEmptyText : AppColors.primary;

      return Container(
        height: 46,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppRadius.button),
          border: Border.all(color: borderColor, width: 1),
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: InkWell(
            onTap: disabled ? null : onPressed,
            borderRadius: BorderRadius.circular(AppRadius.button),
            child: Center(
              child: _buildChild(showLoading: showLoading, color: fg),
            ),
          ),
        ),
      );
    }

    return DecoratedBox(
      decoration: BoxDecoration(
        color: disabled
            ? AppColors.primary.withValues(alpha: 0.6)
            : AppColors.primary,
        borderRadius: BorderRadius.circular(AppRadius.button),
        boxShadow: disabled ? const [] : AppShadows.primaryButton,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.button),
        child: InkWell(
          onTap: disabled ? null : onPressed,
          borderRadius: BorderRadius.circular(AppRadius.button),
          child: SizedBox(
            height: 48,
            child: Center(
              child: _buildChild(
                showLoading: showLoading,
                color: AppColors.surface,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildChild({
    required bool showLoading,
    required Color color,
  }) {
    if (showLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2.2,
          valueColor: AlwaysStoppedAnimation<Color>(color),
        ),
      );
    }

    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 8),
          Text(
            text,
            style: AppTextStyles.button.copyWith(color: color),
          ),
        ],
      );
    }

    return Text(
      text,
      style: AppTextStyles.button.copyWith(color: color),
    );
  }
}
