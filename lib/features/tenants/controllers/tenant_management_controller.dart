import 'package:flutter/foundation.dart';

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

/// Controller untuk halaman `Manajemen Penghuni` yang terhubung real-time
/// ke `api/tenants.php` melalui [AppController].
class TenantManagementController extends ChangeNotifier {
  final AppController _store;

  TenantFilter _filter = TenantFilter.semua;
  String _searchQuery = '';
  bool _hasLoadedOnce = false;

  TenantManagementController({AppController? store})
      : _store = store ?? AppController.instance {
    _store.addListener(_onStoreChanged);
  }

  TenantFilter get filter => _filter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _store.loading;
  String? get error => _store.error;

  bool get showSkeleton =>
      _store.loading && !_hasLoadedOnce && tenants.isEmpty;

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
    final query = _searchQuery.trim().toLowerCase();

    return tenants.where((tenant) {
      final matchesFilter = switch (_filter) {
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
    if (_filter == nextFilter) return;
    _filter = nextFilter;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) return;
    _searchQuery = query;
    notifyListeners();
  }

  Future<void> loadIfEmpty() async {
    if (tenants.isNotEmpty) {
      _hasLoadedOnce = true;
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    await _store.load();
    _hasLoadedOnce = true;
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
