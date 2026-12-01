// lib/core/network/api_mapper.dart

import 'dart:convert';

import '../models/app_record.dart';

class ApiMapper {
  static int positiveId(dynamic value, String field) {
    final id = int.tryParse('$value');

    if (id == null || id < 1) {
      throw FormatException('$field tidak valid.');
    }

    return id;
  }

  static double amount(dynamic value) {
    final result = value is num
        ? value.toDouble()
        : double.tryParse('$value');

    if (result == null || !result.isFinite || result <= 0) {
      throw const FormatException(
        'Nominal harus lebih dari 0.',
      );
    }

    return result;
  }

  static String date(
      dynamic value, {
        bool optional = false,
      }) {
    final text = value?.toString().trim() ?? '';

    if (text.isEmpty && optional) return '';

    if (!RegExp(r'^\d{4}-\d{2}-\d{2}$').hasMatch(text)) {
      throw const FormatException(
        'Tanggal harus menggunakan format YYYY-MM-DD.',
      );
    }

    final parsed = DateTime.tryParse(text);

    if (parsed == null ||
        parsed.toIso8601String().substring(0, 10) != text) {
      throw const FormatException('Tanggal tidak valid.');
    }

    return text;
  }

  static List<String> facilities(dynamic value) {
    if (value == null || value == '') return [];

    if (value is List) {
      return value
          .map((item) => '$item'.trim())
          .where((item) => item.isNotEmpty)
          .toList();
    }

    final text = '$value'.trim();

    if (text.startsWith('[')) {
      try {
        final decoded = jsonDecode(text);

        if (decoded is List) {
          return facilities(decoded);
        }
      } on FormatException {
        // Lanjutkan dengan format teks biasa.
      }
    }

    return text
        .split(RegExp(r'[,;\n]'))
        .map((item) => item.trim())
        .where((item) => item.isNotEmpty)
        .toList();
  }

  static String label(dynamic value) {
    return const {
      'kosong': 'Kosong',
      'terisi': 'Terisi',
      'perbaikan': 'Perbaikan',
      'aktif': 'Aktif',
      'keluar': 'Keluar',
      'belum_bayar': 'Belum Bayar',
      'lunas': 'Lunas',
      'terlambat': 'Terlambat',
      'menunggu': 'Menunggu',
      'diproses': 'Diproses',
      'selesai': 'Selesai',
    }['$value'.toLowerCase()] ??
        (value?.toString() ?? '');
  }

  static String status(dynamic value) {
    return '$value'
        .trim()
        .toLowerCase()
        .replaceAll(' ', '_');
  }

  static String? method(dynamic value) {
    final text = value?.toString().trim().toLowerCase() ?? '';

    if (text.isEmpty) return null;

    return switch (text) {
      'transfer bank' || 'transfer' => 'transfer',
      'tunai' => 'tunai',
      'lainnya' => 'lainnya',
      _ => throw const FormatException(
        'Metode pembayaran tidak didukung API.',
      ),
    };
  }

  static AppRecord fromApi(
      RecordKind kind,
      Map<String, dynamic> json,
      ) {
    final id = positiveId(json['id'], 'id').toString();

    final data = Map<String, dynamic>.from(json)
      ..remove('id');

    switch (kind) {
      case RecordKind.room:
        data['number'] = json['room_number'];
        data['price'] = json['monthly_price'];
        data['facilities'] = facilities(json['facilities']);
        data['status'] = label(json['status']);

      case RecordKind.tenant:
        data['name'] = json['full_name'];
        data['room_id'] = json['room_id']?.toString() ?? '';
        data['status'] = label(json['status']);

      case RecordKind.payment:
        data['tenant_id'] = json['tenant_id']?.toString() ?? '';
        data['period'] = json['billing_month'];

        data['method'] = switch (json['payment_method']) {
          'transfer' => 'Transfer bank',
          'tunai' => 'Tunai',
          'lainnya' => 'Lainnya',
          _ => '',
        };

        data['status'] = label(json['status']);

      case RecordKind.expense:
        data['date'] = json['expense_date'];

      case RecordKind.complaint:
        data['tenant_id'] = json['tenant_id']?.toString() ?? '';
        data['status'] = label(json['status']);

        data['date'] = '${json['created_at'] ?? ''}'
            .split(RegExp('[ T]'))
            .first;
    }

    return AppRecord(
      id: id,
      data: data,
    );
  }

  static Map<String, dynamic> toApi(
      RecordKind kind,
      Map<String, dynamic> data,
      int ownerId,
      ) {
    final common = <String, dynamic>{
      'owner_id': positiveId(ownerId, 'owner_id'),
    };

    switch (kind) {
      case RecordKind.room:
        return {
          ...common,
          'room_number': '${data['number'] ?? ''}'.trim(),
          'monthly_price': amount(data['price']),
          'facilities': facilities(data['facilities']).join(', '),
          'status': status(data['status'] ?? 'Kosong'),
        };

      case RecordKind.tenant:
        final endDate = date(
          data['end_date'],
          optional: true,
        );

        final rawInitialMethod = data['initial_payment_method'];
        final rawInitialAmount = data['initial_payment_amount'];
        final rawInitialNote = data['initial_payment_note']?.toString().trim();

        return {
          ...common,
          'room_id': positiveId(data['room_id'], 'room_id'),
          'full_name': '${data['name'] ?? ''}'.trim(),
          'phone': '${data['phone'] ?? ''}'.trim(),
          'address': '${data['address'] ?? ''}'.trim(),
          'start_date': date(data['start_date']),
          'end_date': endDate.isEmpty ? null : endDate,
          'status': status(data['status'] ?? 'Aktif'),
          if (rawInitialMethod != null && '$rawInitialMethod'.trim().isNotEmpty)
            'initial_payment_method': method(rawInitialMethod),
          if (rawInitialAmount != null && '$rawInitialAmount'.trim().isNotEmpty)
            'initial_payment_amount': amount(rawInitialAmount),
          if (rawInitialNote != null && rawInitialNote.isNotEmpty)
            'initial_payment_note': rawInitialNote,
        };

      case RecordKind.payment:
        final paymentStatus = status(
          data['status'] ?? 'Belum Bayar',
        );

        final paymentMethod = paymentStatus == 'lunas'
            ? method(data['method'])
            : null;

        if (paymentStatus == 'lunas' && paymentMethod == null) {
          throw const FormatException(
            'Metode pembayaran wajib diisi jika tagihan lunas.',
          );
        }

        return {
          ...common,
          'tenant_id': positiveId(data['tenant_id'], 'tenant_id'),
          'billing_month': date(data['period']),
          'amount': amount(data['amount']),
          'due_date': date(data['due_date']),
          'status': paymentStatus,
          'payment_method': paymentMethod,
          'note': '${data['note'] ?? ''}'.trim(),

          // paid_at ditentukan oleh payments.php.
        };

      case RecordKind.expense:
        return {
          ...common,
          'category': '${data['category'] ?? ''}'.trim(),
          'description': '${data['description'] ?? ''}'.trim(),
          'amount': amount(data['amount']),
          'expense_date': date(data['date']),
        };

      case RecordKind.complaint:
        return {
          ...common,
          'tenant_id': positiveId(data['tenant_id'], 'tenant_id'),
          'title': '${data['title'] ?? ''}'.trim(),
          'description': '${data['description'] ?? ''}'.trim(),
          'status': status(data['status'] ?? 'Menunggu'),
        };
    }
  }
}