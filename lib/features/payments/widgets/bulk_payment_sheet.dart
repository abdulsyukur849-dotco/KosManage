import 'package:flutter/material.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_text_styles.dart';
import '../../../core/controllers/app_controller.dart';
import '../../../core/models/app_record.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/kos_form_controls.dart';
import '../../../core/widgets/kos_toast.dart';

class _BulkBillTarget {
  final AppRecord tenant;
  final String roomNumber;
  final double price;

  const _BulkBillTarget({
    required this.tenant,
    required this.roomNumber,
    required this.price,
  });
}

/// Menampilkan *bottom sheet* pembuatan tagihan bulanan massal untuk seluruh
/// penghuni berstatus Aktif yang belum memiliki tagihan pada periode terpilih.
Future<void> showBulkPaymentSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => const _BulkPaymentSheet(),
  );
}

class _BulkPaymentSheet extends StatefulWidget {
  const _BulkPaymentSheet();

  @override
  State<_BulkPaymentSheet> createState() => _BulkPaymentSheetState();
}

class _BulkPaymentSheetState extends State<_BulkPaymentSheet> {
  late DateTime _period;
  late DateTime _dueDate;
  bool _dueDateEditedManually = false;

  bool _generating = false;
  int _processedCount = 0;
  int _totalToGenerate = 0;

  AppController get _store => AppController.instance;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _period = DateTime(now.year, now.month, 1);
    _dueDate = DateTime(now.year, now.month, 10);
  }

  bool _hasExistingBill(String tenantId, DateTime period) {
    return _store.items(RecordKind.payment).any((payment) {
      if (payment.text('tenant_id') != tenantId) return false;
      final existingPeriod = DateTime.tryParse(payment.text('period'));
      return existingPeriod != null &&
          existingPeriod.year == period.year &&
          existingPeriod.month == period.month;
    });
  }

  double _resolveRoomPrice(AppRecord tenant) {
    final room = _store.find(RecordKind.room, tenant.text('room_id'));
    if (room != null) {
      return room.number('price');
    }
    return tenant.number('monthly_price');
  }

  @override
  Widget build(BuildContext context) {
    final activeTenants = _store.activeTenants;
    final eligibleTargets = <_BulkBillTarget>[];
    var alreadyBilledCount = 0;
    var missingPriceCount = 0;

    for (final tenant in activeTenants) {
      if (_hasExistingBill(tenant.id, _period)) {
        alreadyBilledCount++;
        continue;
      }

      final price = _resolveRoomPrice(tenant);
      if (price <= 0) {
        missingPriceCount++;
        continue;
      }

      eligibleTargets.add(
        _BulkBillTarget(
          tenant: tenant,
          roomNumber: _store.roomName(tenant.text('room_id')),
          price: price,
        ),
      );
    }

    final estimatedTotal = eligibleTargets.fold<double>(
      0.0,
      (sum, item) => sum + item.price,
    );
    final periodText = monthLabel(_period);
    final canSubmit = !_generating && eligibleTargets.isNotEmpty;

    return PopScope(
      canPop: !_generating,
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.86,
        ),
        decoration: const BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              20,
              10,
              20,
              MediaQuery.of(context).viewInsets.bottom + 20,
            ),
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
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.iconSurface,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.playlist_add_check_rounded,
                        color: AppColors.primary,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Buat Tagihan Massal',
                            style: AppTextStyles.cardTitle,
                          ),
                          Text(
                            'Generate tagihan bulanan untuk seluruh penghuni aktif',
                            style: AppTextStyles.caption,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: _generating
                          ? null
                          : () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  'Periode tagihan *',
                  style: AppTextStyles.label.copyWith(
                    fontSize: 13,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                KosDateFormField(
                  value: dateOnly(_period),
                  title: 'Periode Tagihan',
                  hint: 'Pilih periode tagihan',
                  enabled: !_generating,
                  displayFormatter: formatIndonesianMonthYear,
                  onChanged: (raw) {
                    final parsed = DateTime.tryParse(raw);
                    if (parsed == null) return;
                    setState(() {
                      _period = DateTime(parsed.year, parsed.month, 1);
                      if (!_dueDateEditedManually) {
                        _dueDate = DateTime(parsed.year, parsed.month, 10);
                      }
                    });
                  },
                ),
                const SizedBox(height: 14),
                Text(
                  'Tanggal jatuh tempo *',
                  style: AppTextStyles.label.copyWith(
                    fontSize: 13,
                    letterSpacing: 0,
                  ),
                ),
                const SizedBox(height: 6),
                KosDateFormField(
                  value: dateOnly(_dueDate),
                  title: 'Tanggal Jatuh Tempo',
                  hint: 'Pilih tanggal jatuh tempo',
                  enabled: !_generating,
                  onChanged: (raw) {
                    final parsed = DateTime.tryParse(raw);
                    if (parsed == null) return;
                    setState(() {
                      _dueDate = DateTime(parsed.year, parsed.month, parsed.day);
                      _dueDateEditedManually = true;
                    });
                  },
                ),
                const SizedBox(height: 16),
                _buildSummaryBox(
                  activeCount: activeTenants.length,
                  eligibleTargets: eligibleTargets,
                  alreadyBilledCount: alreadyBilledCount,
                  missingPriceCount: missingPriceCount,
                  estimatedTotal: estimatedTotal,
                  periodText: periodText,
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 46,
                        child: OutlinedButton(
                          onPressed: _generating
                              ? null
                              : () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.surfaceMuted,
                            foregroundColor: AppColors.textDialog,
                            side: const BorderSide(
                              color: AppColors.borderDialog,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.card),
                            ),
                          ),
                          child: const Text('Batal'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 2,
                      child: SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: canSubmit
                              ? () => _executeBulkGenerate(eligibleTargets)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.card),
                            ),
                          ),
                          child: _generating
                              ? Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.surface,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Membuat $_processedCount/$_totalToGenerate...',
                                    ),
                                  ],
                                )
                              : Text(
                                  eligibleTargets.isEmpty
                                      ? 'Tidak Ada Tagihan Baru'
                                      : 'Buat ${eligibleTargets.length} Tagihan',
                                ),
                        ),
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

  Widget _buildSummaryBox({
    required int activeCount,
    required List<_BulkBillTarget> eligibleTargets,
    required int alreadyBilledCount,
    required int missingPriceCount,
    required double estimatedTotal,
    required String periodText,
  }) {
    if (activeCount == 0) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.warningLight,
          borderRadius: BorderRadius.circular(AppRadius.card),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: AppColors.statusEmptyText,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Belum ada penghuni berstatus Aktif yang dapat dibuatkan tagihan.',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.statusEmptyText,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (eligibleTargets.isEmpty) {
      final message = missingPriceCount > 0 && alreadyBilledCount == 0
          ? 'Harga sewa kamar penghuni aktif belum diatur.'
          : 'Semua tagihan penghuni aktif untuk $periodText sudah dibuat.';

      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.iconSurface,
          borderRadius: BorderRadius.circular(AppRadius.card),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.check_circle_outline_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.textCardTitle,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      );
    }

    final preview = eligibleTargets.take(4).toList();
    final remaining = eligibleTargets.length - preview.length;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.iconSurface,
        borderRadius: BorderRadius.circular(AppRadius.card),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 1),
                child: Icon(
                  Icons.receipt_long_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Akan membuat ${eligibleTargets.length} tagihan baru untuk $periodText',
                      style: AppTextStyles.bodySemiBold.copyWith(
                        fontSize: 13.5,
                        color: AppColors.textCardTitle,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Total estimasi: ${rupiahCompact(estimatedTotal)}',
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (alreadyBilledCount > 0) ...[
                      const SizedBox(height: 2),
                      Text(
                        '$alreadyBilledCount penghuni sudah memiliki tagihan di periode ini dan akan dilewati.',
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 8),
          ...preview.map(
            (target) => Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${target.tenant.text('name')} (Kamar ${target.roomNumber})',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.caption.copyWith(
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    rupiahCompact(target.price),
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textCardTitle,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (remaining > 0)
            Text(
              '+ $remaining penghuni aktif lainnya',
              style: AppTextStyles.micro.copyWith(
                color: AppColors.textMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _executeBulkGenerate(List<_BulkBillTarget> targets) async {
    if (_generating || targets.isEmpty) return;

    setState(() {
      _generating = true;
      _processedCount = 0;
      _totalToGenerate = targets.length;
    });

    final periodStr = dateOnly(_period);
    final dueDateStr = dateOnly(_dueDate);
    final periodText = monthLabel(_period);

    var createdCount = 0;
    var failedCount = 0;

    for (final target in targets) {
      try {
        await _store.save(
          RecordKind.payment,
          {
            'tenant_id': target.tenant.id,
            'period': periodStr,
            'amount': target.price,
            'due_date': dueDateStr,
            'status': 'Belum Bayar',
            'method': '',
            'note': 'Tagihan sewa bulan $periodText',
          },
        );
        createdCount++;
      } catch (_) {
        failedCount++;
      }

      if (mounted) {
        setState(() => _processedCount++);
      }
    }

    await _store.load();

    if (!mounted) return;

    final summaryMessage = failedCount == 0
        ? 'Berhasil membuat $createdCount tagihan untuk $periodText.'
        : 'Berhasil membuat $createdCount tagihan ($failedCount gagal) untuk $periodText.';

    KosToast.show(
      context,
      title: failedCount == 0 ? 'Tagihan Massal Dibuat' : 'Sebagian Berhasil',
      message: summaryMessage,
      type: failedCount == 0 ? KosToastType.success : KosToastType.info,
    );

    Navigator.pop(context);
  }
}
