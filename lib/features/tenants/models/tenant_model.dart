import '../../../core/utils/json_parser.dart';

/// Enum status penghuni sesuai validasi `api/tenants.php`:
/// `['aktif', 'keluar']`.
enum TenantStatus {
  aktif('aktif', 'Aktif'),
  keluar('keluar', 'Keluar');

  final String apiValue;
  final String label;

  const TenantStatus(this.apiValue, this.label);

  static TenantStatus fromApi(dynamic value) {
    final normalized = value?.toString().trim().toLowerCase() ?? '';
    return normalized == 'keluar' ? TenantStatus.keluar : TenantStatus.aktif;
  }
}

/// Model data penghuni yang cocok 100% dengan JSON `api/tenants.php`.
///
/// Field GET `api/tenants.php?owner_id={owner_id}` (INNER JOIN `rooms`):
/// `id`, `full_name`, `phone`, `address`, `start_date`, `end_date`,
/// `status`, `created_at`, `room_id`, `room_number`, `monthly_price`.
class TenantModel {
  final int id;
  final String fullName;
  final String phone;
  final String? address;
  final String startDate;
  final String? endDate;
  final TenantStatus status;
  final String? createdAt;
  final int roomId;
  final String roomNumber;
  final double monthlyPrice;

  const TenantModel({
    required this.id,
    required this.fullName,
    required this.phone,
    this.address,
    required this.startDate,
    this.endDate,
    required this.status,
    this.createdAt,
    required this.roomId,
    required this.roomNumber,
    required this.monthlyPrice,
  });

  bool get isActive => status == TenantStatus.aktif;

  DateTime? get startDateTime => JsonParser.toDateTime(startDate);
  DateTime? get endDateTime => JsonParser.toDateTime(endDate);
  DateTime? get createdAtDate => JsonParser.toDateTime(createdAt);

  factory TenantModel.fromJson(Map<String, dynamic> json) {
    return TenantModel(
      id: JsonParser.toInt(json['id']),
      fullName: JsonParser.toText(json['full_name']).trim(),
      phone: JsonParser.toText(json['phone']).trim(),
      address: JsonParser.toNullableString(json['address']),
      startDate: JsonParser.toText(json['start_date']).trim(),
      endDate: JsonParser.toNullableString(json['end_date']),
      status: TenantStatus.fromApi(json['status']),
      createdAt: JsonParser.toNullableString(json['created_at']),
      roomId: JsonParser.toInt(json['room_id']),
      roomNumber: JsonParser.toText(json['room_number']).trim(),
      monthlyPrice: JsonParser.toDouble(json['monthly_price']),
    );
  }

  /// Representasi JSON standar dari model penghuni (`Model -> JSON`).
  Map<String, dynamic> toJson() {
    final trimmedAddress = address?.trim() ?? '';
    final trimmedEndDate = endDate?.trim() ?? '';
    return {
      'id': id,
      'room_id': roomId,
      'room_number': roomNumber.trim(),
      'monthly_price': monthlyPrice,
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'address': trimmedAddress.isEmpty ? null : trimmedAddress,
      'start_date': startDate.trim(),
      'end_date': trimmedEndDate.isEmpty ? null : trimmedEndDate,
      'status': status.apiValue,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// Payload JSON sesuai kontrak `POST` dan `PUT api/tenants.php`.
  ///
  /// - Pada `POST`: sertakan `initialPaymentMethod` (`'tunai'`/`'transfer'`/`'lainnya'`)
  ///   dan opsional `initialPaymentAmount` (default mengikuti harga sewa kamar)
  ///   untuk mencatat pembayaran awal otomatis sebagai pemasukan lunas.
  /// - Pada `PUT`: mengirim `status: 'keluar'` secara otomatis mengubah status
  ///   kamar pada backend menjadi `'kosong'`.
  Map<String, dynamic> toApiPayload({
    required int ownerId,
    bool includeStatus = true,
    double? initialPaymentAmount,
    String? initialPaymentMethod,
    String? initialPaymentNote,
  }) {
    final trimmedAddress = address?.trim() ?? '';
    final trimmedEndDate = endDate?.trim() ?? '';
    final trimmedNote = initialPaymentNote?.trim() ?? '';
    return {
      'owner_id': ownerId,
      'room_id': roomId,
      'full_name': fullName.trim(),
      'phone': phone.trim(),
      'address': trimmedAddress.isEmpty ? null : trimmedAddress,
      'start_date': startDate.trim(),
      'end_date': trimmedEndDate.isEmpty ? null : trimmedEndDate,
      if (includeStatus) 'status': status.apiValue,
      if (initialPaymentMethod != null && initialPaymentMethod.isNotEmpty)
        'initial_payment_method': initialPaymentMethod,
      if (initialPaymentAmount != null && initialPaymentAmount > 0)
        'initial_payment_amount': initialPaymentAmount,
      if (trimmedNote.isNotEmpty) 'initial_payment_note': trimmedNote,
    };
  }

  TenantModel copyWith({
    int? id,
    String? fullName,
    String? phone,
    String? address,
    bool clearAddress = false,
    String? startDate,
    String? endDate,
    bool clearEndDate = false,
    TenantStatus? status,
    String? createdAt,
    int? roomId,
    String? roomNumber,
    double? monthlyPrice,
  }) {
    return TenantModel(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      phone: phone ?? this.phone,
      address: clearAddress ? null : (address ?? this.address),
      startDate: startDate ?? this.startDate,
      endDate: clearEndDate ? null : (endDate ?? this.endDate),
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      roomId: roomId ?? this.roomId,
      roomNumber: roomNumber ?? this.roomNumber,
      monthlyPrice: monthlyPrice ?? this.monthlyPrice,
    );
  }
}
