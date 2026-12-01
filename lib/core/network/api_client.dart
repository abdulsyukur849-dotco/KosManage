// lib/core/network/api_client.dart

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants/api_constants.dart';
import 'api_exception.dart';

class ApiClient {
  ApiClient._();

  static final instance = ApiClient._();

  final http.Client _client = http.Client();

  String? token;

  Future<Map<String, dynamic>> request(
    String method,
    String endpoint, {
    Map<String, String>? query,
    Map<String, dynamic>? body,
  }) async {
    if (!ApiConstants.configured) {
      throw const ApiException(
        'Sesi akun belum aktif. Silakan masuk kembali.',
      );
    }

    final path = endpoint.replaceFirst(RegExp(r'^/+'), '');

    final uri = Uri.parse(
      '${ApiConstants.baseUrl}/$path',
    ).replace(queryParameters: query);

    final request = http.Request(method, uri)
      ..headers.addAll({
        'Accept': 'application/json',
        'Content-Type': 'application/json; charset=utf-8',
        if (token != null) 'Authorization': 'Bearer $token',
      });

    if (body != null) {
      request.body = jsonEncode(body);
    }

    try {
      final streamed = await _client
          .send(request)
          .timeout(ApiConstants.timeout);

      final response = await http.Response.fromStream(streamed)
          .timeout(ApiConstants.timeout);

      Map<String, dynamic> result = {};

      if (response.body.trim().isNotEmpty) {
        dynamic decoded;

        try {
          decoded = jsonDecode(response.body);
        } on FormatException {
          throw ApiException(
            'Terjadi gangguan saat memproses data. Silakan coba lagi.',
            statusCode: response.statusCode,
          );
        }

        if (decoded is! Map) {
          throw ApiException(
            'Format data tidak valid. Silakan coba lagi.',
            statusCode: response.statusCode,
          );
        }

        result = Map<String, dynamic>.from(decoded);
      }

      if (response.statusCode < 200 ||
          response.statusCode >= 300 ||
          result['success'] == false) {
        throw ApiException(
          result['message']?.toString() ??
              'Permintaan tidak dapat diproses. Silakan coba lagi.',
          statusCode: response.statusCode,
        );
      }

      return result;
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException(
        'Koneksi habis waktu. Periksa jaringan internet Anda lalu coba lagi.',
      );
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke jaringan. Periksa koneksi internet Anda lalu coba lagi.',
      );
    }
  }
}
