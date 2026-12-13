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

/// Menampilkan notifikasi melayang custom bergaya KosManage di bagian **atas**
/// layar (menggantikan `SnackBar` default Material di bawah layar).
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
          top: topInset + 10,
          left: 16,
          right: 16,
          child: _KosTopToastBanner(
            key: bannerKey,
            title: title ?? _defaultTitle(type),
            message: message,
            type: type,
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
  final String? actionLabel;
  final VoidCallback? onAction;
  final Future<void> Function() onDismiss;
  final VoidCallback onSwipedDismiss;

  const _KosTopToastBanner({
    super.key,
    required this.title,
    required this.message,
    required this.type,
    this.actionLabel,
    this.onAction,
    required this.onDismiss,
    required this.onSwipedDismiss,
  });

  @override
  State<_KosTopToastBanner> createState() => _KosTopToastBannerState();
}

class _KosTopToastBannerState extends State<_KosTopToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<Offset> _slideAnimation;
  late final Animation<double> _fadeAnimation;
  final Key _dismissKey = UniqueKey();
  bool _dismissing = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
      reverseDuration: const Duration(milliseconds: 200),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, -1.1),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      ),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
      reverseCurve: Curves.easeIn,
    );
    _controller.forward();
  }

  Future<void> dismiss() async {
    if (_dismissing || !mounted) return;
    _dismissing = true;
    try {
      await _controller.reverse();
    } catch (_) {
      // Abaikan jika controller sudah dilepas.
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final (
      Color accentColor,
      Color iconBg,
      Color borderColor,
      IconData icon,
    ) = switch (widget.type) {
      KosToastType.success => (
          AppColors.primary,
          AppColors.statusOccupiedBg,
          AppColors.primary.withValues(alpha: 0.25),
          Icons.check_circle_rounded,
        ),
      KosToastType.error => (
          AppColors.danger,
          AppColors.dangerLight,
          AppColors.danger.withValues(alpha: 0.28),
          Icons.error_rounded,
        ),
      KosToastType.info => (
          AppColors.statusEmptyText,
          AppColors.warningLight,
          AppColors.emptyActionBorder,
          Icons.notifications_active_rounded,
        ),
    };

    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Dismissible(
          key: _dismissKey,
          direction: DismissDirection.up,
          onDismissed: (_) => widget.onSwipedDismiss(),
          child: Material(
            color: Colors.transparent,
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor, width: 1.2),
                boxShadow: AppShadows.dialog,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        width: 4.5,
                        color: accentColor,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Container(
                                width: 36,
                                height: 36,
                                decoration: BoxDecoration(
                                  color: iconBg,
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(
                                  icon,
                                  color: accentColor,
                                  size: 20,
                                ),
                              ),
                              const SizedBox(width: 11),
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
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: accentColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      widget.message,
                                      maxLines: 3,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.caption.copyWith(
                                        fontSize: 12.5,
                                        color: AppColors.textPrimary,
                                        height: 1.35,
                                      ),
                                    ),
                                    if (widget.actionLabel != null &&
                                        widget.onAction != null) ...[
                                      const SizedBox(height: 8),
                                      Material(
                                        color: iconBg,
                                        borderRadius: BorderRadius.circular(8),
                                        child: InkWell(
                                          onTap: widget.onAction,
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 5,
                                            ),
                                            child: Text(
                                              widget.actionLabel!,
                                              style: AppTextStyles.caption
                                                  .copyWith(
                                                color: accentColor,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(width: 4),
                              InkWell(
                                onTap: widget.onDismiss,
                                borderRadius: BorderRadius.circular(14),
                                child: const Padding(
                                  padding: EdgeInsets.all(6),
                                  child: Icon(
                                    Icons.close_rounded,
                                    size: 17,
                                    color: AppColors.textMuted,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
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
