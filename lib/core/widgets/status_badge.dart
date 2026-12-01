// lib/core/widgets/status_badge.dart

import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

/// Lencana status konsisten dengan palet warna Figma KosManage.
class StatusBadge extends StatelessWidget {
  final String status;

  const StatusBadge(
    this.status, {
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();

    final (background, foreground) = switch (normalized) {
      'terisi' || 'aktif' || 'lunas' || 'selesai' => (
          AppColors.statusOccupiedBg,
          AppColors.statusOccupiedText,
        ),
      'kosong' || 'belum bayar' || 'menunggu' || 'diproses' => (
          AppColors.statusEmptyBg,
          AppColors.statusEmptyText,
        ),
      'perbaikan' => (
          AppColors.statusMaintenanceBg,
          AppColors.statusMaintenanceText,
        ),
      'terlambat' => (
          const Color(0xFFFCE8E6),
          const Color(0xFFC72929),
        ),
      'keluar' => (
          const Color(0xFFE4E4E2),
          const Color(0xFF48504A),
        ),
      _ => (
          AppColors.chipSurface,
          AppColors.primary,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppRadius.badgeMedium),
      ),
      child: Text(
        status,
        style: AppTextStyles.caption.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
