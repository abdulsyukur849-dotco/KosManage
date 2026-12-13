import 'package:get/get.dart';

import '../../../core/controllers/app_controller.dart';
import '../../../core/models/app_record.dart';
import '../../complaints/models/complaint_model.dart';
import '../../expenses/models/expense_model.dart';
import '../../payments/models/payment_model.dart';
import '../../rooms/models/room_model.dart';
import '../../tenants/models/tenant_model.dart';
import '../models/dashboard_summary_model.dart';

/// Controller Dashboard berbasis GetX yang menyinkronkan data real-time dari
/// [AppController] (5 endpoint PHP `kosmanage_api`) ke [DashboardSummaryModel].
class DashboardController extends GetxController {
  final AppController _store;

  final RxInt currentIndexRx;
  final Rx<DateTime> selectedPeriodRx;
  final RxBool hasLoadedOnceRx = false.obs;

  Worker? _loadingWorker;

  DashboardController({
    AppController? store,
    int initialIndex = 0,
  })  : _store = store ?? AppController.instance,
        currentIndexRx = initialIndex.obs,
        selectedPeriodRx =
            DateTime(DateTime.now().year, DateTime.now().month, 1).obs;

  @override
  void onInit() {
    super.onInit();
    _loadingWorker = ever<bool>(_store.isLoading, (loading) {
      if (!loading) {
        hasLoadedOnceRx.value = true;
      }
    });
  }

  @override
  void onClose() {
    _loadingWorker?.dispose();
    super.onClose();
  }

  int get currentIndex => currentIndexRx.value;

  DateTime get selectedPeriod => selectedPeriodRx.value;

  bool get isLoading => _store.loading;

  /// Menampilkan skeleton hanya saat pemuatan awal ketika data masih kosong.
  bool get showSkeleton =>
      _store.loading &&
      !hasLoadedOnceRx.value &&
      rooms.isEmpty &&
      payments.isEmpty;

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
      period: selectedPeriod,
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
      selectedPeriod,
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

  void switchTab(int index) {
    if (currentIndexRx.value == index) return;
    currentIndexRx.value = index;
  }

  Future<void> loadInitial() async {
    await _store.load();
    hasLoadedOnceRx.value = true;
  }

  Future<void> refreshData() async {
    await _store.load();
    hasLoadedOnceRx.value = true;
  }

  void selectPeriod(DateTime period) {
    final normalized = DateTime(period.year, period.month, 1);
    if (selectedPeriodRx.value == normalized) return;
    selectedPeriodRx.value = normalized;
  }

  Map<String, dynamic> _toMap(AppRecord record) {
    return {
      'id': record.id,
      ...record.data,
    };
  }
}
