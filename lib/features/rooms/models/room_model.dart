import '../../../core/utils/json_parser.dart';
import '../../complaints/models/complaint_model.dart';
import '../../payments/models/payment_model.dart';
import '../../tenants/models/tenant_model.dart';

/// Enum status kamar sesuai validasi `api/rooms.php`:
/// `['kosong', 'terisi', 'perbaikan']`.
enum RoomStatus {
  kosong('kosong', 'Kosong'),
  terisi('terisi', 'Terisi'),
  perbaikan('perbaikan', 'Perbaikan');

  final String apiValue;
  final String label;

  const RoomStatus(this.apiValue, this.label);

  static RoomStatus fromApi(dynamic value) {
    final normalized = value?.toString().trim().toLowerCase() ?? '';
    return switch (normalized) {
      'terisi' => RoomStatus.terisi,
      'perbaikan' => RoomStatus.perbaikan,
      _ => RoomStatus.kosong,
    };
  }
}

/// Model data kamar yang cocok 100% dengan JSON `api/rooms.php`.
///
/// Field GET `api/rooms.php?owner_id={owner_id}`:
/// `id`, `room_number`, `monthly_price`, `facilities`, `status`, `created_at`.
class RoomModel {
  final int id;
  final String roomNumber;
  final double monthlyPrice;
  final String? facilities;
  final RoomStatus status;
  final String? createdAt;

  const RoomModel({
    required this.id,
    required this.roomNumber,
    required this.monthlyPrice,
    this.facilities,
    required this.status,
    this.createdAt,
  });

  /// Daftar fasilitas terpecah (mis. `"Kasur, Lemari, Wi-Fi"` -> `['Kasur', 'Lemari', 'Wi-Fi']`).
  List<String> get facilityList => JsonParser.toFacilitiesList(facilities);

  bool get isOccupied => status == RoomStatus.terisi;
  bool get isEmpty => status == RoomStatus.kosong;
  bool get isMaintenance => status == RoomStatus.perbaikan;

  DateTime? get createdAtDate => JsonParser.toDateTime(createdAt);

  factory RoomModel.fromJson(Map<String, dynamic> json) {
    final rawFacilities = json['facilities'];
    final normalizedFacilities = rawFacilities is List
        ? rawFacilities
            .map((e) => e.toString().trim())
            .where((e) => e.isNotEmpty)
            .join(', ')
        : JsonParser.toNullableString(rawFacilities);

    return RoomModel(
      id: JsonParser.toInt(json['id']),
      roomNumber: JsonParser.toText(json['room_number']).trim(),
      monthlyPrice: JsonParser.toDouble(json['monthly_price']),
      facilities: normalizedFacilities?.isEmpty == true
          ? null
          : normalizedFacilities,
      status: RoomStatus.fromApi(json['status']),
      createdAt: JsonParser.toNullableString(json['created_at']),
    );
  }

  /// Representasi JSON standar dari model kamar (`Model -> JSON`).
  Map<String, dynamic> toJson() {
    final trimmedFacilities = facilities?.trim() ?? '';
    return {
      'id': id,
      'room_number': roomNumber.trim(),
      'monthly_price': monthlyPrice,
      'facilities': trimmedFacilities.isEmpty ? null : trimmedFacilities,
      'status': status.apiValue,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// Payload JSON sesuai kontrak `POST` dan `PUT api/rooms.php`.
  Map<String, dynamic> toApiPayload({required int ownerId}) {
    final trimmedFacilities = facilities?.trim() ?? '';
    return {
      'owner_id': ownerId,
      'room_number': roomNumber.trim(),
      'monthly_price': monthlyPrice,
      'facilities': trimmedFacilities.isEmpty ? null : trimmedFacilities,
      'status': status.apiValue,
    };
  }

  RoomModel copyWith({
    int? id,
    String? roomNumber,
    double? monthlyPrice,
    String? facilities,
    bool clearFacilities = false,
    RoomStatus? status,
    String? createdAt,
  }) {
    return RoomModel(
      id: id ?? this.id,
      roomNumber: roomNumber ?? this.roomNumber,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
      facilities: clearFacilities ? null : (facilities ?? this.facilities),
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

/// Model gabungan untuk layar `Detail Kamar` dan `Detail Kamar - Kosong`.
///
/// Karena `api/rooms.php` hanya menyediakan daftar kamar per `owner_id`,
/// detail kamar disusun dari [RoomModel] ditambah penghuni aktif (`tenants.php`
/// dengan `room_id == room.id` dan `status == 'aktif'`) serta data terkaitnya.
class RoomDetailModel {
  final RoomModel room;
  final TenantModel? activeTenant;
  final List<PaymentModel> tenantPayments;
  final List<ComplaintModel> tenantComplaints;

  const RoomDetailModel({
    required this.room,
    this.activeTenant,
    this.tenantPayments = const [],
    this.tenantComplaints = const [],
  });

  bool get hasActiveTenant => activeTenant != null;

  factory RoomDetailModel.compose({
    required RoomModel room,
    required List<TenantModel> tenants,
    List<PaymentModel> payments = const [],
    List<ComplaintModel> complaints = const [],
  }) {
    TenantModel? occupant;
    for (final tenant in tenants) {
      if (tenant.roomId == room.id && tenant.isActive) {
        occupant = tenant;
        break;
      }
    }

    final relatedPayments = occupant == null
        ? const <PaymentModel>[]
        : payments.where((p) => p.tenantId == occupant!.id).toList();

    final relatedComplaints = occupant == null
        ? const <ComplaintModel>[]
        : complaints.where((c) => c.tenantId == occupant!.id).toList();

    return RoomDetailModel(
      room: room,
      activeTenant: occupant,
      tenantPayments: relatedPayments,
      tenantComplaints: relatedComplaints,
    );
  }
}
