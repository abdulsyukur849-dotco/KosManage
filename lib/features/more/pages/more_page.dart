// lib/features/more/pages/more_page.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../app/routes/app_routes.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/controllers/app_controller.dart';
import '../../../core/controllers/feature_controller.dart';
import '../../../core/models/app_record.dart';
import '../../../core/widgets/feature_pages.dart';
import '../../auth/services/auth_service.dart';
import '../../rooms/widgets/room_widgets.dart';

/// Halaman `Lainnya` sesuai desain Figma (`#1:8`), konsisten dengan
/// `Beranda`, `Manajemen Kamar`, `Manajemen Penghuni`, dan `Keuangan`.
class MorePage extends StatelessWidget {
  final int notificationCount;
  final VoidCallback? onNotificationTap;

  const MorePage({
    super.key,
    this.notificationCount = 0,
    this.onNotificationTap,
  });

  @override
  Widget build(BuildContext context) {
    final store = AppController.instance;

    return Scaffold(
      backgroundColor: AppColors.backgroundCream,
      body: Obx(() {
          final liveNotificationCount = store.unpaid.length +
              store
                  .items(RecordKind.complaint)
                  .where((c) => store.status(RecordKind.complaint, c) == 'Menunggu')
                  .length;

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
                  child: SingleChildScrollView(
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
                          notificationCount: liveNotificationCount > 0
                              ? liveNotificationCount
                              : notificationCount,
                          onNotificationTap: onNotificationTap,
                          onProfileTap: () => _showProfileDialog(context, store),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Lainnya',
                          style: AppTextStyles.pageTitle,
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Akses fitur tambahan dan pengaturan aplikasi',
                          style: AppTextStyles.bodyLarge.copyWith(
                            color: AppColors.surface,
                          ),
                        ),
                        const SizedBox(height: 16),
                        _MoreGroupCard(
                          title: 'Pengelolaan',
                          items: [
                            _MoreMenuItem(
                              icon: Icons.report_problem_outlined,
                              title: 'Keluhan Penghuni',
                              subtitle:
                                  'Lihat dan kelola keluhan dari penghuni kos.',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const FeatureListPage(
                                      controller: FeatureController(
                                        RecordKind.complaint,
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _MoreGroupCard(
                          title: 'Akun dan Pengaturan',
                          items: [
                            _MoreMenuItem(
                              icon: Icons.person_outline_rounded,
                              title: 'Profil Pengelola',
                              subtitle: store.profileEmail.isNotEmpty
                                  ? '${store.profileName} · ${store.profileEmail}'
                                  : 'Lihat dan ubah informasi akun Anda.',
                              onTap: () => _showProfileDialog(context, store),
                            ),
                            _MoreMenuItem(
                              icon: Icons.manage_accounts_outlined,
                              title: 'Pengaturan Akun',
                              subtitle:
                                  'Atur keamanan, kata sandi, dan data akun.',
                              onTap: () => _showAccountInfoDialog(context, store),
                            ),
                            _MoreMenuItem(
                              icon: Icons.notifications_none_rounded,
                              title: 'Notifikasi',
                              subtitle:
                                  'Kelola pemberitahuan dari aplikasi.',
                              onTap: () {
                                if (onNotificationTap != null) {
                                  onNotificationTap!();
                                }
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _MoreGroupCard(
                          title: 'Informasi',
                          items: [
                            _MoreMenuItem(
                              icon: Icons.info_outline_rounded,
                              title: 'Tentang KosManage',
                              subtitle: 'Informasi aplikasi dan versi.',
                              onTap: () => _showAboutDialog(context),
                            ),
                            _MoreMenuItem(
                              icon: Icons.help_outline_rounded,
                              title: 'Pusat Bantuan',
                              subtitle: 'Panduan penggunaan dan FAQ.',
                              onTap: () => _showHelpDialog(context),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        _buildLogoutCard(context),
                      ],
                    ),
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
        ],
      ),
    );
  }

  Widget _buildLogoutCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFFCE8E6),
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        boxShadow: AppShadows.roomCard,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
        child: InkWell(
          onTap: () => _confirmLogout(context),
          borderRadius: BorderRadius.circular(AppRadius.roomCard),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFBDAD7),
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.logout_rounded,
                    size: 19,
                    color: Color(0xFFC72929),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Logout',
                        style: AppTextStyles.cardTitle.copyWith(
                          color: const Color(0xFFC72929),
                        ),
                      ),
                      Text(
                        'Keluar dari akun Anda.',
                        style: AppTextStyles.caption.copyWith(
                          color: const Color(0xFF48504A),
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

  Future<void> _confirmLogout(BuildContext context) async {
    final confirmed = await confirmAction(
      context,
      'Keluar Akun',
      'Anda akan keluar dari sesi saat ini dan kembali ke halaman Login.',
    );

    if (!confirmed || !context.mounted) return;

    AuthService.instance.logout();
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.login,
      (_) => false,
    );
  }

  void _showProfileDialog(BuildContext context, AppController store) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Profil Pengelola'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Nama: ${store.profileName}', style: AppTextStyles.body),
            const SizedBox(height: 6),
            Text(
              'Email: ${store.profileEmail.isEmpty ? "-" : store.profileEmail}',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 6),
            const Text('Status: Pengelola Aktif', style: AppTextStyles.body),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showAccountInfoDialog(BuildContext context, AppController store) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pengaturan Akun'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Akun aktif: ${store.profileEmail.isEmpty ? store.profileName : store.profileEmail}',
              style: AppTextStyles.body,
            ),
            const SizedBox(height: 10),
            const Text(
              'Untuk berganti akun pengelola, gunakan tombol Logout di halaman Lainnya.',
              style: AppTextStyles.caption,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tentang KosManage'),
        content: const Text(
          'KosManage v1.0.0\n'
          'Aplikasi manajemen kos untuk mengelola kamar, penghuni, tagihan, pengeluaran, dan keluhan secara praktis.',
          style: AppTextStyles.body,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _showHelpDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Pusat Bantuan'),
        content: const Text(
          '• Tarik layar ke bawah (pull-to-refresh) untuk memuat ulang data terbaru.\n'
          '• Gunakan tab Kamar untuk menambah, mengedit, atau mengosongkan kamar.\n'
          '• Gunakan tab Keuangan untuk mencatat tagihan masuk dan pengeluaran kos.',
          style: AppTextStyles.body,
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Mengerti'),
          ),
        ],
      ),
    );
  }
}

class _MoreMenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MoreMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _MoreGroupCard extends StatelessWidget {
  final String title;
  final List<_MoreMenuItem> items;

  const _MoreGroupCard({
    required this.title,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
      decoration: BoxDecoration(
        color: AppColors.surfaceWarm.withValues(alpha: 0.83),
        borderRadius: BorderRadius.circular(AppRadius.roomCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 6, bottom: 10),
            child: Text(
              title,
              style: AppTextStyles.title,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceWarm,
              borderRadius: BorderRadius.circular(AppRadius.roomCard),
              boxShadow: AppShadows.roomCard,
            ),
            child: Column(
              children: List.generate(items.length, (index) {
                final item = items[index];
                final isFirst = index == 0;
                final isLast = index == items.length - 1;
                final radius = BorderRadius.vertical(
                  top: isFirst
                      ? const Radius.circular(AppRadius.roomCard)
                      : Radius.zero,
                  bottom: isLast
                      ? const Radius.circular(AppRadius.roomCard)
                      : Radius.zero,
                );

                return Column(
                  children: [
                    if (index > 0)
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: Divider(height: 1, color: Color(0xFFD8DED7)),
                      ),
                    Material(
                      color: Colors.transparent,
                      borderRadius: radius,
                      child: InkWell(
                        onTap: item.onTap,
                        borderRadius: radius,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 11,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE0F1E2),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: Icon(
                                  item.icon,
                                  size: 20,
                                  color: AppColors.primary,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      style: AppTextStyles.cardTitle.copyWith(
                                        color: AppColors.textHeading,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      item.subtitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption.copyWith(
                                        color: const Color(0xFF48504A),
                                      ),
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
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}
