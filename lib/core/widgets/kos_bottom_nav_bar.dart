import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../constants/app_assets.dart';

/// Item definisi menu navigasi bawah KosManage.
class KosNavItem {
  final String label;
  final String iconAsset;

  const KosNavItem({
    required this.label,
    required this.iconAsset,
  });
}

/// Bottom Navigation Bar sesuai desain Figma (`Menu Bawah` #8:2).
///
/// Menampilkan 5 menu utama (`Beranda`, `Kamar`, `Penghuni`, `Keuangan`, `Lainnya`)
/// dengan latar putih membulat di atas dan pill aktif `#D5E4DA` (`borderRadius: 28`).
class KosBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const KosBottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  static const List<KosNavItem> items = [
    KosNavItem(label: 'Beranda', iconAsset: AppAssets.icNavHome),
    KosNavItem(label: 'Kamar', iconAsset: AppAssets.icNavRoom),
    KosNavItem(label: 'Penghuni', iconAsset: AppAssets.icNavTenant),
    KosNavItem(label: 'Keuangan', iconAsset: AppAssets.icNavFinance),
    KosNavItem(label: 'Lainnya', iconAsset: AppAssets.icNavMore),
  ];

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).padding.bottom;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.card),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryDeep.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(10, 7, 10, 9 + bottomInset),
      child: Row(
        children: List.generate(items.length, (index) {
          final item = items[index];
          final isSelected = index == currentIndex;
          final activeColor = isSelected
              ? AppColors.primaryMedium
              : AppColors.textNavInactive;

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 1),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onTap(index),
                  borderRadius: BorderRadius.circular(AppRadius.navPill),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    curve: Curves.easeOut,
                    height: 56,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppColors.navActiveBg
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(AppRadius.navPill),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Image.asset(
                          item.iconAsset,
                          width: 23,
                          height: 23,
                          color: activeColor,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          item.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.navLabel.copyWith(
                            color: activeColor,
                            fontWeight: isSelected
                                ? FontWeight.w600
                                : FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
