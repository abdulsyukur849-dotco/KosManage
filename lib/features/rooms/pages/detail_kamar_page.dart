import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/controllers/app_controller.dart';
import '../../../core/controllers/feature_controller.dart';
import '../../../core/models/app_record.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/feature_pages.dart';
import '../controllers/room_management_controller.dart';
import '../models/room_model.dart';
import '../widgets/room_widgets.dart';

/// Halaman `Detail Kamar` yang otomatis menampilkan tata letak:
/// - **`Detail Kamar` (`#1:9`)** saat kamar berstatus terisi / memiliki penghuni aktif.
/// - **`Detail Kamar - Kosong` (`#37:4`)** saat kamar berstatus kosong / tanpa penghuni.
///
/// Mendukung pengiriman ID kamar via konstruktor (`roomId`) maupun argumen rute
/// (`Navigator.pushNamed(context, AppRoutes.roomDetail, arguments: id)`).
class DetailKamarPage extends StatefulWidget {
  final int? roomId;

  const DetailKamarPage({
    super.key,
    this.roomId,
  });

  @override
  State<DetailKamarPage> createState() => _DetailKamarPageState();
}

class _DetailKamarPageState extends State<DetailKamarPage> {
  late final RoomManagementController _controller;
  late final String _controllerTag;

  @override
  void initState() {
    super.initState();
    _controllerTag = 'room-detail-${identityHashCode(this)}';
    _controller = Get.put<RoomManagementController>(
      RoomManagementController(),
      tag: _controllerTag,
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.loadIfEmpty();
    });
  }

  @override
  void dispose() {
    if (Get.isRegistered<RoomManagementController>(tag: _controllerTag)) {
      Get.delete<RoomManagementController>(tag: _controllerTag);
    }
    super.dispose();
  }

  int? _resolveRoomId(BuildContext context) {
    if (widget.roomId != null) return widget.roomId;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is int) return args;
    if (args is String) return int.tryParse(args);
    if (args is RoomModel) return args.id;
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final resolvedId = _resolveRoomId(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Obx(() {
          final detail = resolvedId == null
              ? null
              : _controller.roomDetailById(resolvedId);
          final isOccupiedLayout = detail != null &&
              (detail.hasActiveTenant || detail.room.isOccupied);

          return Stack(
            children: [
              // Gradien header hijau ke #F6F8F7 sesuai Figma
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 250,
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: AppColors.detailHeaderGradient,
                  ),
                ),
              ),
              _buildSubtleMotifs(),
              SafeArea(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          RoomScreenTopBar(
                            showBackButton: true,
                            notificationCount: _controller.notificationCount,
                          ),
                          const SizedBox(height: 18),
                          const Text(
                            'Detail Kamar',
                            style: AppTextStyles.pageTitle,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Expanded(
                      child: RefreshIndicator(
                        color: AppColors.primary,
                        backgroundColor: AppColors.surface,
                        onRefresh: _controller.refreshData,
                        child: _buildMainContent(
                          detail: detail,
                          isOccupiedLayout: isOccupiedLayout,
                        ),
                      ),
                    ),
                    if (detail != null)
                      _buildBottomActions(
                        detail: detail,
                        isOccupiedLayout: isOccupiedLayout,
                      ),
                  ],
                ),
              ),
            ],
          );
        }),
    );
  }

  Widget _buildSubtleMotifs() {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            top: 520,
            right: -12,
            width: 72,
            height: 140,
            child: Opacity(
              opacity: 0.14,
              child: Image.asset(
                AppAssets.bgBranchMidRight,
                fit: BoxFit.contain,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent({
    required RoomDetailModel? detail,
    required bool isOccupiedLayout,
  }) {
    if (detail == null && _controller.isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      );
    }

    if (detail == null) {
      return SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.card),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.meeting_room_outlined,
                size: 40,
                color: AppColors.textMuted,
              ),
              const SizedBox(height: 12),
              const Text(
                'Data kamar tidak ditemukan',
                style: AppTextStyles.cardTitle,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              const Text(
                'Kamar mungkin sudah dihapus atau belum tersedia.',
                style: AppTextStyles.caption,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: () => Navigator.maybePop(context),
                child: const Text('Kembali'),
              ),
            ],
          ),
        ),
      );
    }

    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 2, 16, 20),
      child: isOccupiedLayout
          ? _buildOccupiedLayout(detail)
          : _buildEmptyLayout(detail),
    );
  }

  // ===========================================================================
  // TATA LETAK 1: DETAIL KAMAR (TERISI) — Figma #1:9
  // ===========================================================================
  Widget _buildOccupiedLayout(RoomDetailModel detail) {
    final room = detail.room;
    final tenant = detail.activeTenant;
    final facilities = room.facilityList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kartu 1: Ringkasan Kamar A-01
        _OccupiedSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kamar ${room.roomNumber}',
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 10),
              Text(
                '${rupiahCompact(room.monthlyPrice)} / bulan',
                style: AppTextStyles.priceHighlight,
              ),
              const SizedBox(height: 10),
              Text(
                tenant != null
                    ? '${room.status.label} • ${tenant.fullName}'
                    : room.status.label,
                style: AppTextStyles.subtitle,
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Kartu 2: Informasi Kamar
        _OccupiedSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Kamar',
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 12),
              _InfoRow(label: 'Nomor kamar', value: room.roomNumber),
              const SizedBox(height: 12),
              _InfoRow(
                label: 'Harga sewa / bulan',
                value: rupiahCompact(room.monthlyPrice),
              ),
              const SizedBox(height: 12),
              _InfoRow(label: 'Status kamar', value: room.status.label),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Kartu 3: Informasi Penghuni
        _OccupiedSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Informasi Penghuni',
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 12),
              if (tenant != null) ...[
                Text(
                  tenant.fullName,
                  style: AppTextStyles.custom(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textCardTitle,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  tenant.phone,
                  style: AppTextStyles.subtitle,
                ),
                if (tenant.startDate.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Mulai sewa • ${displayDate(tenant.startDate)}',
                    style: AppTextStyles.caption,
                  ),
                ],
              ] else
                const Text(
                  'Data penghuni belum terhubung dengan kamar ini.',
                  style: AppTextStyles.subtitle,
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        // Kartu 4: Fasilitas Kamar
        _OccupiedSectionCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Fasilitas Kamar',
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 12),
              if (facilities.isEmpty)
                const Text(
                  'Belum ada fasilitas tercatat.',
                  style: AppTextStyles.subtitle,
                )
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: facilities.map((facility) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.chipSurface,
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                        border: Border.all(
                          color: AppColors.border,
                          width: 1,
                        ),
                      ),
                      child: Text(
                        _displayFacilityLabel(facility),
                        style: AppTextStyles.custom(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    );
                  }).toList(),
                ),
            ],
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // TATA LETAK 2: DETAIL KAMAR - KOSONG — Figma #37:4
  // ===========================================================================
  Widget _buildEmptyLayout(RoomDetailModel detail) {
    final room = detail.room;
    final facilities = room.facilityList;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kartu Utama Kamar Kosong
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.roomCard),
            boxShadow: AppShadows.roomCard,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: const BoxDecoration(
                    color: AppColors.iconSurface,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Image.asset(
                      AppAssets.icBedRoom,
                      width: 32,
                      height: 29,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Kamar',
                                style: AppTextStyles.caption.copyWith(
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                room.roomNumber,
                                style: AppTextStyles.heading.copyWith(
                                  color: AppColors.textHeading,
                                  letterSpacing: 0,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: RoomStatusBadge(
                            status: room.status,
                            borderRadius: AppRadius.badgeMedium,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 5,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${rupiahCompact(room.monthlyPrice)}/bulan',
                      style: AppTextStyles.priceSubtitle,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        // Bagian Informasi Kamar
        const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text(
            'Informasi Kamar',
            style: AppTextStyles.title,
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.roomCard),
            boxShadow: AppShadows.roomCard,
          ),
          child: Column(
            children: [
              _EmptyInfoRow(
                label: 'Nomor kamar',
                trailing: Text(
                  room.roomNumber,
                  style: AppTextStyles.bodySemiBold,
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),
              _EmptyInfoRow(
                label: 'Harga sewa per bulan',
                trailing: Text(
                  rupiahCompact(room.monthlyPrice),
                  style: AppTextStyles.bodySemiBold,
                ),
              ),
              const Divider(height: 1, color: AppColors.divider),
              _EmptyInfoRow(
                label: 'Status kamar',
                trailing: RoomStatusBadge(
                  status: room.status,
                  borderRadius: AppRadius.badgeMedium,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        // Bagian Fasilitas Kamar
        Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(
            'Fasilitas Kamar',
            style: AppTextStyles.cardTitle.copyWith(
              color: AppColors.textHeading,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.surfaceWarm,
            borderRadius: BorderRadius.circular(AppRadius.roomCard),
            boxShadow: AppShadows.roomCard,
          ),
          child: facilities.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text(
                    'Belum ada fasilitas tercatat untuk kamar ini.',
                    style: AppTextStyles.caption,
                  ),
                )
              : Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: facilities.map(_buildFacilityTile).toList(),
                ),
        ),
      ],
    );
  }

  String _displayFacilityLabel(String facility) {
    final trimmed = facility.trim();
    if (trimmed.toLowerCase() == 'kamar mandi') {
      return 'Kamar mandi dalam';
    }
    return trimmed;
  }

  Widget _buildFacilityTile(String facility) {
    final displayLabel = _displayFacilityLabel(facility);
    final normalized = displayLabel.toLowerCase();

    Widget iconWidget;
    if (normalized.contains('kasur') || normalized.contains('bed')) {
      iconWidget = Image.asset(
        AppAssets.icFacilityBed,
        width: 24,
        height: 24,
        fit: BoxFit.contain,
      );
    } else if (normalized.contains('lemari') ||
        normalized.contains('cupboard')) {
      iconWidget = Image.asset(
        AppAssets.icFacilityCupboard,
        width: 24,
        height: 24,
        fit: BoxFit.contain,
      );
    } else if (normalized.contains('wifi') || normalized.contains('wi-fi')) {
      iconWidget = Image.asset(
        AppAssets.icFacilityWifi,
        width: 24,
        height: 24,
        fit: BoxFit.contain,
      );
    } else if (normalized == 'ac' || normalized.contains('pendingin')) {
      iconWidget = const Icon(
        Icons.ac_unit_rounded,
        size: 22,
        color: AppColors.primary,
      );
    } else if (normalized.contains('mandi')) {
      iconWidget = const Icon(
        Icons.bathtub_outlined,
        size: 22,
        color: AppColors.primary,
      );
    } else {
      iconWidget = const Icon(
        Icons.check_circle_outline_rounded,
        size: 22,
        color: AppColors.primary,
      );
    }

    return Container(
      constraints: const BoxConstraints(minWidth: 72, maxWidth: 118),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.iconSurface,
        borderRadius: BorderRadius.circular(AppRadius.chip),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          iconWidget,
          const SizedBox(height: 6),
          Text(
            displayLabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: AppTextStyles.micro.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // TOMBOL AKSI BAWAH (Edit Kamar & Kosongkan Kamar)
  // ===========================================================================
  Widget _buildBottomActions({
    required RoomDetailModel detail,
    required bool isOccupiedLayout,
  }) {
    final showVacateButton = isOccupiedLayout && detail.hasActiveTenant;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      color: AppColors.background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(AppRadius.button),
              boxShadow: AppShadows.primaryButton,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(AppRadius.button),
              child: InkWell(
                onTap: _controller.isVacating
                    ? null
                    : () => _openEditRoom(detail.room),
                borderRadius: BorderRadius.circular(AppRadius.button),
                child: SizedBox(
                  height: 46,
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(
                          AppAssets.icEditRoom,
                          width: 16,
                          height: 16,
                          color: AppColors.surface,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'Edit Kamar',
                          style: AppTextStyles.button,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (showVacateButton) ...[
            const SizedBox(height: 10),
            Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.emptyActionBg,
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(
                  color: AppColors.emptyActionBorder,
                  width: 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.button),
                child: InkWell(
                  onTap: _controller.isVacating
                      ? null
                      : () => _confirmVacateRoom(detail),
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  child: Center(
                    child: _controller.isVacating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: AppColors.statusEmptyText,
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Image.asset(
                                AppAssets.icEmptyRoom,
                                width: 15,
                                height: 16,
                                color: AppColors.statusEmptyText,
                                colorBlendMode: BlendMode.srcIn,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Kosongkan Kamar',
                                style: AppTextStyles.button.copyWith(
                                  color: AppColors.statusEmptyText,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ],
          if (!isOccupiedLayout) ...[
            const SizedBox(height: 10),
            Container(
              height: 46,
              decoration: BoxDecoration(
                color: const Color(0xFFFCE8E6),
                borderRadius: BorderRadius.circular(AppRadius.button),
                border: Border.all(
                  color: const Color(0xFFF3C6C2),
                  width: 1,
                ),
              ),
              child: Material(
                color: Colors.transparent,
                borderRadius: BorderRadius.circular(AppRadius.button),
                child: InkWell(
                  onTap: _controller.isVacating
                      ? null
                      : () => _confirmDeleteRoom(detail.room),
                  borderRadius: BorderRadius.circular(AppRadius.button),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.delete_outline_rounded,
                          size: 18,
                          color: Color(0xFFC72929),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Hapus Kamar',
                          style: AppTextStyles.button.copyWith(
                            color: const Color(0xFFC72929),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _confirmDeleteRoom(RoomModel room) async {
    final accepted = await confirmAction(
      context,
      'Hapus Kamar ${room.roomNumber}?',
      'Data kamar ini beserta riwayat penghuni lama yang sudah keluar akan dihapus permanen.',
    );

    if (!accepted || !mounted) return;

    try {
      await AppController.instance.delete(
        RecordKind.room,
        room.id.toString(),
      );
      if (!mounted) return;
      showMessage(context, 'Kamar ${room.roomNumber} berhasil dihapus.');
      Navigator.pop(context);
    } catch (exception) {
      if (!mounted) return;
      showMessage(context, exception);
    }
  }

  void _openEditRoom(RoomModel room) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FeatureFormPage(
          controller: const FeatureController(RecordKind.room),
          id: room.id.toString(),
        ),
      ),
    );
  }

  /// Menampilkan `Dialog Kosongkan Kamar` (#37:70) & `Dialog Berhasil` (#37:83).
  Future<void> _confirmVacateRoom(RoomDetailModel detail) async {
    final tenantName = detail.activeTenant?.fullName ?? 'penghuni';
    final roomNumber = detail.room.roomNumber;

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return Dialog(
              backgroundColor: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.dialog),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: const BoxDecoration(
                        color: AppColors.warningLight,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.statusEmptyText,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Kosongkan Kamar $roomNumber?',
                      style: AppTextStyles.title.copyWith(
                        color: AppColors.textDialog,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Kamar ini sedang ditempati oleh $tenantName. '
                      'Pastikan proses perpindahan atau pengakhiran masa sewa penghuni sudah ditangani.',
                      style: AppTextStyles.body.copyWith(
                        color: AppColors.textDialog,
                        height: 20 / 14,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, false),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColors.surfaceMuted,
                                foregroundColor: AppColors.textDialog,
                                side: const BorderSide(
                                  color: AppColors.borderDialog,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.buttonLogin,
                                  ),
                                ),
                              ),
                              child: const Text('Batal'),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: FilledButton(
                              onPressed: () =>
                                  Navigator.pop(dialogContext, true),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: AppColors.surface,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(
                                    AppRadius.buttonLogin,
                                  ),
                                ),
                              ),
                              child: const Text('Konfirmasi'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ) ??
        false;

    if (!confirmed || !mounted) return;

    try {
      await _controller.vacateRoom(detail);
      if (!mounted) return;
      await _showVacateSuccessDialog(roomNumber);
    } catch (exception) {
      if (!mounted) return;
      showMessage(context, exception);
    }
  }

  Future<void> _showVacateSuccessDialog(String roomNumber) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppRadius.dialog),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: const BoxDecoration(
                    color: AppColors.statusOccupiedBg,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Kamar $roomNumber berhasil dikosongkan.',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.custom(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    height: 24 / 18,
                    color: AppColors.textDialog,
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: FilledButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.surface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(
                          AppRadius.buttonLogin,
                        ),
                      ),
                    ),
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _OccupiedSectionCard extends StatelessWidget {
  final Widget child;

  const _OccupiedSectionCard({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(
          color: AppColors.border,
          width: 1,
        ),
      ),
      child: child,
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow({
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.caption,
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          style: AppTextStyles.custom(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: AppColors.textCardTitle,
          ),
        ),
      ],
    );
  }
}

class _EmptyInfoRow extends StatelessWidget {
  final String label;
  final Widget trailing;

  const _EmptyInfoRow({
    required this.label,
    required this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.body.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ),
          const SizedBox(width: 12),
          trailing,
        ],
      ),
    );
  }
}
