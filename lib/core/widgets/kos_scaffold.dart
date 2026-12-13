import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../app/theme/app_theme.dart';
import '../constants/app_assets.dart';

/// Kerangka halaman bersama bergaya KosManage Figma (header gradien `#176B5B`
/// dengan tombol kembali membulat, logo putih, judul `#FAF8EC`, dan konten
/// scrollable di atas latar `#F6F8F7`).
class KosScaffold extends StatelessWidget {
  final String title;
  final String? subtitle;
  final int? navigationIndex;
  final Widget child;
  final Widget? floatingActionButton;
  final Future<void> Function()? onRefresh;
  final List<Widget>? actions;
  final EdgeInsetsGeometry? contentPadding;

  const KosScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.navigationIndex,
    required this.child,
    this.floatingActionButton,
    this.onRefresh,
    this.actions,
    this.contentPadding,
  });

  @override
  Widget build(BuildContext context) {
    final canPop = Navigator.canPop(context);
    final hasFab = floatingActionButton != null;

    final scrollView = SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: contentPadding ??
          EdgeInsets.fromLTRB(16, 4, 16, hasFab ? 96 : 28),
      child: child,
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppTheme.lightStatusBarStyle,
      child: Scaffold(
        backgroundColor: AppColors.background,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 235,
            child: Container(
              decoration: const BoxDecoration(
                gradient: AppColors.detailHeaderGradient,
              ),
            ),
          ),
          Positioned(
            top: 460,
            right: -12,
            width: 72,
            height: 140,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.14,
                child: Image.asset(
                  AppAssets.bgBranchMidRight,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (canPop) ...[
                            Material(
                              color: AppColors.surface.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(10),
                              child: InkWell(
                                onTap: () => Navigator.maybePop(context),
                                borderRadius: BorderRadius.circular(10),
                                child: const SizedBox(
                                  width: 36,
                                  height: 36,
                                  child: Icon(
                                    Icons.arrow_back_rounded,
                                    color: AppColors.surface,
                                    size: 20,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Image.asset(
                            AppAssets.logoWhite,
                            width: 26,
                            height: 32,
                            fit: BoxFit.contain,
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            'KosManage',
                            style: AppTextStyles.appBarBrand,
                          ),
                          const Spacer(),
                          ...?actions,
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        title,
                        style: AppTextStyles.pageTitle.copyWith(fontSize: 24),
                      ),
                      if (subtitle != null && subtitle!.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          subtitle!,
                          style: AppTextStyles.body.copyWith(
                            color: AppColors.surface.withValues(alpha: 0.92),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Expanded(
                  child: onRefresh != null
                      ? RefreshIndicator(
                          color: AppColors.primary,
                          backgroundColor: AppColors.surface,
                          onRefresh: onRefresh!,
                          child: scrollView,
                        )
                      : scrollView,
                ),
              ],
            ),
          ),
        ],
      ),
        floatingActionButton: floatingActionButton,
      ),
    );
  }
}
