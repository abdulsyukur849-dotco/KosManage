import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/utils/formatters.dart';
import '../../payments/models/payment_model.dart';
import '../models/dashboard_summary_model.dart';

/// Header KosManage pada halaman Dashboard (`Header KosManage` #10:4).
class DashboardHeader extends StatelessWidget {
  final String profileName;
  final DateTime selectedPeriod;
  final int notificationCount;
  final VoidCallback onNotificationTap;
  final VoidCallback onProfileTap;
  final VoidCallback onPeriodTap;

  const DashboardHeader({
    super.key,
    required this.profileName,
    required this.selectedPeriod,
    required this.notificationCount,
    required this.onNotificationTap,
    required this.onProfileTap,
    required this.onPeriodTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris atas: Logo + KosManage | Lonceng notifikasi + Foto profil
        Row(
          children: [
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
        ),
        const SizedBox(height: 16),
        // Baris sapaan + pemilih bulan
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    timeGreeting(),
                    style: AppTextStyles.greeting,
                  ),
                  Text(
                    profileName.isEmpty ? 'Pengelola Kos' : profileName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.appBarBrand.copyWith(
                      color: AppColors.headerTitleCream,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Material(
              color: AppColors.surface.withValues(alpha: 0.25),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.monthPill),
                side: BorderSide(
                  color: AppColors.surface.withValues(alpha: 0.18),
                  width: 1,
                ),
              ),
              child: InkWell(
                onTap: onPeriodTap,
                borderRadius: BorderRadius.circular(AppRadius.monthPill),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        shortMonthLabel(selectedPeriod),
                        style: AppTextStyles.captionSmall.copyWith(
                          color: AppColors.surface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 15,
                        color: AppColors.surface,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Kartu "Ringkasan Saldo Bulanan" (`#10:20`).
class MonthlyBalanceCard extends StatelessWidget {
  final DashboardSummaryModel summary;
  final VoidCallback? onTap;

  const MonthlyBalanceCard({
    super.key,
    required this.summary,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.balanceCard),
        boxShadow: AppShadows.balanceCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.balanceCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.balanceCard),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Saldo Bersih Bulan Ini',
                  style: AppTextStyles.captionSmall,
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    rupiahCompact(summary.netBalance),
                    style: AppTextStyles.kpiLarge,
                  ),
                ),
                const SizedBox(height: 12),
                const Divider(
                  height: 1,
                  thickness: 1,
                  color: AppColors.dividerSummary,
                ),
                const SizedBox(height: 10),
                IntrinsicHeight(
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pemasukan',
                              style: AppTextStyles.captionSmall,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      rupiahCompact(summary.totalIncome),
                                      style: AppTextStyles.amountSmall,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.north_east_rounded,
                                  size: 14,
                                  color: AppColors.secondary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const VerticalDivider(
                        width: 24,
                        thickness: 1,
                        color: AppColors.dividerVertical,
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Pengeluaran',
                              style: AppTextStyles.captionSmall,
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Flexible(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      rupiahCompact(summary.totalExpense),
                                      style: AppTextStyles.amountSmall.copyWith(
                                        color: AppColors.expenseText,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                const Icon(
                                  Icons.south_east_rounded,
                                  size: 14,
                                  color: AppColors.expenseText,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bagian "Aksi Cepat" dengan 4 tombol shortcut (`#10:37`).
class QuickActionsSection extends StatelessWidget {
  final VoidCallback onAddBill;
  final VoidCallback onAddTenant;
  final VoidCallback onComplaints;
  final VoidCallback onAddExpense;

  const QuickActionsSection({
    super.key,
    required this.onAddBill,
    required this.onAddTenant,
    required this.onComplaints,
    required this.onAddExpense,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Aksi Cepat',
          style: AppTextStyles.caption.copyWith(
            color: const Color(0xFF171D18),
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            _QuickActionTile(
              iconAsset: AppAssets.icQuickBill,
              label: '+ Tagihan',
              onTap: onAddBill,
            ),
            _QuickActionTile(
              iconAsset: AppAssets.icQuickTenant,
              label: '+ Penghuni',
              onTap: onAddTenant,
            ),
            _QuickActionTile(
              iconAsset: AppAssets.icQuickComplaint,
              label: 'Keluhan',
              onTap: onComplaints,
            ),
            _QuickActionTile(
              iconAsset: AppAssets.icQuickExpense,
              label: 'Catat Biaya',
              onTap: onAddExpense,
            ),
          ],
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final String iconAsset;
  final String label;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.iconAsset,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.card),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Column(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(AppRadius.quickAction),
                  boxShadow: AppShadows.quickAction,
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  iconAsset,
                  width: 46,
                  height: 46,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: AppTextStyles.captionSmall.copyWith(
                  color: const Color(0xFF151A16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu "Okupansi" dengan diagram cincin donat interaktif (`#10:61`).
/// Ketuk kartu untuk langsung berpindah ke halaman `Manajemen Kamar`.
class OccupancyCard extends StatelessWidget {
  final DashboardSummaryModel summary;
  final VoidCallback onTap;

  const OccupancyCard({
    super.key,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardCompact),
        boxShadow: AppShadows.dashboardCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.cardCompact),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.cardCompact),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 12, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Okupansi',
                  style: AppTextStyles.cardHeadingSmall,
                ),
                const SizedBox(height: 6),
                Center(
                  child: SizedBox(
                    width: 96,
                    height: 96,
                    child: CustomPaint(
                      painter: _OccupancyRingPainter(
                        progress: summary.occupancyRate,
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${summary.occupancyPercent}%',
                              style: AppTextStyles.kpiOccupancy,
                            ),
                            Text(
                              '${summary.occupiedRooms}/${summary.totalRooms} Kamar',
                              style: AppTextStyles.captionSmall.copyWith(
                                color: const Color(0xFF252825),
                                fontSize: 10.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: _LegendDot(
                        color: AppColors.secondary,
                        label: '${summary.occupiedRooms} Terisi',
                      ),
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: _LegendDot(
                        color: AppColors.chartTrack,
                        label: '${summary.emptyRooms} Kosong',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _LegendDot({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.micro.copyWith(
              color: const Color(0xFF434843),
              fontSize: 10.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _OccupancyRingPainter extends CustomPainter {
  final double progress;

  const _OccupancyRingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 8.5;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = AppColors.chartTrack
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    canvas.drawCircle(center, radius, trackPaint);

    final clamped = progress.clamp(0.0, 1.0);
    if (clamped <= 0) return;

    final activePaint = Paint()
      ..color = AppColors.secondary
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * clamped,
      false,
      activePaint,
    );
  }

  @override
  bool shouldRepaint(covariant _OccupancyRingPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

/// Kartu "Belum Lunas (N)" (`#10:72`).
class UnpaidSummaryCard extends StatelessWidget {
  final List<PaymentModel> unpaidPayments;
  final VoidCallback onTapCard;
  final ValueChanged<PaymentModel> onRemindTenant;

  const UnpaidSummaryCard({
    super.key,
    required this.unpaidPayments,
    required this.onTapCard,
    required this.onRemindTenant,
  });

  @override
  Widget build(BuildContext context) {
    final preview = unpaidPayments.take(2).toList();

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.cardCompact),
        boxShadow: AppShadows.dashboardCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.cardCompact),
        child: InkWell(
          onTap: onTapCard,
          borderRadius: BorderRadius.circular(AppRadius.cardCompact),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 11, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Belum Lunas (${unpaidPayments.length})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardHeadingSmall,
                ),
                const SizedBox(height: 6),
                if (preview.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 26),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.check_circle_outline_rounded,
                            color: AppColors.secondary,
                            size: 28,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Semua tagihan lunas',
                            textAlign: TextAlign.center,
                            style: AppTextStyles.captionSmall.copyWith(
                              color: AppColors.textMuted,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ...List.generate(preview.length, (index) {
                    final payment = preview[index];
                    final status = payment.effectiveStatus();
                    final isLate = status == PaymentStatus.terlambat;

                    return Column(
                      children: [
                        if (index > 0)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 6),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.dividerWarm,
                            ),
                          ),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    payment.fullName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.cardHeadingSmall
                                        .copyWith(
                                      color: const Color(0xFF171A17),
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    'Kamar ${payment.roomNumber} · ${rupiahCompact(payment.amount)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.captionSmall.copyWith(
                                      color: const Color(0xFF424742),
                                      fontSize: 11,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: [
                                      Container(
                                        width: 5.5,
                                        height: 5.5,
                                        decoration: BoxDecoration(
                                          color: isLate
                                              ? AppColors.danger
                                              : AppColors.warning,
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Flexible(
                                        child: Text(
                                          isLate ? 'Terlambat' : 'Belum bayar',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.micro.copyWith(
                                            color: const Color(0xFF434843),
                                            fontSize: 10.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 6),
                            Material(
                              color: AppColors.reminderBg,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.iconBox),
                              child: InkWell(
                                onTap: () => onRemindTenant(payment),
                                borderRadius:
                                    BorderRadius.circular(AppRadius.iconBox),
                                child: const SizedBox(
                                  width: 26,
                                  height: 26,
                                  child: Icon(
                                    Icons.notifications_none_rounded,
                                    size: 15,
                                    color: Color(0xFF424742),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Bagian "Aktivitas Terbaru" (`#10:91`).
class RecentActivitySection extends StatelessWidget {
  final List<DashboardActivityItem> activities;
  final VoidCallback onSeeAll;
  final ValueChanged<DashboardActivityItem> onTapItem;

  const RecentActivitySection({
    super.key,
    required this.activities,
    required this.onSeeAll,
    required this.onTapItem,
  });

  @override
  Widget build(BuildContext context) {
    final preview = activities.take(3).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Aktivitas Terbaru',
                style: AppTextStyles.custom(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  height: 19 / 14.5,
                  color: AppColors.textCardSmall,
                ),
              ),
            ),
            InkWell(
              onTap: onSeeAll,
              borderRadius: BorderRadius.circular(6),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Semua',
                      style: AppTextStyles.custom(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        height: 17 / 12.5,
                        color: const Color(0xFF232823),
                      ),
                    ),
                    const SizedBox(width: 2),
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 16,
                      color: Color(0xFF232823),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.cardCompact),
            border: Border.all(
              color: AppColors.borderSubtle,
              width: 0.7,
            ),
            boxShadow: AppShadows.dashboardCard,
          ),
          child: preview.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 20,
                  ),
                  child: Center(
                    child: Text(
                      'Belum ada aktivitas pembayaran atau keluhan terbaru.',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.caption,
                    ),
                  ),
                )
              : Column(
                  children: List.generate(preview.length, (index) {
                    final item = preview[index];
                    final isPayment =
                        item.type == DashboardActivityType.paymentReceived;
                    final timeText = relativeActivityTime(item.timestamp);

                    return Column(
                      children: [
                        if (index > 0)
                          const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Divider(
                              height: 1,
                              thickness: 1,
                              color: AppColors.dividerWarm,
                            ),
                          ),
                        InkWell(
                          onTap: () => onTapItem(item),
                          borderRadius: BorderRadius.vertical(
                            top: index == 0
                                ? const Radius.circular(AppRadius.cardCompact)
                                : Radius.zero,
                            bottom: index == preview.length - 1
                                ? const Radius.circular(AppRadius.cardCompact)
                                : Radius.zero,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 11,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Container(
                                  width: 26,
                                  height: 26,
                                  decoration: BoxDecoration(
                                    color: isPayment
                                        ? AppColors.activityPaymentBg
                                        : AppColors.dangerLight,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    isPayment
                                        ? Icons.check_circle_outline_rounded
                                        : Icons.notifications_active_outlined,
                                    size: 15,
                                    color: isPayment
                                        ? AppColors.primaryMedium
                                        : AppColors.danger,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    item.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption.copyWith(
                                      color: const Color(0xFF202520),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    if (isPayment && item.amount != null)
                                      Text(
                                        '+${rupiahCompact(item.amount)}',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.success,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      )
                                    else if (item.isNewBadge)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 1.5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.dangerBadge,
                                          borderRadius: BorderRadius.circular(
                                            AppRadius.badgeSmall,
                                          ),
                                        ),
                                        child: Text(
                                          'Baru',
                                          style: AppTextStyles.micro.copyWith(
                                            color: AppColors.surface,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                    if (timeText.isNotEmpty) ...[
                                      const SizedBox(height: 2),
                                      Text(
                                        timeText,
                                        style:
                                            AppTextStyles.captionSmall.copyWith(
                                          color: const Color(0xFF303630),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    );
                  }),
                ),
        ),
      ],
    );
  }
}

/// Banner error inline dengan tombol Coba Lagi pada halaman Dashboard.
class DashboardErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const DashboardErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.dangerLight,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.danger.withValues(alpha: 0.35),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            color: AppColors.danger,
            size: 20,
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
          TextButton(
            onPressed: onRetry,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.danger,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: const Size(0, 32),
            ),
            child: const Text('Coba Lagi'),
          ),
        ],
      ),
    );
  }
}
