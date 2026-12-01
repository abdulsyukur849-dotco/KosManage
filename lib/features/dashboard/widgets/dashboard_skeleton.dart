import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';

/// Skeleton loader animasi halus yang meniru struktur kartu Dashboard Figma
/// saat data pertama kali dimuat dari backend PHP.
class DashboardSkeleton extends StatefulWidget {
  const DashboardSkeleton({super.key});

  @override
  State<DashboardSkeleton> createState() => _DashboardSkeletonState();
}

class _DashboardSkeletonState extends State<DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.38, end: 0.85).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, _) {
        final placeholderColor =
            AppColors.border.withValues(alpha: _opacity.value);

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Skeleton Kartu Saldo Bulanan
            Container(
              height: 136,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.balanceCard),
                boxShadow: AppShadows.balanceCard,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _box(120, 12, placeholderColor),
                  const SizedBox(height: 10),
                  _box(180, 26, placeholderColor),
                  const Spacer(),
                  const Divider(height: 1, color: AppColors.dividerSummary),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(child: _box(90, 16, placeholderColor)),
                      const SizedBox(width: 24),
                      Expanded(child: _box(90, 16, placeholderColor)),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Skeleton Aksi Cepat
            _box(76, 12, AppColors.surface.withValues(alpha: 0.45)),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: List.generate(4, (_) {
                return Expanded(
                  child: Column(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: AppColors.surface
                              .withValues(alpha: _opacity.value),
                          borderRadius:
                              BorderRadius.circular(AppRadius.quickAction),
                        ),
                      ),
                      const SizedBox(height: 6),
                      _box(50, 10, placeholderColor),
                    ],
                  ),
                );
              }),
            ),
            const SizedBox(height: 18),
            // Skeleton Baris 2 Kolom (Okupansi & Belum Lunas)
            Row(
              children: [
                Expanded(
                  flex: 44,
                  child: Container(
                    height: 158,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppRadius.cardCompact),
                      boxShadow: AppShadows.dashboardCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _box(68, 12, placeholderColor),
                        const Spacer(),
                        Center(
                          child: Container(
                            width: 82,
                            height: 82,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: placeholderColor,
                                width: 8,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                        _box(100, 10, placeholderColor),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  flex: 56,
                  child: Container(
                    height: 158,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius:
                          BorderRadius.circular(AppRadius.cardCompact),
                      boxShadow: AppShadows.dashboardCard,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _box(96, 12, placeholderColor),
                        const SizedBox(height: 14),
                        _box(120, 12, placeholderColor),
                        const SizedBox(height: 6),
                        _box(140, 10, placeholderColor),
                        const Spacer(),
                        const Divider(height: 1, color: AppColors.dividerWarm),
                        const SizedBox(height: 10),
                        _box(110, 12, placeholderColor),
                        const SizedBox(height: 6),
                        _box(130, 10, placeholderColor),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            // Skeleton Aktivitas Terbaru
            _box(120, 14, placeholderColor),
            const SizedBox(height: 10),
            Container(
              height: 114,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.cardCompact),
                boxShadow: AppShadows.dashboardCard,
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _box(double.infinity, 20, placeholderColor),
                  const Divider(height: 1, color: AppColors.dividerWarm),
                  _box(double.infinity, 20, placeholderColor),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _box(double width, double height, Color color) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
    );
  }
}
