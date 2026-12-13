// lib/core/widgets/feature_pages.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../../features/payments/widgets/bulk_payment_sheet.dart';
import '../constants/feature_schema.dart';
import '../controllers/app_controller.dart';
import '../controllers/feature_controller.dart';
import '../models/app_record.dart';
import '../utils/formatters.dart';
import '../utils/validators.dart';
import '../utils/whatsapp_helper.dart';
import 'custom_button.dart';
import 'kos_card.dart';
import 'kos_form_controls.dart';
import 'kos_scaffold.dart';
import 'kos_toast.dart';
import 'loading_widget.dart';
import 'status_badge.dart';

void showMessage(
  BuildContext context,
  Object message, {
  KosToastType? type,
  String? title,
}) {
  KosToast.showAuto(
    context,
    message,
    type: type,
    title: title,
  );
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String message,
) async {
  return await showDialog<bool>(
        context: context,
        builder: (dialogContext) => Dialog(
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
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: AppColors.warningLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.help_outline_rounded,
                    color: AppColors.statusEmptyText,
                    size: 22,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: AppTextStyles.title.copyWith(
                    color: AppColors.textDialog,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  message,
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
                          onPressed: () => Navigator.pop(dialogContext, false),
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
                          onPressed: () => Navigator.pop(dialogContext, true),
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
        ),
      ) ??
      false;
}

String recordTitle(
  RecordKind kind,
  AppRecord item,
) {
  final store = AppController.instance;

  return switch (kind) {
    RecordKind.room => item.text('number'),
    RecordKind.tenant => item.text('name'),
    RecordKind.payment => store.tenantName(item.text('tenant_id')),
    RecordKind.expense => item.text('description'),
    RecordKind.complaint => item.text('title'),
  };
}

String recordSubtitle(
  RecordKind kind,
  AppRecord item,
) {
  final store = AppController.instance;

  final periodDate = DateTime.tryParse(
    item.text('period'),
  );

  final period = periodDate == null
      ? item.text('period')
      : monthLabel(periodDate);

  return switch (kind) {
    RecordKind.room => '${rupiahCompact(item.number('price'))}/bulan',
    RecordKind.tenant =>
      'Kamar ${store.roomName(item.text('room_id'))} • ${item.text('phone')}',
    RecordKind.payment => '$period • ${rupiahCompact(item.number('amount'))}',
    RecordKind.expense =>
      '${item.text('category')} • ${displayDate(item.text('date'))}',
    RecordKind.complaint =>
      '${store.tenantName(item.text('tenant_id'))} • ${displayDate(item.text('date'))}',
  };
}

class FeatureListPage extends StatefulWidget {
  final FeatureController controller;

  const FeatureListPage({
    super.key,
    required this.controller,
  });

  @override
  State<FeatureListPage> createState() => _FeatureListPageState();
}

class _FeatureListPageState extends State<FeatureListPage> {
  final _searchController = TextEditingController();
  String _search = '';
  String _filter = 'Semua';

  FeatureController get controller => widget.controller;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final schema = FeatureSchema.of(controller.kind);
    final store = controller.store;

    return Obx(() {
      final records = controller.items.where((item) {
          final text = [
            recordTitle(controller.kind, item),
            recordSubtitle(controller.kind, item),
          ].join(' ').toLowerCase();

          final matchesSearch = text.contains(
            _search.toLowerCase(),
          );

          final filterValue = controller.kind == RecordKind.expense
              ? item.text('category')
              : store.status(controller.kind, item);

          final matchesFilter = _filter == 'Semua' ||
              filterValue.toLowerCase() == _filter.toLowerCase();

          return matchesSearch && matchesFilter;
        }).toList();

        return KosScaffold(
          title: schema.title,
          subtitle: schema.subtitle,
          navigationIndex: schema.navigationIndex,
          onRefresh: store.load,
          actions: controller.kind == RecordKind.payment
              ? [
                  _buildBulkActionButton(store.loading),
                ]
              : null,
          floatingActionButton: _buildPillFab(schema, store.loading),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Kolom pencarian bergaya Manajemen Kamar
              Container(
                height: 46,
                decoration: BoxDecoration(
                  color: AppColors.surfaceWarm,
                  borderRadius: BorderRadius.circular(AppRadius.searchBar),
                  boxShadow: AppShadows.roomCard,
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() => _search = value);
                  },
                  style: AppTextStyles.body,
                  decoration: InputDecoration(
                    hintText: 'Cari ${schema.singular.toLowerCase()}...',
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
                    suffixIcon: _search.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _search = '');
                            },
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textSearchHint,
                            ),
                          )
                        : null,
                  ),
                ),
              ),
              const SizedBox(height: 14),

              if (schema.filters.isNotEmpty) ...[
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: schema.filters.map((value) {
                      final isActive = _filter == value;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: KosFilterPill(
                          label: value,
                          isActive: isActive,
                          onTap: () => setState(() => _filter = value),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
              ],

              Row(
                children: [
                  Expanded(
                    child: Text(
                      schema.title,
                      style: AppTextStyles.title,
                    ),
                  ),
                  Text(
                    '${records.length} data',
                    style: AppTextStyles.subtitle,
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (store.error != null)
                KosCard(
                  color: AppColors.dangerLight,
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warning_amber_rounded,
                        color: AppColors.danger,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          store.error!,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.danger,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              if (store.loading && records.isEmpty)
                const LoadingWidget(message: 'Memuat data...')
              else if (records.isEmpty)
                _buildEmptyState(
                  schema: schema,
                  hasActiveFilter:
                      _search.trim().isNotEmpty || _filter != 'Semua',
                  hasSourceData: controller.items.isNotEmpty,
                )
              else
                ...records.map(_recordCard),
            ],
          ),
        );
      });
  }

  Widget _buildEmptyState({
    required FeatureSchema schema,
    required bool hasActiveFilter,
    required bool hasSourceData,
  }) {
    final isFilteredEmpty = hasActiveFilter || hasSourceData;
    final emptyTitle = isFilteredEmpty
        ? 'Tidak ada data yang sesuai'
        : 'Belum ada ${schema.singular.toLowerCase()}';
    final filterTarget = controller.kind == RecordKind.expense
        ? 'filter kategori'
        : 'filter status';
    final emptySubtitle = isFilteredEmpty
        ? (schema.filters.isNotEmpty
            ? 'Coba ubah kata kunci pencarian atau pilih $filterTarget lainnya.'
            : 'Coba ubah kata kunci pencarian untuk menemukan data lainnya.')
        : 'Ketuk tombol "+ Tambah ${schema.singular}" untuk menambahkan data baru.';

    return KosCard(
      color: AppColors.surfaceWarm,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: const BoxDecoration(
              color: AppColors.iconSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _iconFor(controller.kind),
              color: AppColors.primary,
              size: 24,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            emptyTitle,
            style: AppTextStyles.cardTitle,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            emptySubtitle,
            style: AppTextStyles.caption,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBulkActionButton(bool loading) {
    return Material(
      color: AppColors.surface.withValues(alpha: 0.2),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.monthPill),
        side: BorderSide(
          color: AppColors.surface.withValues(alpha: 0.22),
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: loading ? null : () => showBulkPaymentSheet(context),
        borderRadius: BorderRadius.circular(AppRadius.monthPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.playlist_add_check_rounded,
                size: 16,
                color: AppColors.surface,
              ),
              const SizedBox(width: 5),
              Text(
                'Buat Massal',
                style: AppTextStyles.caption.copyWith(
                  color: AppColors.surface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPillFab(FeatureSchema schema, bool loading) {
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
          onTap: loading
              ? null
              : () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FeatureFormPage(
                        controller: controller,
                      ),
                    ),
                  );
                },
          borderRadius: BorderRadius.circular(AppRadius.fab),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.add_rounded,
                  size: 18,
                  color: AppColors.surface,
                ),
                const SizedBox(width: 6),
                Text(
                  'Tambah ${schema.singular}',
                  style: const TextStyle(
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

  IconData _iconFor(RecordKind kind) {
    return switch (kind) {
      RecordKind.room => Icons.bed_outlined,
      RecordKind.tenant => Icons.person_outline_rounded,
      RecordKind.payment => Icons.receipt_long_outlined,
      RecordKind.expense => Icons.payments_outlined,
      RecordKind.complaint => Icons.build_outlined,
    };
  }

  Widget _recordCard(AppRecord item) {
    final store = controller.store;
    final status = store.status(controller.kind, item);

    return KosCard(
      color: AppColors.surfaceWarm,
      borderRadius: AppRadius.roomCard,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FeatureDetailPage(
              controller: controller,
              id: item.id,
            ),
          ),
        );
      },
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.iconSurface,
              shape: BoxShape.circle,
            ),
            child: Icon(
              _iconFor(controller.kind),
              color: AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  recordTitle(controller.kind, item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.cardTitle.copyWith(
                    color: AppColors.textHeading,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  recordSubtitle(controller.kind, item),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.subtitle.copyWith(
                    color: const Color(0xFF48504A),
                  ),
                ),
                if (controller.kind == RecordKind.expense) ...[
                  const SizedBox(height: 4),
                  Text(
                    rupiahCompact(item.number('amount')),
                    style: AppTextStyles.bodySemiBold.copyWith(
                      color: AppColors.expenseText,
                    ),
                  ),
                ],
                if (status.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      StatusBadge(status),
                      if (controller.kind == RecordKind.payment)
                        _buildWhatsAppChip(item, store),
                    ],
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: 6),
          const Icon(
            Icons.chevron_right_rounded,
            color: AppColors.textSearchHint,
            size: 20,
          ),
        ],
      ),
    );
  }
  Widget _buildWhatsAppChip(AppRecord payment, AppController store) {
    return Material(
      color: const Color(0xFFE3F5EA),
      borderRadius: BorderRadius.circular(AppRadius.badge),
      child: InkWell(
        onTap: () {
          WhatsAppHelper.sendPaymentMessage(
            context: context,
            payment: payment,
            store: store,
          );
        },
        borderRadius: BorderRadius.circular(AppRadius.badge),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.chat_outlined,
                size: 13.5,
                color: Color(0xFF13734C),
              ),
              const SizedBox(width: 4),
              Text(
                'Kirim WA',
                style: AppTextStyles.badge.copyWith(
                  fontSize: 11.5,
                  color: const Color(0xFF13734C),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class FeatureFormPage extends StatefulWidget {
  final FeatureController controller;
  final String? id;

  const FeatureFormPage({
    super.key,
    required this.controller,
    this.id,
  });

  @override
  State<FeatureFormPage> createState() => _FeatureFormPageState();
}

class _FeatureFormPageState extends State<FeatureFormPage> {
  final _formKey = GlobalKey<FormState>();

  final Map<String, TextEditingController> _fields = {};
  final Set<String> _facilities = {};
  final TextEditingController _initialPaymentAmount = TextEditingController();
  String _initialPaymentMethod = 'Tunai';

  bool _saving = false;

  bool get _isNewTenant =>
      controller.kind == RecordKind.tenant && widget.id == null;

  FeatureController get controller => widget.controller;

  FeatureSchema get schema => FeatureSchema.of(controller.kind);

  AppRecord? get existing {
    return widget.id == null ? null : controller.find(widget.id!);
  }

  @override
  void initState() {
    super.initState();

    final now = DateTime.now();
    final firstDayOfMonth = DateTime(now.year, now.month, 1);

    for (final field in schema.fields) {
      var value = existing?.text(field.key) ?? '';

      // Rapikan nominal DECIMAL dari MySQL (mis. "600000.00" -> "600000")
      if (field.type == 'money' && value.isNotEmpty) {
        final parsed = double.tryParse(value);
        if (parsed != null && parsed == parsed.roundToDouble()) {
          value = parsed.round().toString();
        }
      }

      if (value.isEmpty && widget.id == null) {
        if (field.type == 'date' && field.required) {
          value = dateOnly(now);
        }

        if (field.key == 'period') {
          value = dateOnly(firstDayOfMonth);
        }

        if (field.key == 'due_date') {
          value = dateOnly(
            now.add(const Duration(days: 7)),
          );
        }

        if (field.type == 'select' && field.options.isNotEmpty) {
          value = field.options.first;
        }
      }

      _fields[field.key] = TextEditingController(text: value);
    }

    _facilities.addAll(
      (existing?.strings('facilities') ?? []).map(
        (item) => item.trim().toLowerCase() == 'kamar mandi'
            ? 'Kamar mandi dalam'
            : item,
      ),
    );
  }

  @override
  void dispose() {
    for (final field in _fields.values) {
      field.dispose();
    }
    _initialPaymentAmount.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KosScaffold(
      title: '${widget.id == null ? 'Tambah' : 'Edit'} ${schema.singular}',
      subtitle: 'Lengkapi informasi ${schema.singular.toLowerCase()}.',
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            KosCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...schema.fields.map(_buildField),
                  if (controller.kind == RecordKind.room) ...[
                    const Text(
                      'Fasilitas kamar',
                      style: AppTextStyles.label,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: {
                        'Kasur',
                        'Lemari',
                        'Wi-Fi',
                        'AC',
                        'Kamar mandi dalam',
                        ..._facilities,
                      }.map((facility) {
                        final selected = _facilities.contains(facility);
                        return FilterChip(
                          label: Text(facility),
                          selected: selected,
                          selectedColor: AppColors.primary,
                          backgroundColor: AppColors.chipSurface,
                          checkmarkColor: AppColors.surface,
                          labelStyle: AppTextStyles.caption.copyWith(
                            color: selected
                                ? AppColors.surface
                                : AppColors.textCardTitle,
                            fontWeight: FontWeight.w600,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(AppRadius.chip),
                            side: const BorderSide(color: AppColors.border),
                          ),
                          onSelected: _saving
                              ? null
                              : (isSelected) {
                                  setState(() {
                                    if (isSelected) {
                                      _facilities.add(facility);
                                    } else {
                                      _facilities.remove(facility);
                                    }
                                  });
                                },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    '* Wajib diisi',
                    style: AppTextStyles.caption,
                  ),
                ],
              ),
            ),
            if (_isNewTenant) _buildInitialPaymentCard(),
            const SizedBox(height: 8),
            CustomButton(
              text: widget.id == null
                  ? 'Simpan ${schema.singular}'
                  : 'Simpan Perubahan',
              loading: _saving,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInitialPaymentCard() {
    return KosCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: const BoxDecoration(
                  color: AppColors.statusOccupiedBg,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.payments_outlined,
                  size: 18,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Pembayaran Awal Masuk Kos',
                      style: AppTextStyles.cardTitle,
                    ),
                    Text(
                      'Wajib untuk penghuni baru (bulan pertama)',
                      style: AppTextStyles.caption,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'Nominal pembayaran awal *',
            style: AppTextStyles.label.copyWith(
              fontSize: 13,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _initialPaymentAmount,
            enabled: !_saving,
            style: AppTextStyles.body,
            textAlignVertical: TextAlignVertical.center,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              hintText: 'Otomatis terisi saat kamar dipilih',
              prefixIcon: KosCurrencyPrefix(enabled: !_saving),
              prefixIconConstraints: KosCurrencyPrefix.constraints,
            ),
            validator: Validators.amount,
          ),
          const SizedBox(height: 14),
          Text(
            'Metode pembayaran awal *',
            style: AppTextStyles.label.copyWith(
              fontSize: 13,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          KosChoiceGroupField(
            value: _initialPaymentMethod,
            enabled: !_saving,
            options: const [
              KosOptionItem(
                value: 'Tunai',
                label: 'Tunai',
                icon: Icons.payments_outlined,
              ),
              KosOptionItem(
                value: 'Transfer bank',
                label: 'Transfer bank',
                icon: Icons.account_balance_outlined,
              ),
              KosOptionItem(
                value: 'Lainnya',
                label: 'Lainnya',
                icon: Icons.account_balance_wallet_outlined,
              ),
            ],
            onChanged: (value) {
              setState(() => _initialPaymentMethod = value);
            },
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.iconSurface,
              borderRadius: BorderRadius.circular(AppRadius.chip),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 1),
                  child: Icon(
                    Icons.check_circle_outline_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Pembayaran awal bulan pertama otomatis dicatat berstatus Lunas dan langsung masuk ke Pemasukan kos.',
                    style: AppTextStyles.caption.copyWith(
                      color: AppColors.textCardTitle,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _optionIconFor(String value) {
    return switch (value.toLowerCase()) {
      'kosong' => Icons.door_front_door_outlined,
      'terisi' => Icons.bed_rounded,
      'perbaikan' => Icons.build_outlined,
      'aktif' => Icons.check_circle_outline_rounded,
      'keluar' => Icons.exit_to_app_rounded,
      'utilitas' => Icons.bolt_outlined,
      'perawatan' => Icons.handyman_outlined,
      'kebersihan' => Icons.cleaning_services_outlined,
      'menunggu' => Icons.schedule_rounded,
      'diproses' => Icons.sync_rounded,
      'selesai' => Icons.task_alt_rounded,
      _ => Icons.category_outlined,
    };
  }

  Widget _buildField(FieldSpec spec) {
    final fieldController = _fields[spec.key]!;

    final label = spec.required
        ? '${spec.label} *'
        : '${spec.label} (opsional)';

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: AppTextStyles.label.copyWith(
              fontSize: 13,
              letterSpacing: 0,
            ),
          ),
          const SizedBox(height: 6),
          _buildFieldInput(spec, fieldController),
        ],
      ),
    );
  }

  Widget _buildFieldInput(
    FieldSpec spec,
    TextEditingController fieldController,
  ) {
    if (spec.type == 'date') {
      final isLeaseEndDate =
          controller.kind == RecordKind.tenant && spec.key == 'end_date';
      final isBillingPeriod =
          controller.kind == RecordKind.payment && spec.key == 'period';

      List<KosDatePreset>? quickPresets;
      DateTime? defaultInitialDate;

      if (isLeaseEndDate) {
        final rawStart = _fields['start_date']?.text.trim() ?? '';
        final parsedStart = DateTime.tryParse(rawStart);
        final now = DateTime.now();
        final baseDate = parsedStart != null
            ? DateTime(parsedStart.year, parsedStart.month, parsedStart.day)
            : DateTime(now.year, now.month, now.day);

        defaultInitialDate = baseDate;
        quickPresets = [
          KosDatePreset(label: '+1 Bulan', date: addMonths(baseDate, 1)),
          KosDatePreset(label: '+3 Bulan', date: addMonths(baseDate, 3)),
          KosDatePreset(label: '+6 Bulan', date: addMonths(baseDate, 6)),
          KosDatePreset(label: '+1 Tahun', date: addMonths(baseDate, 12)),
        ];
      }

      return KosDateFormField(
        value: fieldController.text,
        title: spec.label,
        hint: 'Pilih ${spec.label.toLowerCase()}',
        enabled: !_saving,
        optional: !spec.required,
        quickPresets: quickPresets,
        defaultInitialDate: defaultInitialDate,
        displayFormatter: isBillingPeriod ? formatIndonesianMonthYear : null,
        validator: spec.required ? Validators.required : null,
        onChanged: (value) {
          if (isBillingPeriod && value.isNotEmpty) {
            final parsed = DateTime.tryParse(value);
            fieldController.text = parsed != null
                ? dateOnly(DateTime(parsed.year, parsed.month, 1))
                : value;
          } else {
            fieldController.text = value;
          }
          setState(() {});
        },
      );
    }

    if (spec.type == 'select') {
      var values = spec.options.toList();

      // Cegah memilih status 'Terisi' secara manual saat kamar belum punya penghuni,
      // dan kunci ke 'Terisi' jika kamar masih memiliki penghuni aktif.
      if (controller.kind == RecordKind.room && spec.key == 'status') {
        final hasOccupant =
            widget.id != null && controller.store.occupant(widget.id!) != null;
        if (hasOccupant) {
          values = ['Terisi'];
        } else {
          values = ['Kosong', 'Perbaikan'];
        }
      }

      if (controller.kind == RecordKind.tenant &&
          widget.id == null &&
          spec.key == 'status') {
        values = ['Aktif'];
      }

      if (fieldController.text.isNotEmpty &&
          !values.contains(fieldController.text)) {
        fieldController.text = values.first;
      }

      return KosChoiceGroupField(
        value: fieldController.text,
        enabled: !_saving,
        validator: spec.required ? Validators.required : null,
        options: values
            .map(
              (v) => KosOptionItem(
                value: v,
                label: v,
                icon: _optionIconFor(v),
              ),
            )
            .toList(),
        onChanged: (value) {
          fieldController.text = value;
          setState(() {});
        },
      );
    }

    if (spec.type == 'room') {
      final selectedRoom = existing?.text('room_id');
      final roomOptions = controller.store.items(RecordKind.room).where((room) {
        return room.text('status') == 'Kosong' || room.id == selectedRoom;
      }).map((room) {
        return KosOptionItem(
          value: room.id,
          label: 'Kamar ${room.text('number')}',
          subtitle:
              '${rupiahCompact(room.number('price'))}/bulan • ${room.text('status')}',
          icon: Icons.bed_outlined,
        );
      }).toList();

      return KosSelectFormField(
        value: fieldController.text,
        title: 'Pilih Kamar',
        subtitle: 'Menampilkan kamar kosong yang tersedia',
        hint: 'Pilih kamar tersedia',
        leadingIcon: Icons.meeting_room_outlined,
        options: roomOptions,
        emptyMessage: 'Tidak ada kamar kosong yang tersedia saat ini.',
        enabled: !_saving,
        validator: spec.required ? Validators.required : null,
        onChanged: (value) {
          fieldController.text = value;

          if (_isNewTenant) {
            final room = controller.store.find(RecordKind.room, value);
            if (room != null) {
              _initialPaymentAmount.text =
                  room.number('price').round().toString();
            }
          }

          setState(() {});
        },
      );
    }

    if (spec.type == 'tenant') {
      final tenantOptions =
          controller.store.items(RecordKind.tenant).where((tenant) {
        return tenant.text('status') == 'Aktif' ||
            tenant.id == existing?.text('tenant_id');
      }).map((tenant) {
        final roomNumber = controller.store.roomName(tenant.text('room_id'));
        return KosOptionItem(
          value: tenant.id,
          label: tenant.text('name'),
          subtitle: 'Kamar $roomNumber • ${tenant.text('phone')}',
          icon: Icons.person_outline_rounded,
        );
      }).toList();

      return KosSelectFormField(
        value: fieldController.text,
        title: 'Pilih Penghuni',
        subtitle: 'Pilih penghuni aktif yang bersangkutan',
        hint: 'Pilih penghuni kos',
        leadingIcon: Icons.person_outline_rounded,
        options: tenantOptions,
        emptyMessage: 'Belum ada penghuni aktif yang terdaftar.',
        enabled: !_saving,
        validator: spec.required ? Validators.required : null,
        onChanged: (value) {
          fieldController.text = value;

          if (controller.kind == RecordKind.payment) {
            final tenant = controller.store.find(RecordKind.tenant, value);
            final room = controller.store.find(
              RecordKind.room,
              tenant?.text('room_id') ?? '',
            );
            final price = room != null
                ? room.number('price')
                : (tenant?.number('monthly_price') ?? 0);
            if (price > 0) {
              _fields['amount']!.text = price == price.roundToDouble()
                  ? price.round().toString()
                  : price.toString();
            }
          }

          setState(() {});
        },
      );
    }

    final isMoney = spec.type == 'money';

    return TextFormField(
      controller: fieldController,
      enabled: !_saving,
      style: AppTextStyles.body,
      textAlignVertical: isMoney ? TextAlignVertical.center : null,
      maxLines: spec.type == 'multiline' ? 3 : 1,
      keyboardType: switch (spec.type) {
        'money' => const TextInputType.numberWithOptions(decimal: true),
        'phone' => TextInputType.phone,
        _ => TextInputType.text,
      },
      decoration: InputDecoration(
        hintText: spec.hint ?? spec.label,
        prefixIcon: isMoney ? KosCurrencyPrefix(enabled: !_saving) : null,
        prefixIconConstraints: isMoney ? KosCurrencyPrefix.constraints : null,
      ),
      validator: (value) {
        if (!spec.required && (value == null || value.trim().isEmpty)) {
          return null;
        }

        if (spec.type == 'money') {
          return Validators.amount(value);
        }

        if (spec.type == 'phone') {
          return Validators.phone(value);
        }

        return spec.required ? Validators.required(value) : null;
      },
    );
  }

  Future<void> _save() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    try {
      final data = <String, dynamic>{
        ...?existing?.data,
        for (final entry in _fields.entries)
          entry.key: entry.value.text.trim(),
      };

      for (final field in schema.fields) {
        if (field.type == 'money') {
          data[field.key] = double.parse(
            _fields[field.key]!.text.trim(),
          );
        }
      }

      if (controller.kind == RecordKind.room) {
        data['facilities'] = _facilities.toList();
      }

      if (controller.kind == RecordKind.payment) {
        data['status'] ??= 'Belum Bayar';
        data['method'] ??= '';
      }

      if (_isNewTenant) {
        data['initial_payment_method'] = _initialPaymentMethod;
        data['initial_payment_amount'] = double.parse(
          _initialPaymentAmount.text.trim(),
        );
        data['initial_payment_note'] = 'Pembayaran awal masuk kos';
      }

      await controller.save(
        data,
        id: widget.id,
      );

      if (!mounted) return;

      showMessage(
        context,
        _isNewTenant
            ? 'Penghuni ditambahkan & pembayaran awal tercatat sebagai pemasukan.'
            : '${schema.singular} berhasil disimpan.',
      );

      Navigator.pop(context);
    } catch (exception) {
      if (mounted) {
        showMessage(context, exception);
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}

class FeatureDetailPage extends StatefulWidget {
  final FeatureController controller;
  final String id;

  const FeatureDetailPage({
    super.key,
    required this.controller,
    required this.id,
  });

  @override
  State<FeatureDetailPage> createState() => _FeatureDetailPageState();
}

class _FeatureDetailPageState extends State<FeatureDetailPage> {
  bool _busy = false;

  FeatureController get controller => widget.controller;

  Future<void> _run(
    Future<void> Function() action,
  ) async {
    if (_busy) return;

    setState(() => _busy = true);

    try {
      await action();
    } catch (exception) {
      if (mounted) {
        showMessage(context, exception);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final schema = FeatureSchema.of(controller.kind);

    return Obx(() {
      final item = controller.find(widget.id);

        return KosScaffold(
          title: 'Detail ${schema.singular}',
          subtitle: item == null
              ? 'Data tidak tersedia'
              : recordTitle(controller.kind, item),
          onRefresh: controller.store.load,
          child: item == null
              ? const KosCard(
                  child: Center(
                    child: Text(
                      'Data telah dihapus atau tidak tersedia.',
                      style: AppTextStyles.subtitle,
                    ),
                  ),
                )
              : _content(item, schema),
        );
      });
  }

  Widget _content(
    AppRecord item,
    FeatureSchema schema,
  ) {
    final store = controller.store;
    final status = store.status(controller.kind, item);

    final paidPayment =
        controller.kind == RecordKind.payment && status == 'Lunas';

    final activeTenant =
        controller.kind == RecordKind.tenant && status == 'Aktif';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Kartu Hero Ringkasan
        KosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      recordTitle(controller.kind, item),
                      style: AppTextStyles.sectionTitle,
                    ),
                  ),
                  if (status.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    StatusBadge(status),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              Text(
                recordSubtitle(controller.kind, item),
                style: AppTextStyles.priceSubtitle,
              ),
            ],
          ),
        ),

        // Kartu Informasi Detail
        KosCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Informasi ${schema.singular}',
                style: AppTextStyles.cardTitle,
              ),
              const SizedBox(height: 10),
              ...List.generate(schema.fields.length, (index) {
                final field = schema.fields[index];
                var value = item.text(field.key);

                if (field.type == 'money') {
                  value = rupiahCompact(item.number(field.key));
                } else if (field.key == 'period') {
                  final date = DateTime.tryParse(value);

                  if (date != null) {
                    value = monthLabel(date);
                  }
                } else if (field.type == 'date') {
                  value = displayDate(value);
                } else if (field.type == 'room') {
                  value = 'Kamar ${store.roomName(value)}';
                } else if (field.type == 'tenant') {
                  value = store.tenantName(value);
                }

                return Column(
                  children: [
                    if (index > 0)
                      const Divider(height: 1, color: AppColors.divider),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              field.label,
                              style: AppTextStyles.caption,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              value.isEmpty ? '—' : value,
                              textAlign: TextAlign.right,
                              style: AppTextStyles.custom(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textCardTitle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                );
              }),
            ],
          ),
        ),

        if (paidPayment)
          KosCard(
            color: AppColors.iconSurface,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bukti Pelunasan',
                  style: AppTextStyles.cardTitle,
                ),
                const SizedBox(height: 8),
                Text(
                  'Metode: ${item.text('method')}',
                  style: AppTextStyles.body,
                ),
                const SizedBox(height: 4),
                Text(
                  'Dibayar: ${_paymentDate(item.text('paid_at'))}',
                  style: AppTextStyles.caption,
                ),
              ],
            ),
          ),

        const SizedBox(height: 6),

        if (controller.kind == RecordKind.payment && status != 'Lunas') ...[
          CustomButton(
            text: 'Catat Pembayaran',
            icon: Icons.check_circle_outline_rounded,
            loading: _busy,
            onPressed: () => _recordPayment(item),
          ),
          const SizedBox(height: 10),
        ],

        if (controller.kind == RecordKind.payment) ...[
          CustomButton(
            text: paidPayment
                ? 'Kirim Kwitansi via WA'
                : 'Kirim Pengingat via WA',
            icon: Icons.chat_outlined,
            outlined: !paidPayment,
            onPressed: _busy
                ? null
                : () {
                    WhatsAppHelper.sendPaymentMessage(
                      context: context,
                      payment: item,
                      store: store,
                    );
                  },
          ),
          const SizedBox(height: 10),
        ],

        if (controller.kind == RecordKind.complaint && status != 'Selesai') ...[
          CustomButton(
            text: status == 'Menunggu'
                ? 'Mulai Penanganan'
                : 'Tandai Selesai',
            icon: Icons.task_alt_rounded,
            loading: _busy,
            onPressed: () {
              _run(() async {
                await controller.save(
                  {
                    ...item.data,
                    'status': status == 'Menunggu' ? 'Diproses' : 'Selesai',
                  },
                  id: item.id,
                );
              });
            },
          ),
          const SizedBox(height: 10),
        ],

        if (!paidPayment) ...[
          CustomButton(
            text: 'Edit ${schema.singular}',
            icon: Icons.edit_outlined,
            outlined: controller.kind == RecordKind.payment ||
                (controller.kind == RecordKind.complaint &&
                    status != 'Selesai'),
            onPressed: _busy
                ? null
                : () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => FeatureFormPage(
                          controller: controller,
                          id: item.id,
                        ),
                      ),
                    );
                  },
          ),
          const SizedBox(height: 10),
        ],

        if (activeTenant) ...[
          CustomButton(
            text: 'Keluarkan Penghuni',
            icon: Icons.exit_to_app_rounded,
            warm: true,
            loading: _busy,
            onPressed: () => _checkoutTenant(item),
          ),
          const SizedBox(height: 10),
        ],

        if (!paidPayment)
          CustomButton(
            text: 'Hapus ${schema.singular}',
            icon: Icons.delete_outline_rounded,
            danger: true,
            onPressed: _busy ? null : () => _delete(item, schema),
          ),
      ],
    );
  }

  String _paymentDate(String value) {
    if (value.isEmpty) return 'Belum tercatat';

    final date = DateTime.tryParse(
      value.replaceFirst(' ', 'T'),
    );

    if (date == null) return value;

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${displayDate(dateOnly(date))} $hour:$minute';
  }

  Future<void> _checkoutTenant(AppRecord tenant) async {
    final accepted = await confirmAction(
      context,
      'Keluarkan Penghuni?',
      'Status ${tenant.text('name')} akan diubah menjadi Keluar dan kamarnya otomatis dikosongkan.',
    );

    if (!accepted || !mounted) return;

    await _run(() async {
      final today = dateOnly(DateTime.now());
      final endDate = today.compareTo(tenant.text('start_date')) < 0
          ? tenant.text('start_date')
          : today;

      await controller.store.save(
        RecordKind.tenant,
        {
          ...tenant.data,
          'status': 'Keluar',
          'end_date': endDate,
        },
        id: tenant.id,
      );

      if (mounted) {
        showMessage(
          context,
          'Status penghuni diubah menjadi Keluar dan kamar dikosongkan.',
        );
      }
    });
  }

  Future<void> _delete(
    AppRecord item,
    FeatureSchema schema,
  ) async {
    final confirmMessage = controller.kind == RecordKind.tenant
        ? 'Data penghuni beserta riwayat tagihan dan keluhan terkait akan dihapus, dan kamar akan dikosongkan.'
        : 'Data yang dipilih akan dihapus secara permanen.';

    final accepted = await confirmAction(
      context,
      'Hapus ${schema.singular}?',
      confirmMessage,
    );

    if (!accepted || !mounted) return;

    await _run(() async {
      await controller.delete(item.id);

      if (!mounted) return;

      showMessage(
        context,
        '${schema.singular} berhasil dihapus.',
      );

      Navigator.pop(context);
    });
  }

  Future<void> _recordPayment(AppRecord item) async {
    if (_busy) return;

    final method = await showKosOptionSheet(
      context: context,
      title: 'Metode Pembayaran',
      subtitle: 'Pilih metode pelunasan tagihan ${rupiahCompact(item.number('amount'))}',
      headerIcon: Icons.payments_outlined,
      options: const [
        KosOptionItem(
          value: 'Transfer bank',
          label: 'Transfer bank',
          subtitle: 'Pembayaran melalui rekening / m-banking',
          icon: Icons.account_balance_outlined,
        ),
        KosOptionItem(
          value: 'Tunai',
          label: 'Tunai',
          subtitle: 'Pembayaran langsung dengan uang tunai',
          icon: Icons.payments_outlined,
        ),
        KosOptionItem(
          value: 'Lainnya',
          label: 'Lainnya',
          subtitle: 'E-wallet atau metode pembayaran lainnya',
          icon: Icons.account_balance_wallet_outlined,
        ),
      ],
    );

    if (method == null || !mounted) return;

    final accepted = await confirmAction(
      context,
      'Konfirmasi Pembayaran',
      'Catat pembayaran ${rupiahCompact(item.number('amount'))} '
          'melalui $method?',
    );

    if (!accepted || !mounted) return;

    await _run(() async {
      await controller.save(
        {
          ...item.data,
          'status': 'Lunas',
          'method': method,
        },
        id: item.id,
      );

      if (mounted) {
        showMessage(
          context,
          'Pembayaran berhasil dicatat.',
        );
      }
    });
  }
}
