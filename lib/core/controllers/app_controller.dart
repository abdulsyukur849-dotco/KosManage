// lib/core/controllers/app_controller.dart

import 'package:get/get.dart';

import '../constants/api_constants.dart';
import '../models/app_record.dart';
import '../network/record_service.dart';

import '../../features/rooms/services/room_service.dart';
import '../../features/tenants/services/tenant_service.dart';
import '../../features/payments/services/payment_service.dart';
import '../../features/expenses/services/expense_service.dart';
import '../../features/complaints/services/complaint_service.dart';

/// Store & state management global aplikasi berbasis GetX ([GetxController] + `.obs`).
class AppController extends GetxController {
  static AppController get instance {
    if (!Get.isRegistered<AppController>()) {
      return Get.put<AppController>(AppController(), permanent: true);
    }
    return Get.find<AppController>();
  }

  final Map<RecordKind, RxList<AppRecord>> _records = {
    for (final kind in RecordKind.values) kind: <AppRecord>[].obs,
  };

  final Map<RecordKind, RecordService> _services = {
    RecordKind.room: RoomService(),
    RecordKind.tenant: TenantService(),
    RecordKind.payment: PaymentService(),
    RecordKind.expense: ExpenseService(),
    RecordKind.complaint: ComplaintService(),
  };

  final RxBool isLoading = false.obs;
  final RxnString errorMessage = RxnString();
  final RxInt dataRevision = 0.obs;

  final RxString profileNameRx = 'Pengelola Kos'.obs;
  final RxString profileEmailRx = ''.obs;
  final RxString profilePhoneRx = ''.obs;

  bool get loading => isLoading.value;
  set loading(bool value) => isLoading.value = value;

  String? get error => errorMessage.value;
  set error(String? value) => errorMessage.value = value;

  String get profileName => profileNameRx.value;
  set profileName(String value) => profileNameRx.value = value;

  String get profileEmail => profileEmailRx.value;
  set profileEmail(String value) => profileEmailRx.value = value;

  String get profilePhone => profilePhoneRx.value;
  set profilePhone(String value) => profilePhoneRx.value = value;

  int _revision = 0;

  List<AppRecord> items(RecordKind kind) {
    dataRevision.value;
    return List.unmodifiable(_records[kind]!);
  }

  AppRecord? find(RecordKind kind, String id) {
    dataRevision.value;
    for (final item in _records[kind]!) {
      if (item.id == id) return item;
    }

    return null;
  }

  List<AppRecord> get activeTenants {
    return items(RecordKind.tenant)
        .where((item) => item.text('status') == 'Aktif')
        .toList();
  }

  AppRecord? occupant(String roomId) {
    for (final tenant in activeTenants) {
      if (tenant.text('room_id') == roomId) {
        return tenant;
      }
    }

    return null;
  }

  String roomName(String id) {
    return find(RecordKind.room, id)?.text('number') ?? '—';
  }

  String tenantName(String id) {
    return find(RecordKind.tenant, id)?.text('name') ??
        'Penghuni tidak tersedia';
  }

  String status(RecordKind kind, AppRecord item) {
    if (kind == RecordKind.payment) {
      final value = item.text('status');

      if (value == 'Lunas') return 'Lunas';

      final dueDate = DateTime.tryParse(item.text('due_date'));
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      if (value == 'Terlambat' ||
          (dueDate != null && dueDate.isBefore(today))) {
        return 'Terlambat';
      }

      return 'Belum Bayar';
    }

    return item.text('status');
  }

  bool _sameMonth(String value, DateTime period) {
    final date = DateTime.tryParse(
      value.replaceFirst(' ', 'T'),
    );

    return date != null &&
        date.year == period.year &&
        date.month == period.month;
  }

  double incomeFor(DateTime period) {
    return items(RecordKind.payment)
        .where((item) {
          if (status(RecordKind.payment, item) != 'Lunas') return false;
          final paidAt = item.text('paid_at');
          final referenceDate =
              paidAt.isNotEmpty ? paidAt : item.text('period');
          return _sameMonth(referenceDate, period);
        })
        .fold(0.0, (sum, item) => sum + item.number('amount'));
  }

  double expensesFor(DateTime period) {
    return items(RecordKind.expense)
        .where((item) => _sameMonth(item.text('date'), period))
        .fold(0.0, (sum, item) => sum + item.number('amount'));
  }

  double get income => incomeFor(DateTime.now());
  double get expenses => expensesFor(DateTime.now());
  double get balance => income - expenses;

  List<AppRecord> get unpaid {
    return items(RecordKind.payment)
        .where((item) => status(RecordKind.payment, item) != 'Lunas')
        .toList();
  }

  void reset() {
    _revision++;

    for (final kind in RecordKind.values) {
      _records[kind]!.clear();
    }

    loading = false;
    error = null;
    dataRevision.value++;

    update();
  }

  Future<void> load() async {
    if (!ApiConstants.configured) return;

    final revision = ++_revision;

    loading = true;
    error = null;

    update();

    try {
      final kinds = RecordKind.values;

      final results = await Future.wait(
        kinds.map((kind) => _services[kind]!.fetchAll()),
      );

      if (revision != _revision) return;

      for (var i = 0; i < kinds.length; i++) {
        _records[kinds[i]]!.assignAll(results[i]);
      }
      dataRevision.value++;
    } catch (exception) {
      if (revision == _revision) {
        error = exception.toString();
      }
    } finally {
      if (revision == _revision) {
        loading = false;
        update();
      }
    }
  }

  void _validate(
    RecordKind kind,
    Map<String, dynamic> data,
    String? id,
  ) {
    if (kind == RecordKind.room) {
      final number = '${data['number'] ?? ''}'.trim();

      if (number.isEmpty || number.length > 20) {
        throw Exception(
          'Nomor kamar wajib diisi dan maksimal 20 karakter.',
        );
      }

      final duplicate = items(kind).any(
        (room) =>
            room.id != id &&
            room.text('number').toLowerCase() == number.toLowerCase(),
      );

      if (duplicate) {
        throw Exception('Nomor kamar sudah digunakan.');
      }

      final roomStatus = '${data['status'] ?? 'Kosong'}';
      final tenant = id == null ? null : occupant(id);

      if (tenant != null && roomStatus != 'Terisi') {
        throw Exception(
          'Kamar masih memiliki penghuni aktif. '
          'Gunakan Kosongkan Kamar terlebih dahulu.',
        );
      }

      if (tenant == null && roomStatus == 'Terisi') {
        throw Exception(
          'Tambahkan penghuni melalui menu Penghuni '
          'untuk mengisi kamar.',
        );
      }
    }

    if (kind == RecordKind.tenant) {
      final name = '${data['name'] ?? ''}'.trim();

      if (name.isEmpty || name.length > 100) {
        throw Exception(
          'Nama wajib diisi dan maksimal 100 karakter.',
        );
      }

      if (id == null && data['status'] != 'Aktif') {
        throw Exception(
          'Penghuni baru dibuat dengan status Aktif.',
        );
      }

      if (data['status'] != 'Keluar') {
        final roomId = '${data['room_id'] ?? ''}';
        final room = find(RecordKind.room, roomId);

        if (room == null) {
          throw Exception('Pilih kamar yang tersedia.');
        }

        if (room.text('status') == 'Perbaikan') {
          throw Exception('Kamar sedang dalam perbaikan.');
        }

        final currentOccupant = occupant(roomId);

        if (currentOccupant != null && currentOccupant.id != id) {
          throw Exception(
            'Kamar sudah ditempati penghuni lain.',
          );
        }

        final previousRoomId = id == null
            ? null
            : find(RecordKind.tenant, id)?.text('room_id');

        if (roomId != previousRoomId &&
            room.text('status') != 'Kosong') {
          throw Exception('Kamar tujuan tidak tersedia.');
        }
      }

      final startDate = '${data['start_date'] ?? ''}';
      final endDate = '${data['end_date'] ?? ''}';

      if (endDate.isNotEmpty && endDate.compareTo(startDate) < 0) {
        throw Exception(
          'Tanggal selesai sewa tidak boleh sebelum tanggal mulai.',
        );
      }
    }

    if (kind == RecordKind.payment ||
        kind == RecordKind.complaint) {
      final tenantId = '${data['tenant_id'] ?? ''}';

      if (find(RecordKind.tenant, tenantId) == null) {
        throw Exception('Data penghuni tidak ditemukan.');
      }
    }

    if (kind == RecordKind.payment) {
      final period = DateTime.tryParse(
        '${data['period'] ?? ''}',
      );

      if (period == null) {
        throw Exception('Pilih periode tagihan yang valid.');
      }

      final duplicate = items(kind).any((item) {
        final existingPeriod = DateTime.tryParse(
          item.text('period'),
        );

        return item.id != id &&
            item.text('tenant_id') == '${data['tenant_id']}' &&
            existingPeriod != null &&
            existingPeriod.year == period.year &&
            existingPeriod.month == period.month;
      });

      if (duplicate) {
        throw Exception(
          'Tagihan penghuni untuk bulan tersebut sudah tersedia.',
        );
      }
    }
  }

  Future<AppRecord> save(
    RecordKind kind,
    Map<String, dynamic> data, {
    String? id,
  }) async {
    _validate(kind, data, id);

    final service = _services[kind]!;
    final record = await service.save(data, id: id);

    _revision++;
    loading = false;

    _records[kind]!.removeWhere(
      (item) => item.id == record.id,
    );

    _records[kind]!.insert(0, record);

    error = service.lastSyncWarning;

    if (kind == RecordKind.room) {
      try {
        _records[RecordKind.tenant]!.assignAll(
          await _services[RecordKind.tenant]!.fetchAll(),
        );
      } catch (_) {
        // Biarkan data penghuni lokal jika sinkronisasi opsional gagal.
      }
    }

    if (kind == RecordKind.tenant) {
      try {
        final synced = await Future.wait([
          _services[RecordKind.room]!.fetchAll(),
          _services[RecordKind.payment]!.fetchAll(),
        ]);
        _records[RecordKind.room]!.assignAll(synced[0]);
        _records[RecordKind.payment]!.assignAll(synced[1]);
      } catch (exception) {
        error = 'Penghuni sudah tersimpan, '
            'tetapi sinkronisasi kamar dan pembayaran awal belum berhasil: '
            '$exception';
      }
    }

    dataRevision.value++;
    update();

    return record;
  }

  Future<void> delete(RecordKind kind, String id) async {
    if (kind == RecordKind.room && occupant(id) != null) {
      throw Exception(
        'Kosongkan kamar sebelum menghapusnya.',
      );
    }

    await _services[kind]!.delete(id);

    _revision++;
    loading = false;

    _records[kind]!.removeWhere(
      (item) => item.id == id,
    );

    error = null;

    if (kind == RecordKind.room) {
      try {
        final relatedKinds = [
          RecordKind.tenant,
          RecordKind.payment,
          RecordKind.complaint,
        ];

        final results = await Future.wait(
          relatedKinds.map((k) => _services[k]!.fetchAll()),
        );

        for (var i = 0; i < relatedKinds.length; i++) {
          _records[relatedKinds[i]]!.assignAll(results[i]);
        }
      } catch (_) {
        // Penghapusan kamar sudah berhasil di backend.
      }
    }

    if (kind == RecordKind.tenant) {
      try {
        final relatedKinds = [
          RecordKind.room,
          RecordKind.payment,
          RecordKind.complaint,
        ];

        final results = await Future.wait(
          relatedKinds.map(
            (kind) => _services[kind]!.fetchAll(),
          ),
        );

        for (var i = 0; i < relatedKinds.length; i++) {
          _records[relatedKinds[i]]!.assignAll(results[i]);
        }
      } catch (exception) {
        error = 'Penghuni telah dihapus, '
            'tetapi sinkronisasi data terkait belum berhasil: '
            '$exception';
      }
    }

    dataRevision.value++;
    update();
  }

  void updateProfile(
    String name,
    String email,
    String phone,
  ) {
    // Perubahan lokal. Endpoint profil belum tersedia.
    profileName = name;
    profileEmail = email;
    profilePhone = phone;
    dataRevision.value++;

    update();
  }
}
