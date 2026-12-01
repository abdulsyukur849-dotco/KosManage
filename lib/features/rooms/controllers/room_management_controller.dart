import 'package:flutter/foundation.dart';

import '../../../core/controllers/app_controller.dart';
import '../../../core/models/app_record.dart';
import '../../complaints/models/complaint_model.dart';
import '../../payments/models/payment_model.dart';
import '../../tenants/models/tenant_model.dart';
import '../models/room_model.dart';

enum RoomFilter {
  semua('Semua'),
  terisi('Terisi'),
  kosong('Kosong');

  final String label;
  const RoomFilter(this.label);
}

/// Controller untuk halaman `Manajemen Kamar` dan `Detail Kamar`.
///
/// Menyinkronkan data secara real-time dengan [AppController] yang terhubung ke
/// endpoint `api/rooms.php`, `api/tenants.php`, `api/payments.php`, dan
/// `api/complaints.php` pada `C:\laragon\www\kosmanage_api`.
class RoomManagementController extends ChangeNotifier {
  final AppController _store;

  RoomFilter _filter = RoomFilter.semua;
  String _searchQuery = '';
  bool _isVacating = false;
  bool _hasLoadedOnce = false;

  RoomManagementController({AppController? store})
      : _store = store ?? AppController.instance {
    _store.addListener(_onStoreChanged);
  }

  RoomFilter get filter => _filter;
  String get searchQuery => _searchQuery;
  bool get isLoading => _store.loading;
  bool get isVacating => _isVacating;
  String? get error => _store.error;

  bool get showSkeleton =>
      _store.loading && !_hasLoadedOnce && rooms.isEmpty;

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

  List<ComplaintModel> get complaints => _store
      .items(RecordKind.complaint)
      .map((r) => ComplaintModel.fromJson(_toMap(r)))
      .toList();

  int get totalCount => rooms.length;

  int get occupiedCount =>
      rooms.where((r) => r.status == RoomStatus.terisi).length;

  int get emptyCount =>
      rooms.where((r) => r.status == RoomStatus.kosong).length;

  int get maintenanceCount =>
      rooms.where((r) => r.status == RoomStatus.perbaikan).length;

  int get notificationCount {
    final unpaidCount = payments
        .where((p) => p.effectiveStatus() != PaymentStatus.lunas)
        .length;
    final pendingComplaints = complaints.where((c) => c.isNew).length;
    return unpaidCount + pendingComplaints;
  }

  /// Mencari penghuni aktif untuk sebuah kamar berdasarkan `room_id`.
  TenantModel? occupantForRoom(int roomId) {
    for (final tenant in tenants) {
      if (tenant.roomId == roomId && tenant.isActive) {
        return tenant;
      }
    }
    return null;
  }

  /// Daftar kamar setelah disaring berdasarkan filter status dan kata kunci pencarian.
  List<RoomModel> get filteredRooms {
    final query = _searchQuery.trim().toLowerCase();

    return rooms.where((room) {
      final matchesFilter = switch (_filter) {
        RoomFilter.semua => true,
        RoomFilter.terisi => room.status == RoomStatus.terisi,
        RoomFilter.kosong => room.status == RoomStatus.kosong,
      };

      if (!matchesFilter) return false;
      if (query.isEmpty) return true;

      final occupantName = occupantForRoom(room.id)?.fullName.toLowerCase() ?? '';
      final facilitiesText = (room.facilities ?? '').toLowerCase();

      return room.roomNumber.toLowerCase().contains(query) ||
          occupantName.contains(query) ||
          facilitiesText.contains(query);
    }).toList();
  }

  /// Menyusun data lengkap [RoomDetailModel] untuk layar `Detail Kamar`
  /// berdasarkan ID kamar.
  RoomDetailModel? roomDetailById(int roomId) {
    RoomModel? target;
    for (final room in rooms) {
      if (room.id == roomId) {
        target = room;
        break;
      }
    }
    if (target == null) return null;

    return RoomDetailModel.compose(
      room: target,
      tenants: tenants,
      payments: payments,
      complaints: complaints,
    );
  }

  void setFilter(RoomFilter nextFilter) {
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
    if (rooms.isNotEmpty) {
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

  /// Mengosongkan kamar terisi melalui `PUT api/tenants.php?id={tenant_id}`
  /// dengan mengubah status penghuni menjadi `keluar`.
  ///
  /// Backend PHP (`tenants.php`) otomatis memperbarui `rooms.status` menjadi
  /// `kosong` dalam transaksi database, lalu `AppController` memuat ulang daftar kamar.
  Future<void> vacateRoom(RoomDetailModel detail) async {
    final tenant = detail.activeTenant;
    if (tenant == null) {
      throw Exception('Kamar ini tidak memiliki penghuni aktif.');
    }

    _isVacating = true;
    notifyListeners();

    try {
      final now = DateTime.now();
      final today =
          '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';

      final endDate = tenant.endDate != null && tenant.endDate!.isNotEmpty
          ? tenant.endDate!
          : (today.compareTo(tenant.startDate) >= 0 ? today : tenant.startDate);

      await _store.save(
        RecordKind.tenant,
        {
          'room_id': tenant.roomId.toString(),
          'name': tenant.fullName,
          'phone': tenant.phone,
          'address': tenant.address ?? '',
          'start_date': tenant.startDate,
          'end_date': endDate,
          'status': 'Keluar',
        },
        id: tenant.id.toString(),
      );
    } finally {
      _isVacating = false;
      notifyListeners();
    }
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
