import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/controllers/feature_controller.dart';
import '../../../core/models/app_record.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feature_pages.dart';
import '../../../core/widgets/kos_toast.dart';
import '../../dashboard/widgets/dashboard_cards.dart';
import '../../rooms/widgets/room_widgets.dart';
import '../controllers/finance_controller.dart';

/// Halaman `Keuangan` sesuai desain Figma (`#1:7`), konsisten dengan
/// `Beranda`, `Manajemen Kamar`, dan `Manajemen Penghuni`.
class KeuanganPage extends StatefulWidget {
  final bool showBackButton;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const KeuanganPage({
    super.key,
    this.showBackButton = false,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  State<KeuanganPage> createState() => _KeuanganPageState();
}

class _KeuanganPageState extends State<KeuanganPage> {
  late final FinanceController _controller;
  String? _controllerTag;

  @override
  void initState() {
    super.initState();
    _controllerTag = widget.showBackButton
        ? 'finance-standalone-${identityHashCode(this)}'
        : null;
    if (Get.isRegistered<FinanceController>(tag: _controllerTag)) {
      Get.delete<FinanceController>(tag: _controllerTag, force: true);
    }
    _controller = Get.put<FinanceController>(
      FinanceController(),
      tag: _controllerTag,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadIfEmpty();
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<FinanceController>(tag: _controllerTag)) {
      Get.delete<FinanceController>(tag: _controllerTag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: Obx(() {
          return Container(
            decoration: const BoxDecoration(
              gradient: AppColors.mainScreenGradient,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                _buildBackgroundMotifs(),
                SafeArea(
                  bottom: false,
                  child: Stack(
                    children: [
                      RefreshIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        onRefresh: _controller.refreshData,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.fromLTRB(
                            16,
                            14,
                            16,
                            96 + MediaQuery.paddingOf(context).bottom,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              RoomScreenTopBar(
                                showBackButton: widget.showBackButton,
                                notificationCount:
                                    _controller.notificationCount,
                                onNotificationTap: widget.onNotificationTap ??
                                    _showDefaultNotificationInfo,
                                onProfileTap: widget.onProfileTap,
                              ),
                              const SizedBox(height: 16),
                              _buildTitleAndPeriod(),
                              const SizedBox(height: 16),
                              if (_controller.error != null) ...[
                                DashboardErrorBanner(
                                  message: _controller.error!,
                                  onRetry: _controller.refreshData,
                                ),
                                const SizedBox(height: 14),
                              ],
                              _buildIncomeExpenseRow(),
                              const SizedBox(height: 14),
                              _buildNetBalanceCard(),
                              const SizedBox(height: 16),
                              _buildFinanceMenuCard(),
                              const SizedBox(height: 16),
                              _buildTrendChartCard(),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: _buildAddTransactionButton(),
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
            child: Opacity(
              opacity: 0.35,
              child: Image.asset(
                AppAssets.bgHouseMotifs,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0.35,
              child: Image.asset(
                AppAssets.bgBotanicalMotifs,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 260,
            right: -10,
            width: 64,
            height: 132,
            child: Opacity(
              opacity: 0.38,
              child: Image.asset(
                AppAssets.bgBranchMidRight,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: 520,
            left: -10,
            width: 63,
            height: 103,
            child: Opacity(
              opacity: 0.38,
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

  Widget _buildTitleAndPeriod() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Keuangan',
                style: AppTextStyles.pageTitle,
              ),
              const SizedBox(height: 2),
              Text(
                'Pantau pemasukan dan pengeluaran kos',
                style: AppTextStyles.bodyLarge.copyWith(
                  color: AppColors.surface,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Material(
          color: AppColors.surface.withValues(alpha: 0.22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: BorderSide(
              color: AppColors.surface.withValues(alpha: 0.18),
              width: 1,
            ),
          ),
          child: InkWell(
            onTap: _showPeriodPickerSheet,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    shortMonthLabel(_controller.selectedPeriod),
                    style: AppTextStyles.custom(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.surface,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 16,
                    color: AppColors.surface,
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildIncomeExpenseRow() {
    return Row(
      children: [
        Expanded(
          child: _FinanceStatCard(
            icon: Icons.south_west_rounded,
            iconBg: AppColors.statusOccupiedBg,
            iconColor: const Color(0xFF007C53),
            label: 'Pemasukan',
            amount: rupiahCompact(_controller.totalIncome),
            amountColor: const Color(0xFF007C53),
            onTap: _openIncomeHistory,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _FinanceStatCard(
            icon: Icons.north_east_rounded,
            iconBg: AppColors.statusMaintenanceBg,
            iconColor: const Color(0xFFEF3B40),
            label: 'Pengeluaran',
            amount: rupiahCompact(_controller.totalExpense),
            amountColor: const Color(0xFFEF3B40),
            onTap: _openExpenseHistory,
          ),
        ),
      ],
    );
  }

  Widget _buildNetBalanceCard() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        boxShadow: AppShadows.roomCard,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFE1EED9),
          borderRadius: BorderRadius.circular(AppRadius.button),
        ),
        child: Row(
          children: [
            Container(
              width: 45,
              height: 45,
              decoration: const BoxDecoration(
                color: Color(0xFFD5E4C9),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.account_balance_wallet_outlined,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Saldo Bersih',
                    style: AppTextStyles.cardTitle.copyWith(
                      color: AppColors.textHeading,
                    ),
                  ),
                  const SizedBox(height: 2),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      rupiahCompact(_controller.netBalance),
                      style: AppTextStyles.custom(
                        fontSize: 24,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF14271F),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFinanceMenuCard() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        boxShadow: AppShadows.roomCard,
      ),
      child: Column(
        children: [
          _FinanceMenuRow(
            icon: Icons.receipt_long_outlined,
            iconBg: const Color(0xFFE1F0E5),
            iconColor: AppColors.primary,
            title: 'Riwayat Pemasukan',
            trailingBadge: _controller.unpaidCountTotal > 0
                ? '${_controller.unpaidCountTotal} belum lunas'
                : null,
            onTap: _openIncomeHistory,
            topRounded: true,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Divider(height: 1, color: Color(0xFFD8DED7)),
          ),
          _FinanceMenuRow(
            icon: Icons.payments_outlined,
            iconBg: AppColors.statusMaintenanceBg,
            iconColor: const Color(0xFFE87423),
            title: 'Riwayat Pengeluaran',
            onTap: _openExpenseHistory,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 15),
            child: Divider(height: 1, color: Color(0xFFD8DED7)),
          ),
          _FinanceMenuRow(
            icon: Icons.bar_chart_rounded,
            iconBg: const Color(0xFFE8E9E6),
            iconColor: const Color(0xFF48504A),
            title: 'Laporan Keuangan',
            onTap: _showFinancialReportSheet,
            bottomRounded: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTrendChartCard() {
    final trends = _controller.sixMonthTrend;
    var maxValue = 0.0;
    for (final item in trends) {
      maxValue = math.max(maxValue, math.max(item.income, item.expense));
    }

    // Skala atas kelipatan 2 juta (minimal 2 juta agar grafik selalu rapi).
    final step = maxValue <= 2000000
        ? 500000.0
        : (maxValue <= 8000000
            ? 2000000.0
            : (maxValue / 4 / 1000000).ceil() * 1000000.0);
    final chartMax = step * 4;

    String formatAxis(double val) {
      if (val == 0) return '0';
      if (val >= 1000000) {
        final jt = val / 1000000;
        return jt == jt.roundToDouble() ? '${jt.toInt()} jt' : '${jt.toStringAsFixed(1)} jt';
      }
      return '${(val / 1000).round()} rb';
    }

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        boxShadow: AppShadows.roomCard,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Tren Keuangan',
                  style: AppTextStyles.title,
                ),
              ),
              const _ChartLegendDot(
                color: Color(0xFF258E66),
                label: 'Pemasukan',
              ),
              const SizedBox(width: 12),
              const _ChartLegendDot(
                color: Color(0xFFEF444B),
                label: 'Pengeluaran',
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 136,
            child: LayoutBuilder(
              builder: (context, constraints) {
                const barAreaHeight = 108.0;

                return Column(
                  children: [
                    SizedBox(
                      height: barAreaHeight,
                      child: Stack(
                        children: [
                          // Garis bantu horizontal + label sumbu Y
                          Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(5, (i) {
                              final tickValue = chartMax - (step * i);
                              return Row(
                                children: [
                                  SizedBox(
                                    width: 34,
                                    child: Text(
                                      formatAxis(tickValue),
                                      style: AppTextStyles.micro.copyWith(
                                        color: AppColors.textSecondary,
                                        fontSize: 10.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Expanded(
                                    child: Container(
                                      height: 1,
                                      color: const Color(0xFFDDE2DB)
                                          .withValues(alpha: 0.7),
                                    ),
                                  ),
                                ],
                              );
                            }),
                          ),
                          // Batang Pemasukan & Pengeluaran
                          Positioned.fill(
                            left: 42,
                            bottom: 6,
                            top: 6,
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: trends.map((item) {
                                final incomeRatio = chartMax > 0
                                    ? (item.income / chartMax).clamp(0.0, 1.0)
                                    : 0.0;
                                final expenseRatio = chartMax > 0
                                    ? (item.expense / chartMax).clamp(0.0, 1.0)
                                    : 0.0;

                                return Expanded(
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      _TrendBar(
                                        height: math.max(
                                          item.income > 0 ? 4.0 : 2.0,
                                          (barAreaHeight - 14) * incomeRatio,
                                        ),
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [
                                            Color(0xFF499D7D),
                                            Color(0xFF168257),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 3),
                                      _TrendBar(
                                        height: math.max(
                                          item.expense > 0 ? 4.0 : 2.0,
                                          (barAreaHeight - 14) * expenseRatio,
                                        ),
                                        color: const Color(0xFFF35760),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Padding(
                      padding: const EdgeInsets.only(left: 42),
                      child: Row(
                        children: trends.map((item) {
                          return Expanded(
                            child: Text(
                              item.shortMonth,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.micro.copyWith(
                                color: const Color(0xFF48504A),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTransactionButton() {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.primaryAccent,
        borderRadius: BorderRadius.circular(AppRadius.fab),
        boxShadow: AppShadows.fab,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.fab),
        child: InkWell(
          onTap: _showQuickTransactionSheet,
          borderRadius: BorderRadius.circular(AppRadius.fab),
          child: const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AppColors.surface,
                ),
                SizedBox(width: 6),
                Text(
                  'Transaksi',
                  style: TextStyle(
                    fontFamily: AppTextStyles.fontFamily,
                    fontFamilyFallback: AppTextStyles.fontFamilyFallback,
                    fontSize: 13.2,
                    fontWeight: FontWeight.w600,
                    color: AppColors.surface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showQuickTransactionSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.border,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tambah Transaksi',
                            style: AppTextStyles.cardTitle,
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Pilih jenis pencatatan keuangan',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _QuickTransactionOption(
                  icon: Icons.receipt_long_outlined,
                  iconBg: AppColors.statusOccupiedBg,
                  iconColor: AppColors.primary,
                  title: 'Tambah Tagihan',
                  subtitle: 'Buat tagihan sewa untuk penghuni kos',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FeatureFormPage(
                          controller: FeatureController(RecordKind.payment),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                _QuickTransactionOption(
                  icon: Icons.payments_outlined,
                  iconBg: AppColors.statusMaintenanceBg,
                  iconColor: const Color(0xFFE87423),
                  title: 'Catat Pengeluaran',
                  subtitle: 'Catat biaya operasional atau perawatan kos',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FeatureFormPage(
                          controller: FeatureController(RecordKind.expense),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openIncomeHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FeatureListPage(
          controller: FeatureController(RecordKind.payment),
        ),
      ),
    );
  }

  void _openExpenseHistory() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FeatureListPage(
          controller: FeatureController(RecordKind.expense),
        ),
      ),
    );
  }

  Future<void> _showFinancialReportSheet() async {
    final periodTitle = monthLabel(_controller.selectedPeriod);

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.dialog),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Laporan Keuangan · $periodTitle',
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _ReportRow(
                  label: 'Total Pemasukan (${_controller.paidCountThisMonth} transaksi)',
                  value: rupiahCompact(_controller.totalIncome),
                  valueColor: const Color(0xFF007C53),
                ),
                const Divider(height: 1),
                _ReportRow(
                  label: 'Total Pengeluaran (${_controller.expenseCountThisMonth} transaksi)',
                  value: rupiahCompact(_controller.totalExpense),
                  valueColor: const Color(0xFFEF3B40),
                ),
                const Divider(height: 1),
                _ReportRow(
                  label: 'Saldo Bersih',
                  value: rupiahCompact(_controller.netBalance),
                  valueColor: AppColors.textHeading,
                  bold: true,
                ),
                const Divider(height: 1),
                _ReportRow(
                  label: 'Tagihan Belum Lunas (Total)',
                  value:
                      '${_controller.unpaidCountTotal} tagihan (${rupiahCompact(_controller.unpaidAmountTotal)})',
                  valueColor: AppColors.statusEmptyText,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FeatureFormPage(
                                controller:
                                    FeatureController(RecordKind.expense),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.remove_circle_outline, size: 18),
                        label: const Text('Catat Biaya'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () {
                          Navigator.pop(sheetContext);
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FeatureFormPage(
                                controller:
                                    FeatureController(RecordKind.payment),
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Tagihan'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPeriodPickerSheet() async {
    final periods = _controller.availablePeriods;
    final current = _controller.selectedPeriod;

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.dialog),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Pilih Periode Bulan',
                        style: AppTextStyles.cardTitle,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(sheetContext),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: periods.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final period = periods[index];
                      final isSelected = period.year == current.year &&
                          period.month == current.month;

                      return ListTile(
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          monthLabel(period),
                          style: AppTextStyles.body.copyWith(
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w400,
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textPrimary,
                          ),
                        ),
                        trailing: isSelected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: AppColors.primary,
                              )
                            : null,
                        onTap: () {
                          _controller.selectPeriod(period);
                          Navigator.pop(sheetContext);
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDefaultNotificationInfo() {
    final count = _controller.notificationCount;
    KosToast.show(
      context,
      title: 'Notifikasi',
      message: count > 0
          ? 'Terdapat $count notifikasi tagihan/keluhan aktif.'
          : 'Tidak ada notifikasi baru saat ini.',
      type: KosToastType.info,
    );
  }
}

class _FinanceStatCard extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String label;
  final String amount;
  final Color amountColor;
  final VoidCallback onTap;

  const _FinanceStatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.label,
    required this.amount,
    required this.amountColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(12.5),
        boxShadow: AppShadows.summaryCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12.5),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12.5),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: iconBg,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(height: 10),
                Text(
                  label,
                  style: AppTextStyles.label.copyWith(
                    color: AppColors.textHeading,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    amount,
                    style: AppTextStyles.custom(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: amountColor,
                    ),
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

class _FinanceMenuRow extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String? trailingBadge;
  final VoidCallback onTap;
  final bool topRounded;
  final bool bottomRounded;

  const _FinanceMenuRow({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    this.trailingBadge,
    required this.onTap,
    this.topRounded = false,
    this.bottomRounded = false,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      top: topRounded ? const Radius.circular(AppRadius.roomCard) : Radius.zero,
      bottom: bottomRounded
          ? const Radius.circular(AppRadius.roomCard)
          : Radius.zero,
    );

    return Material(
      color: Colors.transparent,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
          child: Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.bodySemiBold.copyWith(
                    color: AppColors.textHeading,
                  ),
                ),
              ),
              if (trailingBadge != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.warningLight,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    trailingBadge!,
                    style: AppTextStyles.micro.copyWith(
                      color: AppColors.statusEmptyText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
              ],
              const Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: AppColors.textSearchHint,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ChartLegendDot extends StatelessWidget {
  final Color color;
  final String label;

  const _ChartLegendDot({
    required this.color,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          label,
          style: AppTextStyles.micro.copyWith(
            color: const Color(0xFF48504A),
          ),
        ),
      ],
    );
  }
}

class _TrendBar extends StatelessWidget {
  final double height;
  final Color? color;
  final Gradient? gradient;

  const _TrendBar({
    required this.height,
    this.color,
    this.gradient,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 12,
      height: height,
      decoration: BoxDecoration(
        color: color,
        gradient: gradient,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;
  final bool bold;

  const _ReportRow({
    required this.label,
    required this.value,
    required this.valueColor,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: bold ? AppTextStyles.bodySemiBold : AppTextStyles.body,
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: AppTextStyles.bodySemiBold.copyWith(
                color: valueColor,
                fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickTransactionOption extends StatelessWidget {
  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickTransactionOption({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.roomCard),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            child: Row(
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: iconBg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: AppColors.textHeading,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        subtitle,
                        style: AppTextStyles.caption,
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
