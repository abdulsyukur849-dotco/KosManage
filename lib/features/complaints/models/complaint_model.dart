import '../../../core/utils/json_parser.dart';

/// Enum status keluhan sesuai validasi `api/complaints.php`:
/// `['menunggu', 'diproses', 'selesai']`.
enum ComplaintStatus {
  menunggu('menunggu', 'Menunggu'),
  diproses('diproses', 'Diproses'),
  selesai('selesai', 'Selesai');

  final String apiValue;
  final String label;

  const ComplaintStatus(this.apiValue, this.label);

  static ComplaintStatus fromApi(dynamic value) {
    final normalized = value?.toString().trim().toLowerCase() ?? '';
    return switch (normalized) {
      'diproses' => ComplaintStatus.diproses,
      'selesai' => ComplaintStatus.selesai,
      _ => ComplaintStatus.menunggu,
    };
  }
}

/// Model data keluhan penghuni yang cocok 100% dengan JSON `api/complaints.php`.
///
/// Field GET `api/complaints.php?owner_id={owner_id}`:
/// `id`, `tenant_id`, `title`, `description`, `status`, `created_at`.
class ComplaintModel {
  final int id;
  final int tenantId;
  final String title;
  final String description;
  final ComplaintStatus status;
  final String? createdAt;

  const ComplaintModel({
    required this.id,
    required this.tenantId,
    required this.title,
    required this.description,
    required this.status,
    this.createdAt,
  });

  DateTime? get createdAtDate => JsonParser.toDateTime(createdAt);

  bool get isNew => status == ComplaintStatus.menunggu;

  factory ComplaintModel.fromJson(Map<String, dynamic> json) {
    return ComplaintModel(
      id: JsonParser.toInt(json['id']),
      tenantId: JsonParser.toInt(json['tenant_id']),
      title: JsonParser.toText(json['title']).trim(),
      description: JsonParser.toText(json['description']).trim(),
      status: ComplaintStatus.fromApi(json['status']),
      createdAt: JsonParser.toNullableString(json['created_at']),
    );
  }

  /// Representasi JSON standar dari model keluhan (`Model -> JSON`).
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tenant_id': tenantId,
      'title': title.trim(),
      'description': description.trim(),
      'status': status.apiValue,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// Payload JSON sesuai kontrak `POST` dan `PUT api/complaints.php`.
  Map<String, dynamic> toApiPayload({required int ownerId}) {
    return {
      'owner_id': ownerId,
      'tenant_id': tenantId,
      'title': title.trim(),
      'description': description.trim(),
      'status': status.apiValue,
    };
  }
}
