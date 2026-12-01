import 'package:flutter/foundation.dart';

import '../../../core/controllers/app_controller.dart';
import '../../../core/models/app_record.dart';
import '../../complaints/models/complaint_model.dart';
import '../../expenses/models/expense_model.dart';
import '../../payments/models/payment_model.dart';
import '../../rooms/models/room_model.dart';
import '../../tenants/models/tenant_model.dart';
import '../models/dashboard_summary_model.dart';

/// Controller Dashboard yang menyinkronkan data real-time dari `AppController`
/// (5 endpoint PHP `kosmanage_api`) ke model terketik [DashboardSummaryModel].
class DashboardController extends ChangeNotifier {
  final AppController _store;

  DateTime _selectedPeriod;
  bool _hasLoadedOnce = false;

  DashboardController({AppController? store})
      : _store = store ?? AppController.instance,
        _selectedPeriod = DateTime(DateTime.now().year, DateTime.now().month, 1) {
    _store.addListener(_onStoreChanged);
  }

  DateTime get selectedPeriod => _selectedPeriod;

  bool get isLoading => _store.loading;

  /// Menampilkan skeleton hanya saat pemuatan awal ketika data masih kosong.
  bool get showSkeleton =>
      _store.loading && !_hasLoadedOnce && rooms.isEmpty && payments.isEmpty;

  String? get error => _store.error;

  String get profileName => _store.profileName;

  List<RoomModel> get rooms => _store
      .items(RecordKind.room)
      .map((r) => RoomModel.fromJson(_toMap(r)))
      .toList();

  List<TenantModel> get tenants => _store
      .items(RecordKind.tenant)
      .map((r) => TenantModel.fromJson(_toMap(r)))
      .toList();

  List<PaymentModel> get payments => _store
      .items(RecordKind.payment)
      .map((r) => PaymentModel.fromJson(_toMap(r)))
      .toList();

  List<ExpenseModel> get expenses => _store
      .items(RecordKind.expense)
      .map((r) => ExpenseModel.fromJson(_toMap(r)))
      .toList();

  List<ComplaintModel> get complaints => _store
      .items(RecordKind.complaint)
      .map((r) => ComplaintModel.fromJson(_toMap(r)))
      .toList();

  DashboardSummaryModel get summary {
    return DashboardSummaryModel.fromRecords(
      rooms: rooms,
      tenants: tenants,
      payments: payments,
      expenses: expenses,
      complaints: complaints,
      period: _selectedPeriod,
    );
  }

  /// Jumlah notifikasi aktif (tagihan belum lunas + keluhan baru berstatus menunggu).
  int get notificationCount {
    final currentSummary = summary;
    final pendingComplaints =
        complaints.where((c) => c.status == ComplaintStatus.menunggu).length;
    return currentSummary.unpaidCount + pendingComplaints;
  }

  /// Daftar pilihan bulan (6 bulan terakhir + bulan dari data transaksi).
  List<DateTime> get availablePeriods {
    final now = DateTime.now();
    final set = <DateTime>{
      for (var i = 0; i < 6; i++) DateTime(now.year, now.month - i, 1),
      _selectedPeriod,
    };

    for (final p in payments) {
      final date = p.paidAtDate ?? p.billingMonthDate;
      if (date != null) {
        set.add(DateTime(date.year, date.month, 1));
      }
    }
    for (final e in expenses) {
      final date = e.expenseDateTime;
      if (date != null) {
        set.add(DateTime(date.year, date.month, 1));
      }
    }

    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  Future<void> loadInitial() async {
    await _store.load();
    _hasLoadedOnce = true;
    notifyListeners();
  }

  Future<void> refresh() async {
    await _store.load();
    _hasLoadedOnce = true;
    notifyListeners();
  }

  void selectPeriod(DateTime period) {
    final normalized = DateTime(period.year, period.month, 1);
    if (_selectedPeriod == normalized) return;
    _selectedPeriod = normalized;
    notifyListeners();
  }

  Map<String, dynamic> _toMap(AppRecord record) {
    return {
      'id': record.id,
      ...record.data,
    };
  }

  void _onStoreChanged() {
    if (!_store.loading) {
      _hasLoadedOnce = true;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }
}
