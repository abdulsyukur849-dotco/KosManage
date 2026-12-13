import 'package:get/get.dart';

import '../../../core/controllers/app_controller.dart';
import '../../../core/models/app_record.dart';
import '../../complaints/models/complaint_model.dart';
import '../../payments/models/payment_model.dart';
import '../models/tenant_model.dart';

enum TenantFilter {
  semua('Semua'),
  aktif('Aktif'),
  keluar('Keluar');

  final String label;
  const TenantFilter(this.label);
}

/// Controller berbasis GetX untuk halaman `Manajemen Penghuni` yang terhubung
/// real-time ke `api/tenants.php` melalui [AppController].
class TenantManagementController extends GetxController {
  final AppController _store;

  final Rx<TenantFilter> filterRx = TenantFilter.semua.obs;
  final RxString searchQueryRx = ''.obs;
  final RxBool hasLoadedOnceRx = false.obs;

  Worker? _loadingWorker;

  TenantManagementController({AppController? store})
      : _store = store ?? AppController.instance;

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

  TenantFilter get filter => filterRx.value;
  String get searchQuery => searchQueryRx.value;
  bool get isLoading => _store.loading;
  String? get error => _store.error;

  bool get showSkeleton =>
      _store.loading && !hasLoadedOnceRx.value && tenants.isEmpty;

  List<TenantModel> get tenants => _store
      .items(RecordKind.tenant)
      .map((r) => TenantModel.fromJson(_toMap(r)))
      .toList();

  int get totalCount => tenants.length;

  int get activeCount =>
      tenants.where((t) => t.status == TenantStatus.aktif).length;

  int get inactiveCount =>
      tenants.where((t) => t.status == TenantStatus.keluar).length;

  int get notificationCount {
    final unpaidCount = _store
        .items(RecordKind.payment)
        .map((r) => PaymentModel.fromJson(_toMap(r)))
        .where((p) => p.effectiveStatus() != PaymentStatus.lunas)
        .length;
    final pendingComplaints = _store
        .items(RecordKind.complaint)
        .map((r) => ComplaintModel.fromJson(_toMap(r)))
        .where((c) => c.isNew)
        .length;
    return unpaidCount + pendingComplaints;
  }

  List<TenantModel> get filteredTenants {
    final query = searchQueryRx.value.trim().toLowerCase();
    final activeFilter = filterRx.value;

    return tenants.where((tenant) {
      final matchesFilter = switch (activeFilter) {
        TenantFilter.semua => true,
        TenantFilter.aktif => tenant.status == TenantStatus.aktif,
        TenantFilter.keluar => tenant.status == TenantStatus.keluar,
      };

      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      return tenant.fullName.toLowerCase().contains(query) ||
          tenant.roomNumber.toLowerCase().contains(query) ||
          tenant.phone.toLowerCase().contains(query);
    }).toList();
  }

  void setFilter(TenantFilter nextFilter) {
    if (filterRx.value == nextFilter) return;
    filterRx.value = nextFilter;
  }

  void setSearchQuery(String query) {
    if (searchQueryRx.value == query) return;
    searchQueryRx.value = query;
  }

  Future<void> loadIfEmpty() async {
    if (tenants.isNotEmpty) {
      hasLoadedOnceRx.value = true;
      return;
    }
    await refreshData();
  }

  Future<void> refreshData() async {
    await _store.load();
    hasLoadedOnceRx.value = true;
  }

  Map<String, dynamic> _toMap(AppRecord record) {
    return {
      'id': record.id,
      ...record.data,
    };
  }
}
