import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/utils/formatters.dart';
import '../controllers/room_management_controller.dart';
import '../models/room_model.dart';

/// Badge status kamar sesuai palet warna Figma (`Terisi`, `Kosong`, `Perbaikan`).
class RoomStatusBadge extends StatelessWidget {
  final RoomStatus status;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const RoomStatusBadge({
    super.key,
    required this.status,
    this.borderRadius = AppRadius.badge,
    this.padding = const EdgeInsets.symmetric(horizontal: 10, vertical: 3.5),
  });

  @override
  Widget build(BuildContext context) {
    final (bgColor, textColor) = switch (status) {
      RoomStatus.terisi => (
          AppColors.statusOccupiedBg,
          AppColors.statusOccupiedText,
        ),
      RoomStatus.kosong => (
          AppColors.statusEmptyBg,
          AppColors.statusEmptyText,
        ),
      RoomStatus.perbaikan => (
          AppColors.statusMaintenanceBg,
          AppColors.statusMaintenanceText,
        ),
    };

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Text(
        status.label,
        style: AppTextStyles.badge.copyWith(color: textColor),
      ),
    );
  }
}

/// Baris 3 kartu ringkasan pada `Manajemen Kamar` (`Total Kamar`, `Terisi`, `Kosong`).
class RoomSummaryStrip extends StatelessWidget {
  final int totalCount;
  final int occupiedCount;
  final int emptyCount;
  final RoomFilter activeFilter;
  final ValueChanged<RoomFilter> onSelectFilter;

  const RoomSummaryStrip({
    super.key,
    required this.totalCount,
    required this.occupiedCount,
    required this.emptyCount,
    required this.activeFilter,
    required this.onSelectFilter,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SummaryStatCard(
            iconAsset: AppAssets.icBedRoom,
            label: 'Total Kamar',
            count: totalCount,
            selected: activeFilter == RoomFilter.semua,
            onTap: () => onSelectFilter(RoomFilter.semua),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryStatCard(
            iconAsset: AppAssets.icRoomOccupied,
            label: 'Terisi',
            count: occupiedCount,
            selected: activeFilter == RoomFilter.terisi,
            onTap: () => onSelectFilter(RoomFilter.terisi),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _SummaryStatCard(
            iconAsset: AppAssets.icBedRoom,
            label: 'Kosong',
            count: emptyCount,
            selected: activeFilter == RoomFilter.kosong,
            onTap: () => onSelectFilter(RoomFilter.kosong),
          ),
        ),
      ],
    );
  }
}

class _SummaryStatCard extends StatelessWidget {
  final String iconAsset;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _SummaryStatCard({
    required this.iconAsset,
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(12.5),
        border: Border.all(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.35)
              : Colors.transparent,
          width: 1,
        ),
        boxShadow: AppShadows.summaryCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.5),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.5),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
            child: Column(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: const BoxDecoration(
                    color: AppColors.iconSurfaceAlt,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      iconAsset,
                      width: 20,
                      height: 18,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.custom(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF242823),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '$count',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.kpiMedium,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Kolom pencarian nomor kamar sesuai Figma (`Kolom pencarian kamar` #21:392).
class RoomSearchBar extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;

  const RoomSearchBar({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 47,
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.searchBar),
        boxShadow: AppShadows.roomCard,
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        textInputAction: TextInputAction.search,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: 'Cari nomor kamar...',
          hintStyle: AppTextStyles.body.copyWith(
            color: AppColors.textSearchHint,
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 13,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.textSearchHint,
          ),
          suffixIcon: controller.text.isNotEmpty
              ? IconButton(
                  onPressed: onClear,
                  tooltip: 'Hapus pencarian',
                  icon: const Icon(
                    Icons.close_rounded,
                    size: 18,
                    color: AppColors.textSearchHint,
                  ),
                )
              : null,
        ),
      ),
    );
  }
}

/// Pilihan filter status kamar (`Semua`, `Terisi`, `Kosong`) sesuai Figma.
class RoomFilterTabs extends StatelessWidget {
  final RoomFilter selected;
  final ValueChanged<RoomFilter> onSelected;

  const RoomFilterTabs({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: RoomFilter.values.map((filter) {
        final isActive = filter == selected;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOut,
              height: 36,
              decoration: BoxDecoration(
                color:
                    isActive ? AppColors.primaryAccent : Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.filterPill),
                boxShadow: isActive ? AppShadows.roomCard : const [],
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.filterPill),
                child: InkWell(
                  onTap: () => onSelected(filter),
                  borderRadius: BorderRadius.circular(AppRadius.filterPill),
                  child: Center(
                    child: Text(
                      filter.label,
                      style: AppTextStyles.button.copyWith(
                        color: isActive
                            ? AppColors.surface
                            : AppColors.textFilterInactive,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

/// Kartu item kamar pada daftar `Manajemen Kamar` (`#24:8`).
class RoomListCard extends StatelessWidget {
  final RoomModel room;
  final String? occupantName;
  final VoidCallback onTap;

  const RoomListCard({
    super.key,
    required this.room,
    this.occupantName,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        boxShadow: AppShadows.roomCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.roomCard),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.iconSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      AppAssets.icBedRoom,
                      width: 30,
                      height: 27,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              room.roomNumber,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.sectionTitle,
                            ),
                          ),
                          const SizedBox(width: 10),
                          RoomStatusBadge(status: room.status),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${rupiahCompact(room.monthlyPrice)}/bulan',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.bodySemiBold.copyWith(
                          color: const Color(0xFF242C27),
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            size: 14,
                            color: AppColors.textSearchHint,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              occupantName != null && occupantName!.isNotEmpty
                                  ? occupantName!
                                  : 'Belum ada penghuni',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.bodyLarge.copyWith(
                                color: const Color(0xFF48504A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  size: 20,
                  color: AppColors.textSearchHint,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Header bersama untuk halaman `Manajemen Kamar` dan `Detail Kamar`.
class RoomScreenTopBar extends StatelessWidget {
  final bool showBackButton;
  final int notificationCount;
  final VoidCallback? onBack;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const RoomScreenTopBar({
    super.key,
    this.showBackButton = false,
    this.notificationCount = 0,
    this.onBack,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (showBackButton) ...[
          Material(
            color: AppColors.surface.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              onTap: onBack ?? () => Navigator.maybePop(context),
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
          width: 28,
          height: 35,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        const Text(
          'KosManage',
          style: AppTextStyles.appBarBrand,
        ),
        const Spacer(),
        Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: AppColors.surfaceBell,
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onNotificationTap,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  width: 39,
                  height: 39,
                  child: Center(
                    child: Image.asset(
                      AppAssets.icBell,
                      width: 17,
                      height: 22,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
            ),
            if (notificationCount > 0)
              Positioned(
                top: 0,
                right: 0,
                child: Container(
                  width: 10.5,
                  height: 10.5,
                  decoration: const BoxDecoration(
                    color: AppColors.dangerNotification,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(width: 12),
        Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onProfileTap,
            customBorder: const CircleBorder(),
            child: Image.asset(
              AppAssets.avatarProfile,
              width: 41,
              height: 41,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ],
    );
  }
}

/// Skeleton loader untuk daftar kamar saat pemuatan awal.
class RoomListSkeleton extends StatelessWidget {
  const RoomListSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List.generate(3, (index) {
        return Padding(
          padding: EdgeInsets.only(bottom: index < 2 ? 10 : 0),
          child: Container(
            height: 84,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: BorderRadius.circular(AppRadius.roomCard),
              boxShadow: AppShadows.roomCard,
            ),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: AppColors.iconSurface,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 110,
                        height: 16,
                        decoration: BoxDecoration(
                          color: AppColors.border,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        width: 150,
                        height: 12,
                        decoration: BoxDecoration(
                          color: AppColors.border.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}
