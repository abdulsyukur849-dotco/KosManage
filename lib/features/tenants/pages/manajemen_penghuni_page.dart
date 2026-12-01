import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/controllers/feature_controller.dart';
import '../../../core/models/app_record.dart';
import '../../../core/widgets/feature_pages.dart';
import '../../dashboard/widgets/dashboard_cards.dart';
import '../../rooms/widgets/room_widgets.dart';
import '../controllers/tenant_management_controller.dart';
import '../models/tenant_model.dart';

/// Halaman `Manajemen Penghuni` sesuai desain Figma (`#1:6`),
/// konsisten dengan `Beranda` dan `Manajemen Kamar`.
class ManajemenPenghuniPage extends StatefulWidget {
  final bool showBackButton;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const ManajemenPenghuniPage({
    super.key,
    this.showBackButton = false,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  State<ManajemenPenghuniPage> createState() => _ManajemenPenghuniPageState();
}

class _ManajemenPenghuniPageState extends State<ManajemenPenghuniPage> {
  late final TenantManagementController _controller;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _controller = TenantManagementController();
    _searchController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadIfEmpty();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final filtered = _controller.filteredTenants;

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
                        onRefresh: _controller.refresh,
                        child: SingleChildScrollView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 96),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              RoomScreenTopBar(
                                showBackButton: widget.showBackButton,
                                notificationCount:
                                    _controller.notificationCount,
                                onNotificationTap:
                                    widget.onNotificationTap ??
                                        _showDefaultNotificationInfo,
                                onProfileTap: widget.onProfileTap,
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Manajemen Penghuni',
                                style: AppTextStyles.pageTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Kelola data penghuni kos Anda',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.surface,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildSummaryStrip(),
                              const SizedBox(height: 16),
                              _buildSearchBar(),
                              const SizedBox(height: 16),
                              _buildFilterTabs(),
                              const SizedBox(height: 16),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Daftar Penghuni',
                                      style: AppTextStyles.sectionTitle,
                                    ),
                                  ),
                                  Text(
                                    '${filtered.length} penghuni',
                                    style: AppTextStyles.bodyLarge.copyWith(
                                      color: const Color(0xFF48504A),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              if (_controller.error != null) ...[
                                DashboardErrorBanner(
                                  message: _controller.error!,
                                  onRetry: _controller.refresh,
                                ),
                                const SizedBox(height: 12),
                              ],
                              if (_controller.showSkeleton)
                                const RoomListSkeleton()
                              else if (filtered.isEmpty)
                                _buildEmptyState()
                              else
                                ListView.separated(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: filtered.length,
                                  separatorBuilder: (_, _) =>
                                      const SizedBox(height: 10),
                                  itemBuilder: (context, index) {
                                    return _buildTenantCard(filtered[index]);
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: _buildAddTenantButton(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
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

  Widget _buildSummaryStrip() {
    return Row(
      children: [
        Expanded(
          child: _TenantStatCard(
            icon: Icons.people_outline_rounded,
            label: 'Total Penghuni',
            count: _controller.totalCount,
            selected: _controller.filter == TenantFilter.semua,
            onTap: () => _controller.setFilter(TenantFilter.semua),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TenantStatCard(
            icon: Icons.how_to_reg_outlined,
            label: 'Penghuni Aktif',
            count: _controller.activeCount,
            selected: _controller.filter == TenantFilter.aktif,
            onTap: () => _controller.setFilter(TenantFilter.aktif),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _TenantStatCard(
            icon: Icons.person_off_outlined,
            label: 'Keluar',
            count: _controller.inactiveCount,
            selected: _controller.filter == TenantFilter.keluar,
            onTap: () => _controller.setFilter(TenantFilter.keluar),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      height: 46,
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.searchBar),
        boxShadow: AppShadows.roomCard,
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          _controller.setSearchQuery(value);
          setState(() {});
        },
        textInputAction: TextInputAction.search,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: 'Cari nama penghuni...',
          hintStyle: AppTextStyles.body.copyWith(
            color: AppColors.textSearchHint,
          ),
          filled: false,
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 14,
            vertical: 12,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            size: 20,
            color: AppColors.textSearchHint,
          ),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    _controller.setSearchQuery('');
                    setState(() {});
                  },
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

  Widget _buildFilterTabs() {
    return Row(
      children: TenantFilter.values.map((filter) {
        final isActive = filter == _controller.filter;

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
                  onTap: () => _controller.setFilter(filter),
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

  Widget _buildTenantCard(TenantModel tenant) {
    final isActive = tenant.isActive;
    final badgeBg =
        isActive ? AppColors.statusOccupiedBg : const Color(0xFFE4E4E2);
    final badgeText =
        isActive ? AppColors.statusOccupiedText : const Color(0xFF48504A);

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
          onTap: () => _openTenantDetail(tenant),
          borderRadius: BorderRadius.circular(AppRadius.roomCard),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.iconSurface,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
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
                        tenant.fullName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.cardTitle.copyWith(
                          color: AppColors.textHeading,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Row(
                        children: [
                          const Icon(
                            Icons.bed_outlined,
                            size: 14,
                            color: AppColors.textSearchHint,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              'Kamar ${tenant.roomNumber}',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.subtitle.copyWith(
                                color: const Color(0xFF48504A),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          const Icon(
                            Icons.phone_outlined,
                            size: 13.5,
                            color: AppColors.textSearchHint,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              tenant.phone,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.caption.copyWith(
                                color: const Color(0xFF48504A),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                  ),
                  child: Text(
                    tenant.status.label,
                    style: AppTextStyles.caption.copyWith(
                      color: badgeText,
                      fontWeight: FontWeight.w600,
                    ),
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

  Widget _buildEmptyState() {
    final hasFilter = _controller.searchQuery.trim().isNotEmpty ||
        _controller.filter != TenantFilter.semua;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        boxShadow: AppShadows.roomCard,
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: AppColors.iconSurface,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.people_outline_rounded,
              size: 26,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            hasFilter
                ? 'Tidak ada penghuni yang sesuai'
                : 'Belum ada data penghuni',
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            hasFilter
                ? 'Coba ubah kata kunci pencarian atau pilih filter status lainnya.'
                : 'Ketuk tombol "+ Tambah Penghuni" untuk mencatat penghuni baru.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddTenantButton() {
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
          onTap: _openAddTenantForm,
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
                  'Tambah Penghuni',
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

  void _openTenantDetail(TenantModel tenant) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FeatureDetailPage(
          controller: const FeatureController(RecordKind.tenant),
          id: tenant.id.toString(),
        ),
      ),
    );
  }

  void _openAddTenantForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FeatureFormPage(
          controller: FeatureController(RecordKind.tenant),
        ),
      ),
    );
  }

  void _showDefaultNotificationInfo() {
    final count = _controller.notificationCount;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          count > 0
              ? 'Terdapat $count notifikasi tagihan/keluhan aktif.'
              : 'Tidak ada notifikasi baru saat ini.',
        ),
      ),
    );
  }
}

class _TenantStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  const _TenantStatCard({
    required this.icon,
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
                  child: Icon(
                    icon,
                    size: 19,
                    color: const Color(0xFF236D48),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: AppTextStyles.custom(
                    fontSize: 12,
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
