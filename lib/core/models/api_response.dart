import '../utils/json_parser.dart';

/// Pembungkus standar seluruh response JSON dari `C:\laragon\www\kosmanage_api`.
///
/// Format backend:
/// ```json
/// {
///   "success": true,
///   "message": "...",
///   "total": 12,
///   "data": ...
/// }
/// ```
class ApiResponse<T> {
  final bool success;
  final String message;
  final int? total;
  final T? data;

  const ApiResponse({
    required this.success,
    required this.message,
    this.total,
    this.data,
  });

  factory ApiResponse.fromJson(
    Map<String, dynamic> json,
    T Function(dynamic rawData)? fromData,
  ) {
    final rawData = json['data'];
    return ApiResponse<T>(
      success: json['success'] == true,
      message: JsonParser.toText(json['message']),
      total: JsonParser.toNullableInt(json['total']),
      data: rawData != null && fromData != null ? fromData(rawData) : null,
    );
  }
}

/// Response dari `GET /kosmanage_api/index.php`.
class HealthCheckModel {
  final String databaseName;

  const HealthCheckModel({required this.databaseName});

  factory HealthCheckModel.fromJson(Map<String, dynamic> json) {
    return HealthCheckModel(
      databaseName: JsonParser.toText(json['database_name']),
    );
  }

  Map<String, dynamic> toJson() => {
        'database_name': databaseName,
      };
}
