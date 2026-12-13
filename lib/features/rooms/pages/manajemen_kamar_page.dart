import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/controllers/feature_controller.dart';
import '../../../core/models/app_record.dart';
import '../../../core/widgets/feature_pages.dart';
import '../../../core/widgets/kos_toast.dart';
import '../../dashboard/widgets/dashboard_cards.dart';
import '../controllers/room_management_controller.dart';
import '../models/room_model.dart';
import '../widgets/room_widgets.dart';
import 'detail_kamar_page.dart';

/// Halaman `Manajemen Kamar` sesuai desain Figma (`#1:5`).
///
/// Menampilkan 3 kartu ringkasan (`Total Kamar`, `Terisi`, `Kosong`),
/// kolom pencarian nomor kamar, tab filter status (`Semua` / `Terisi` / `Kosong`),
/// daftar kartu kamar real-time dari `api/rooms.php`, dan tombol `+ Tambah Kamar`.
class ManajemenKamarPage extends StatefulWidget {
  final bool showBackButton;
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;

  const ManajemenKamarPage({
    super.key,
    this.showBackButton = false,
    this.onNotificationTap,
    this.onProfileTap,
  });

  @override
  State<ManajemenKamarPage> createState() => _ManajemenKamarPageState();
}

class _ManajemenKamarPageState extends State<ManajemenKamarPage> {
  late final RoomManagementController _controller;
  late final TextEditingController _searchController;
  String? _controllerTag;

  @override
  void initState() {
    super.initState();
    _controllerTag = widget.showBackButton
        ? 'rooms-standalone-${identityHashCode(this)}'
        : null;
    if (Get.isRegistered<RoomManagementController>(tag: _controllerTag)) {
      Get.delete<RoomManagementController>(tag: _controllerTag, force: true);
    }
    _controller = Get.put<RoomManagementController>(
      RoomManagementController(),
      tag: _controllerTag,
    );
    _searchController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadIfEmpty();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    if (Get.isRegistered<RoomManagementController>(tag: _controllerTag)) {
      Get.delete<RoomManagementController>(tag: _controllerTag);
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: Obx(() {
          final filtered = _controller.filteredRooms;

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
                                'Manajemen Kamar',
                                style: AppTextStyles.pageTitle,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Kelola seluruh kamar kos Anda',
                                style: AppTextStyles.bodyLarge.copyWith(
                                  color: AppColors.surface,
                                ),
                              ),
                              const SizedBox(height: 16),
                              RoomSummaryStrip(
                                totalCount: _controller.totalCount,
                                occupiedCount: _controller.occupiedCount,
                                emptyCount: _controller.emptyCount,
                                activeFilter: _controller.filter,
                                onSelectFilter: _controller.setFilter,
                              ),
                              const SizedBox(height: 16),
                              RoomSearchBar(
                                controller: _searchController,
                                onChanged: (value) {
                                  _controller.setSearchQuery(value);
                                  setState(() {});
                                },
                                onClear: () {
                                  _searchController.clear();
                                  _controller.setSearchQuery('');
                                  setState(() {});
                                },
                              ),
                              const SizedBox(height: 16),
                              RoomFilterTabs(
                                selected: _controller.filter,
                                onSelected: _controller.setFilter,
                              ),
                              const SizedBox(height: 16),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'Daftar Kamar',
                                      style: AppTextStyles.sectionTitle,
                                    ),
                                  ),
                                  Text(
                                    '${filtered.length} kamar',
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
                                  onRetry: _controller.refreshData,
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
                                    final room = filtered[index];
                                    final occupant =
                                        _controller.occupantForRoom(room.id);
                                    return RoomListCard(
                                      room: room,
                                      occupantName: occupant?.fullName,
                                      onTap: () => _openRoomDetail(room),
                                    );
                                  },
                                ),
                            ],
                          ),
                        ),
                      ),
                      Positioned(
                        right: 16,
                        bottom: 16,
                        child: _buildAddRoomButton(),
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

  Widget _buildEmptyState() {
    final hasQuery = _controller.searchQuery.trim().isNotEmpty ||
        _controller.filter != RoomFilter.semua;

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
            child: Center(
              child: Image.asset(
                AppAssets.icBedRoom,
                width: 28,
                height: 25,
                fit: BoxFit.contain,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            hasQuery
                ? 'Tidak ada kamar yang sesuai'
                : 'Belum ada data kamar',
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            hasQuery
                ? 'Coba ubah kata kunci pencarian atau pilih filter status lainnya.'
                : 'Ketuk tombol "+ Tambah Kamar" untuk menambahkan kamar pertama Anda.',
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildAddRoomButton() {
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
          onTap: _openAddRoomForm,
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
                  'Tambah Kamar',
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

  void _openRoomDetail(RoomModel room) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailKamarPage(roomId: room.id),
      ),
    );
  }

  void _openAddRoomForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const FeatureFormPage(
          controller: FeatureController(RecordKind.room),
        ),
      ),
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
