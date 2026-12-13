import '../../../core/utils/json_parser.dart';

/// Enum status pembayaran sesuai validasi `api/payments.php`:
/// `['belum_bayar', 'lunas', 'terlambat']`.
enum PaymentStatus {
  belumBayar('belum_bayar', 'Belum Bayar'),
  lunas('lunas', 'Lunas'),
  terlambat('terlambat', 'Terlambat');

  final String apiValue;
  final String label;

  const PaymentStatus(this.apiValue, this.label);

  static PaymentStatus fromApi(dynamic value) {
    final normalized = value?.toString().trim().toLowerCase() ?? '';
    return switch (normalized) {
      'lunas' => PaymentStatus.lunas,
      'terlambat' => PaymentStatus.terlambat,
      _ => PaymentStatus.belumBayar,
    };
  }
}

/// Enum metode pembayaran sesuai validasi `api/payments.php`:
/// `['tunai', 'transfer', 'lainnya']`.
enum PaymentMethod {
  tunai('tunai', 'Tunai'),
  transfer('transfer', 'Transfer bank'),
  lainnya('lainnya', 'Lainnya');

  final String apiValue;
  final String label;

  const PaymentMethod(this.apiValue, this.label);

  static PaymentMethod? fromApi(dynamic value) {
    if (value == null) return null;
    final normalized = value.toString().trim().toLowerCase();
    if (normalized.isEmpty) return null;
    return switch (normalized) {
      'tunai' => PaymentMethod.tunai,
      'transfer' || 'transfer bank' => PaymentMethod.transfer,
      'lainnya' => PaymentMethod.lainnya,
      _ => null,
    };
  }
}

/// Model data pembayaran yang cocok 100% dengan JSON `api/payments.php`.
///
/// Field GET `api/payments.php?owner_id={owner_id}` (opsional `&tenant_id={id}`):
/// `id`, `owner_id`, `tenant_id`, `full_name`, `room_number`, `billing_month`,
/// `amount`, `due_date`, `paid_at`, `payment_method`, `status`, `note`, `created_at`.
class PaymentModel {
  final int id;
  final int ownerId;
  final int tenantId;
  final String fullName;
  final String roomNumber;
  final String billingMonth;
  final double amount;
  final String dueDate;
  final String? paidAt;
  final PaymentMethod? paymentMethod;
  final PaymentStatus status;
  final String? note;
  final String? createdAt;

  const PaymentModel({
    required this.id,
    required this.ownerId,
    required this.tenantId,
    required this.fullName,
    required this.roomNumber,
    required this.billingMonth,
    required this.amount,
    required this.dueDate,
    this.paidAt,
    this.paymentMethod,
    required this.status,
    this.note,
    this.createdAt,
  });

  DateTime? get billingMonthDate => JsonParser.toDateTime(billingMonth);
  DateTime? get dueDateTime => JsonParser.toDateTime(dueDate);
  DateTime? get paidAtDate => JsonParser.toDateTime(paidAt);
  DateTime? get createdAtDate => JsonParser.toDateTime(createdAt);

  /// Status efektif dengan memperhitungkan tanggal jatuh tempo hari ini.
  PaymentStatus effectiveStatus({DateTime? now}) {
    if (status == PaymentStatus.lunas) return PaymentStatus.lunas;
    final reference = now ?? DateTime.now();
    final today = DateTime(reference.year, reference.month, reference.day);
    final due = dueDateTime;
    if (status == PaymentStatus.terlambat ||
        (due != null && due.isBefore(today))) {
      return PaymentStatus.terlambat;
    }
    return PaymentStatus.belumBayar;
  }

  bool get isPaid => status == PaymentStatus.lunas;

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: JsonParser.toInt(json['id']),
      ownerId: JsonParser.toInt(json['owner_id']),
      tenantId: JsonParser.toInt(json['tenant_id']),
      fullName: JsonParser.toText(json['full_name']).trim(),
      roomNumber: JsonParser.toText(json['room_number']).trim(),
      billingMonth: JsonParser.toText(json['billing_month']).trim(),
      amount: JsonParser.toDouble(json['amount']),
      dueDate: JsonParser.toText(json['due_date']).trim(),
      paidAt: JsonParser.toNullableString(json['paid_at']),
      paymentMethod: PaymentMethod.fromApi(json['payment_method']),
      status: PaymentStatus.fromApi(json['status']),
      note: JsonParser.toNullableString(json['note']),
      createdAt: JsonParser.toNullableString(json['created_at']),
    );
  }

  /// Representasi JSON standar dari model pembayaran/tagihan (`Model -> JSON`).
  Map<String, dynamic> toJson() {
    final trimmedNote = note?.trim() ?? '';
    return {
      'id': id,
      'owner_id': ownerId,
      'tenant_id': tenantId,
      'full_name': fullName.trim(),
      'room_number': roomNumber.trim(),
      'billing_month': billingMonth.trim(),
      'amount': amount,
      'due_date': dueDate.trim(),
      'paid_at': paidAt,
      'payment_method': paymentMethod?.apiValue,
      'status': status.apiValue,
      'note': trimmedNote.isEmpty ? null : trimmedNote,
      if (createdAt != null) 'created_at': createdAt,
    };
  }

  /// Payload JSON sesuai kontrak `POST` dan `PUT api/payments.php`.
  /// Nilai `paid_at` diisi otomatis oleh server saat `status == 'lunas'`.
  Map<String, dynamic> toApiPayload({required int ownerId}) {
    final trimmedNote = note?.trim() ?? '';
    return {
      'owner_id': ownerId,
      'tenant_id': tenantId,
      'billing_month': billingMonth.trim(),
      'amount': amount,
      'due_date': dueDate.trim(),
      'payment_method':
          status == PaymentStatus.lunas ? paymentMethod?.apiValue : null,
      'status': status.apiValue,
      'note': trimmedNote.isEmpty ? null : trimmedNote,
    };
  }
}
