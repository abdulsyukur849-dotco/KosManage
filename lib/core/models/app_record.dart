// lib/core/models/app_record.dart

enum RecordKind {
  room,
  tenant,
  payment,
  expense,
  complaint,
}

class AppRecord {
  final String id;
  final Map<String, dynamic> data;

  const AppRecord({
    required this.id,
    required this.data,
  });

  String text(String key) => data[key]?.toString() ?? '';

  double number(String key) {
    final val = data[key];
    if (val is num) return val.toDouble();
    if (val is String) return double.tryParse(val) ?? 0.0;
    return 0.0;
  }

  List<String> strings(String key) {
    final val = data[key];
    if (val is List) {
      return val.map((e) => e.toString()).toList();
    }
    if (val is String && val.isNotEmpty) {
      return val
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
    }
    return [];
  }

  AppRecord copyWith({
    String? id,
    Map<String, dynamic>? data,
  }) {
    return AppRecord(
      id: id ?? this.id,
      data: data ?? Map<String, dynamic>.from(this.data),
    );
  }
}
