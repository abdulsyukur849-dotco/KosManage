import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../controllers/app_controller.dart';
import '../models/app_record.dart';
import '../widgets/kos_form_controls.dart';
import '../widgets/kos_toast.dart';
import 'formatters.dart';

/// Helper untuk mengirim pengingat tagihan atau kwitansi pelunasan via WhatsApp.
abstract final class WhatsAppHelper {
  /// Menormalisasi nomor HP Indonesia ke format internasional tanpa `+` (`628xxx`).
  ///
  /// Menghapus spasi, tanda `-`, `+`, dan karakter non-digit lainnya, lalu
  /// mengganti awalan `0` menjadi `62`.
  static String normalizePhone(String rawPhone) {
    var digits = rawPhone.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return '';

    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (digits.startsWith('8')) {
      digits = '62$digits';
    }

    if (digits.length < 9) return '';
    return digits;
  }

  static String _formatRoomLabel(String roomNumber) {
    final trimmed = roomNumber.trim();
    if (trimmed.isEmpty || trimmed == '—') return '—';
    if (trimmed.toLowerCase().startsWith('kamar')) return trimmed;
    return 'Kamar $trimmed';
  }

  /// Menyusun pesan otomatis WhatsApp berdasarkan status tagihan
  /// (`Lunas` -> kwitansi pembayaran, selain itu -> pengingat sopan).
  static String buildPaymentMessage({
    required String tenantName,
    required String roomNumber,
    required String periodLabel,
    required double amount,
    required String status,
    required String dueDateLabel,
    String? paymentMethod,
  }) {
    final roomLabel = _formatRoomLabel(roomNumber);
    final formattedAmount = rupiahCompact(amount);
    final isPaid = status == 'Lunas';

    if (isPaid) {
      final methodLine =
          paymentMethod != null && paymentMethod.trim().isNotEmpty
              ? '\n• Metode: ${paymentMethod.trim()}'
              : '';

      return 'Halo Kak $tenantName,\n\n'
          'Terima kasih! Pembayaran sewa kos Anda telah kami terima dan berstatus *LUNAS*.\n\n'
          '*Bukti / Kwitansi Pembayaran*\n'
          '• Penghuni: $tenantName\n'
          '• Kamar: $roomLabel\n'
          '• Periode: $periodLabel\n'
          '• Nominal: $formattedAmount'
          '$methodLine\n\n'
          'Terima kasih atas kerja samanya.\n'
          '— Pengelola KosManage';
    }

    return 'Halo Kak $tenantName,\n\n'
        'Izin mengingatkan mengenai tagihan sewa kos Anda yang saat ini berstatus *$status*.\n\n'
        '*Rincian Tagihan*\n'
        '• Penghuni: $tenantName\n'
        '• Kamar: $roomLabel\n'
        '• Periode: $periodLabel\n'
        '• Nominal: $formattedAmount\n'
        '• Jatuh Tempo: $dueDateLabel\n\n'
        'Mohon konfirmasinya apabila pembayaran sudah dilakukan. Terima kasih banyak.\n'
        '— Pengelola KosManage';
  }

  /// Membuka WhatsApp (`https://wa.me/...`) untuk mengirim pengingat/kwitansi
  /// dari [payment], dengan fallback salin pesan ke clipboard jika gagal.
  static Future<void> sendPaymentMessage({
    required BuildContext context,
    required AppRecord payment,
    required AppController store,
  }) async {
    final tenantId = payment.text('tenant_id');
    final tenant = store.find(RecordKind.tenant, tenantId);
    final tenantName = store.tenantName(tenantId);
    final roomId = tenant?.text('room_id') ?? '';
    final roomNumber = roomId.isNotEmpty
        ? store.roomName(roomId)
        : payment.text('room_number');
    final rawPhone = tenant?.text('phone') ?? payment.text('phone');
    final normalizedPhone = normalizePhone(rawPhone);

    final periodDate = DateTime.tryParse(payment.text('period'));
    final periodLabel = periodDate != null
        ? monthLabel(periodDate)
        : payment.text('period');
    final dueDateLabel = formatIndonesianDate(payment.text('due_date'));
    final status = store.status(RecordKind.payment, payment);

    final message = buildPaymentMessage(
      tenantName: tenantName,
      roomNumber: roomNumber,
      periodLabel: periodLabel,
      amount: payment.number('amount'),
      status: status,
      dueDateLabel: dueDateLabel,
      paymentMethod: payment.text('method'),
    );

    if (normalizedPhone.isEmpty) {
      if (!context.mounted) return;
      _showFallbackSnackBar(
        context,
        text: 'Nomor WhatsApp penghuni belum tersedia atau tidak valid.',
        messageToCopy: message,
      );
      return;
    }

    final uri = Uri.parse(
      'https://wa.me/$normalizedPhone?text=${Uri.encodeComponent(message)}',
    );

    var launched = false;
    try {
      launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      launched = false;
    }

    if (!launched && context.mounted) {
      _showFallbackSnackBar(
        context,
        text: 'Tidak dapat membuka WhatsApp di perangkat ini.',
        messageToCopy: message,
      );
    }
  }

  static void _showFallbackSnackBar(
    BuildContext context, {
    required String text,
    required String messageToCopy,
  }) {
    KosToast.show(
      context,
      title: 'WhatsApp Tidak Terbuka',
      message: text,
      type: KosToastType.error,
      duration: const Duration(milliseconds: 4500),
      actionLabel: 'Salin Pesan',
      onAction: () async {
        await Clipboard.setData(ClipboardData(text: messageToCopy));
        if (!context.mounted) return;
        KosToast.show(
          context,
          title: 'Berhasil Disalin',
          message: 'Pesan tagihan berhasil disalin ke clipboard.',
          type: KosToastType.success,
        );
      },
    );
  }
}
