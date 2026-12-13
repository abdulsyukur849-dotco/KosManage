// lib/features/dashboard/pages/dashboard_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/controllers/feature_controller.dart';
import '../../../core/models/app_record.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feature_pages.dart';
import '../../../core/widgets/kos_bottom_nav_bar.dart';
import '../../../core/widgets/kos_toast.dart';
import '../../more/pages/more_page.dart';
import '../../payments/models/payment_model.dart';
import '../../payments/pages/keuangan_page.dart';
import '../../rooms/pages/manajemen_kamar_page.dart';
import '../../tenants/pages/manajemen_penghuni_page.dart';
import '../controllers/dashboard_controller.dart';
import '../models/dashboard_summary_model.dart';
import '../widgets/dashboard_cards.dart';
import '../widgets/dashboard_skeleton.dart';

class DashboardPage extends StatefulWidget {
  final int initialIndex;

  const DashboardPage({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  late final DashboardController _controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<DashboardController>()) {
      Get.delete<DashboardController>(force: true);
    }
    _controller = Get.put<DashboardController>(
      DashboardController(initialIndex: widget.initialIndex),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadInitial();
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<DashboardController>()) {
      Get.delete<DashboardController>();
    }
    super.dispose();
  }

  void _switchTab(int index) => _controller.switchTab(index);

  void _openRoomsTab() => _switchTab(1);

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final currentIndex = _controller.currentIndex;
      final pages = [
        _buildOverviewTab(),
        ManajemenKamarPage(
          onNotificationTap: () => _showNotificationsSheet(_controller.summary),
          onProfileTap: () => _switchTab(4),
        ),
        ManajemenPenghuniPage(
          onNotificationTap: () => _showNotificationsSheet(_controller.summary),
          onProfileTap: () => _switchTab(4),
        ),
        KeuanganPage(
          onNotificationTap: () => _showNotificationsSheet(_controller.summary),
          onProfileTap: () => _switchTab(4),
        ),
        MorePage(
          notificationCount: _controller.notificationCount,
          onNotificationTap: () => _showNotificationsSheet(_controller.summary),
        ),
      ];

      return Scaffold(
        backgroundColor: AppColors.backgroundCream,
        body: IndexedStack(
          index: currentIndex,
          children: pages,
        ),
        bottomNavigationBar: KosBottomNavBar(
          currentIndex: currentIndex,
          onTap: _switchTab,
        ),
      );
    });
  }

  Widget _buildOverviewTab() {
    return Obx(() {
        final summary = _controller.summary;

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
                child: RefreshIndicator(
                  color: AppColors.primary,
                  backgroundColor: AppColors.surface,
                  onRefresh: _controller.refreshData,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DashboardHeader(
                          profileName: _controller.profileName,
                          selectedPeriod: _controller.selectedPeriod,
                          notificationCount: _controller.notificationCount,
                          onNotificationTap: () => _showNotificationsSheet(
                            summary,
                          ),
                          onProfileTap: () => _switchTab(4),
                          onPeriodTap: _showPeriodPickerSheet,
                        ),
                        const SizedBox(height: 16),
                        if (_controller.showSkeleton)
                          const DashboardSkeleton()
                        else ...[
                          if (_controller.error != null) ...[
                            DashboardErrorBanner(
                              message: _controller.error!,
                              onRetry: _controller.refreshData,
                            ),
                            const SizedBox(height: 14),
                          ],
                          MonthlyBalanceCard(
                            summary: summary,
                            onTap: () => _switchTab(3),
                          ),
                          const SizedBox(height: 16),
                          QuickActionsSection(
                            onAddBill: () => _openFeatureForm(
                              RecordKind.payment,
                            ),
                            onAddTenant: () => _openFeatureForm(
                              RecordKind.tenant,
                            ),
                            onComplaints: _openComplaintsList,
                            onAddExpense: () => _openFeatureForm(
                              RecordKind.expense,
                            ),
                          ),
                          const SizedBox(height: 16),
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  flex: 44,
                                  child: OccupancyCard(
                                    summary: summary,
                                    onTap: _openRoomsTab,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  flex: 56,
                                  child: UnpaidSummaryCard(
                                    unpaidPayments: summary.unpaidPayments,
                                    onTapCard: () => _switchTab(3),
                                    onRemindTenant: _handleRemindTenant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 18),
                          RecentActivitySection(
                            activities: summary.recentActivities,
                            onSeeAll: () => _switchTab(3),
                            onTapItem: _handleActivityTap,
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      });
  }

  Widget _buildBackgroundMotifs() {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.45,
              child: Image.asset(
                AppAssets.bgHouseMotifs,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned.fill(
            child: Opacity(
              opacity: 0.45,
              child: Image.asset(
                AppAssets.bgBotanicalMotifs,
                fit: BoxFit.cover,
              ),
            ),
          ),
          Positioned(
            top: 250,
            right: -10,
            width: 64,
            height: 132,
            child: Opacity(
              opacity: 0.45,
              child: Image.asset(
                AppAssets.bgBranchMidRight,
                fit: BoxFit.contain,
              ),
            ),
          ),
          Positioned(
            top: 490,
            left: -10,
            width: 63,
            height: 103,
            child: Opacity(
              opacity: 0.45,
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

  void _openFeatureForm(RecordKind kind) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FeatureFormPage(
          controller: FeatureController(kind),
        ),
      ),
    );
  }

  void _openComplaintsList() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FeatureListPage(
          controller: FeatureController(RecordKind.complaint),
        ),
      ),
    );
  }

  void _handleActivityTap(DashboardActivityItem item) {
    if (item.type == DashboardActivityType.paymentReceived) {
      _switchTab(3);
    } else {
      _openComplaintsList();
    }
  }

  void _handleRemindTenant(PaymentModel payment) {
    KosToast.show(
      context,
      title: 'Pengingat Tagihan',
      message: 'Pengingat tagihan untuk ${payment.fullName} '
          '(Kamar ${payment.roomNumber} · ${rupiahCompact(payment.amount)}) siap dikirim.',
      type: KosToastType.info,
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

  Future<void> _showNotificationsSheet(DashboardSummaryModel summary) async {
    final pendingComplaints = _controller.complaints
        .where((c) => c.isNew)
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.dialog),
        ),
      ),
      builder: (sheetContext) {
        final hasItems =
            summary.unpaidPayments.isNotEmpty || pendingComplaints.isNotEmpty;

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
                        'Notifikasi',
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
                if (!hasItems)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(
                      child: Text(
                        'Tidak ada notifikasi baru saat ini.',
                        style: AppTextStyles.caption,
                      ),
                    ),
                  )
                else ...[
                  if (summary.unpaidPayments.isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.warningLight,
                        child: Icon(
                          Icons.receipt_long_outlined,
                          color: AppColors.statusEmptyText,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        '${summary.unpaidCount} Tagihan Belum Lunas',
                        style: AppTextStyles.bodySemiBold,
                      ),
                      subtitle: const Text(
                        'Ketuk untuk melihat daftar tagihan penghuni.',
                        style: AppTextStyles.caption,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _switchTab(3);
                      },
                    ),
                  if (pendingComplaints.isNotEmpty)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: AppColors.dangerLight,
                        child: Icon(
                          Icons.report_problem_outlined,
                          color: AppColors.danger,
                          size: 20,
                        ),
                      ),
                      title: Text(
                        '${pendingComplaints.length} Keluhan Baru Menunggu',
                        style: AppTextStyles.bodySemiBold,
                      ),
                      subtitle: const Text(
                        'Ketuk untuk menindaklanjuti keluhan penghuni.',
                        style: AppTextStyles.caption,
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () {
                        Navigator.pop(sheetContext);
                        _openComplaintsList();
                      },
                    ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
