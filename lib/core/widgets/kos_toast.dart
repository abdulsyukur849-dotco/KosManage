import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';

/// Jenis tampilan notifikasi melayang di bagian atas layar KosManage.
enum KosToastType {
  success,
  error,
  info,
}

/// Menampilkan notifikasi melayang custom bergaya modern KosManage di bagian
/// **atas** layar (menggantikan `SnackBar` default Material di bawah layar).
abstract final class KosToast {
  static OverlayEntry? _activeEntry;
  static Timer? _dismissTimer;

  static void show(
    BuildContext context, {
    required String message,
    String? title,
    KosToastType type = KosToastType.info,
    Duration duration = const Duration(milliseconds: 3200),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final overlay = _resolveOverlay(context);
    if (overlay == null) return;

    dismissImmediate();

    late OverlayEntry entry;
    final bannerKey = GlobalKey<_KosTopToastBannerState>();

    void removeEntry() {
      _dismissTimer?.cancel();
      _dismissTimer = null;
      if (_activeEntry == entry) {
        _activeEntry = null;
      }
      if (entry.mounted) {
        entry.remove();
      }
    }

    Future<void> closeAnimated() async {
      _dismissTimer?.cancel();
      _dismissTimer = null;
      final state = bannerKey.currentState;
      if (state != null) {
        await state.dismiss();
      }
      removeEntry();
    }

    entry = OverlayEntry(
      builder: (overlayContext) {
        final topInset = MediaQuery.paddingOf(overlayContext).top;
        return Positioned(
          top: topInset + 12,
          left: 16,
          right: 16,
          child: _KosTopToastBanner(
            key: bannerKey,
            title: title ?? _defaultTitle(type),
            message: message,
            type: type,
            duration: duration,
            actionLabel: actionLabel,
            onAction: onAction == null
                ? null
                : () {
                    dismissImmediate();
                    onAction();
                  },
            onDismiss: closeAnimated,
            onSwipedDismiss: removeEntry,
          ),
        );
      },
    );

    _activeEntry = entry;
    overlay.insert(entry);

    _dismissTimer = Timer(duration, () {
      closeAnimated();
    });
  }

  /// Menampilkan pesan umum/exception dengan deteksi tipe otomatis
  /// (`success`, `error`, atau `info`).
  static void showAuto(
    BuildContext context,
    Object rawMessage, {
    KosToastType? type,
    String? title,
    Duration duration = const Duration(milliseconds: 3200),
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final cleaned = rawMessage
        .toString()
        .replaceFirst('Exception: ', '')
        .replaceFirst('FormatException: ', '')
        .trim();

    final resolvedType = type ?? _inferType(rawMessage, cleaned);

    show(
      context,
      title: title,
      message: cleaned.isEmpty ? 'Terjadi kesalahan.' : cleaned,
      type: resolvedType,
      duration: duration,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  static void dismissImmediate() {
    _dismissTimer?.cancel();
    _dismissTimer = null;
    if (_activeEntry != null && _activeEntry!.mounted) {
      _activeEntry!.remove();
    }
    _activeEntry = null;
  }

  static OverlayState? _resolveOverlay(BuildContext context) {
    final fromContext = Overlay.maybeOf(context, rootOverlay: true);
    if (fromContext != null) return fromContext;

    final getOverlayContext = Get.overlayContext;
    if (getOverlayContext != null) {
      return Overlay.maybeOf(getOverlayContext, rootOverlay: true);
    }
    return null;
  }

  static String _defaultTitle(KosToastType type) {
    return switch (type) {
      KosToastType.success => 'Berhasil',
      KosToastType.error => 'Gagal',
      KosToastType.info => 'Informasi',
    };
  }

  static KosToastType _inferType(Object raw, String text) {
    if (raw is Exception || raw is Error) {
      return KosToastType.error;
    }

    final lower = text.toLowerCase();
    if (lower.contains('gagal') ||
        lower.contains('tidak dapat') ||
        lower.contains('tidak valid') ||
        lower.contains('belum tersedia') ||
        lower.contains('kesalahan') ||
        lower.contains('error')) {
      return KosToastType.error;
    }

    if (lower.contains('berhasil') ||
        lower.contains('disimpan') ||
        lower.contains('dihapus') ||
        lower.contains('dicatat') ||
        lower.contains('tercatat') ||
        lower.contains('dibuat') ||
        lower.contains('dikosongkan') ||
        lower.contains('disalin') ||
        lower.contains('ditambahkan')) {
      return KosToastType.success;
    }

    return KosToastType.info;
  }
}

class _KosTopToastBanner extends StatefulWidget {
  final String title;
  final String message;
  final KosToastType type;
  final Duration duration;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Future<void> Function() onDismiss;
  final VoidCallback onSwipedDismiss;

  const _KosTopToastBanner({
    super.key,
    required this.title,
    required this.message,
    required this.type,
    required this.duration,
    this.actionLabel,
    this.onAction,
    required this.onDismiss,
    required this.onSwipedDismiss,
  });

  @override
  State<_KosTopToastBanner> createState() => _KosTopToastBannerState();
}

class _KosTopToastBannerState extends State<_KosTopToastBanner>
    with TickerProviderStateMixin {
  late final AnimationController _enterController;
  late final AnimationController _progressController;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;
  final Key _dismissKey = UniqueKey();
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _enterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.15),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _enterController,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _enterController,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    _scaleAnimation = Tween<double>(
      begin: 0.94,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _enterController,
        curve: Curves.easeOutBack,
        reverseCurve: Curves.easeIn,
      ),
    );

    _progressController = AnimationController(
      vsync: this,
      duration: widget.duration,
    );

    _enterController.forward();
    _progressController.reverse(from: 1.0);
  }

  Future<void> dismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    try {
      await _enterController.reverse();
    } catch (_) {
      // Abaikan jika controller sudah dilepas.
    }
  }

  @override
  void dispose() {
    _enterController.dispose();
    _progressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (
      Color accentColor,
      List<Color> badgeGradient,
      Color tintSurface,
      Color borderColor,
      IconData icon,
    ) = switch (widget.type) {
      KosToastType.success => (
          AppColors.primary,
          const [AppColors.primaryDark, AppColors.secondary],
          const Color(0xFFF3FAF6),
          const Color(0xFFCDE5D7),
          Icons.check_rounded,
        ),
      KosToastType.error => (
          AppColors.danger,
          const [AppColors.danger, AppColors.dangerNotification],
          const Color(0xFFFDF5F4),
          const Color(0xFFF2C8C6),
          Icons.priority_high_rounded,
        ),
      KosToastType.info => (
          AppColors.statusEmptyText,
          const [Color(0xFFC77D1A), AppColors.warning],
          const Color(0xFFFDFAF2),
          const Color(0xFFECDBB8),
          Icons.notifications_active_rounded,
        ),
    };

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: Dismissible(
            key: _dismissKey,
            direction: DismissDirection.up,
            onDismissed: (_) => widget.onSwipedDismiss(),
            child: Material(
              color: Colors.transparent,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [
                      tintSurface,
                      AppColors.surface,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor, width: 1),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryDeep.withValues(alpha: 0.14),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                    BoxShadow(
                      color: AppColors.primaryDeep.withValues(alpha: 0.06),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(19),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 13, 12, 13),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: badgeGradient,
                                ),
                                borderRadius: BorderRadius.circular(13),
                                boxShadow: [
                                  BoxShadow(
                                    color: accentColor.withValues(alpha: 0.28),
                                    blurRadius: 8,
                                    offset: const Offset(0, 3),
                                  ),
                                ],
                              ),
                              child: Icon(
                                icon,
                                color: AppColors.surface,
                                size: 21,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    widget.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.custom(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textHeading,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    widget.message,
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTextStyles.caption.copyWith(
                                      fontSize: 12.5,
                                      color: AppColors.textSecondary,
                                      height: 1.38,
                                    ),
                                  ),
                                  if (widget.actionLabel != null &&
                                      widget.onAction != null) ...[
                                    const SizedBox(height: 8),
                                    Material(
                                      color: accentColor,
                                      borderRadius: BorderRadius.circular(10),
                                      child: InkWell(
                                        onTap: widget.onAction,
                                        borderRadius: BorderRadius.circular(10),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 6,
                                          ),
                                          child: Text(
                                            widget.actionLabel!,
                                            style: AppTextStyles.caption
                                                .copyWith(
                                              color: AppColors.surface,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Material(
                              color: AppColors.surfaceMuted,
                              shape: const CircleBorder(),
                              child: InkWell(
                                onTap: widget.onDismiss,
                                customBorder: const CircleBorder(),
                                child: const SizedBox(
                                  width: 28,
                                  height: 28,
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 16,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      AnimatedBuilder(
                        animation: _progressController,
                        builder: (context, _) {
                          return Align(
                            alignment: Alignment.centerLeft,
                            child: FractionallySizedBox(
                              widthFactor: _progressController.value
                                  .clamp(0.0, 1.0),
                              child: Container(
                                height: 3,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: badgeGradient,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
