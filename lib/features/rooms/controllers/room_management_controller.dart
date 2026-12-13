import 'package:get/get.dart';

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

/// Controller berbasis GetX untuk halaman `Manajemen Kamar` dan `Detail Kamar`.
///
/// Menyinkronkan data secara real-time dengan [AppController] yang terhubung ke
/// endpoint `api/rooms.php`, `api/tenants.php`, `api/payments.php`, dan
/// `api/complaints.php`.
class RoomManagementController extends GetxController {
  final AppController _store;

  final Rx<RoomFilter> filterRx = RoomFilter.semua.obs;
  final RxString searchQueryRx = ''.obs;
  final RxBool isVacatingRx = false.obs;
  final RxBool hasLoadedOnceRx = false.obs;

  Worker? _loadingWorker;

  RoomManagementController({AppController? store})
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

  RoomFilter get filter => filterRx.value;
  String get searchQuery => searchQueryRx.value;
  bool get isLoading => _store.loading;
  bool get isVacating => isVacatingRx.value;
  String? get error => _store.error;

  bool get showSkeleton =>
      _store.loading && !hasLoadedOnceRx.value && rooms.isEmpty;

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
    final query = searchQueryRx.value.trim().toLowerCase();
    final activeFilter = filterRx.value;

    return rooms.where((room) {
      final matchesFilter = switch (activeFilter) {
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
    if (filterRx.value == nextFilter) return;
    filterRx.value = nextFilter;
  }

  void setSearchQuery(String query) {
    if (searchQueryRx.value == query) return;
    searchQueryRx.value = query;
  }

  Future<void> loadIfEmpty() async {
    if (rooms.isNotEmpty) {
      hasLoadedOnceRx.value = true;
      return;
    }
    await refreshData();
  }

  Future<void> refreshData() async {
    await _store.load();
    hasLoadedOnceRx.value = true;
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

    isVacatingRx.value = true;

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
      isVacatingRx.value = false;
    }
  }

  Map<String, dynamic> _toMap(AppRecord record) {
    return {
      'id': record.id,
      ...record.data,
    };
  }
}
