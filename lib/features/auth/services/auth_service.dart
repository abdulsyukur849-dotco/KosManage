// lib/features/auth/services/auth_service.dart

import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../../../core/controllers/app_controller.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../../core/utils/json_parser.dart';
import '../models/auth_session_model.dart';

class AuthService {
  AuthService._();

  static final instance = AuthService._();

  final http.Client _http = http.Client();

  bool signedIn = false;
  AuthSessionModel? currentSession;

  /// Menjalankan autentikasi pengelola kos ke endpoint `POST api/login.php`.
  Future<AuthSessionModel> login({
    required String email,
    required String password,
    String? baseUrl,
  }) async {
    final normalizedEmail = email.trim();
    final resolvedBaseUrl = (baseUrl ?? ApiConstants.baseUrl)
        .trim()
        .replaceFirst(RegExp(r'/+$'), '');

    if (normalizedEmail.isEmpty) {
      throw const ApiException('Email wajib diisi.');
    }

    if (password.trim().isEmpty) {
      throw const ApiException('Kata sandi wajib diisi.');
    }

    final uri = Uri.tryParse(
      '$resolvedBaseUrl/${ApiConstants.loginEndpoint}',
    );

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      throw const ApiException(
        'Layanan belum siap digunakan. Silakan coba lagi nanti.',
      );
    }

    signedIn = false;

    http.Response response;
    try {
      response = await _http
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
            },
            body: jsonEncode({
              'email': normalizedEmail,
              'password': password,
            }),
          )
          .timeout(ApiConstants.timeout);
    } on TimeoutException {
      throw const ApiException(
        'Koneksi habis waktu. Periksa jaringan internet Anda lalu coba lagi.',
      );
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke jaringan. Periksa koneksi internet Anda lalu coba lagi.',
      );
    }

    Map<String, dynamic> decodedBody = {};
    if (response.body.trim().isNotEmpty) {
      try {
        final parsed = jsonDecode(response.body);
        if (parsed is Map) {
          decodedBody = Map<String, dynamic>.from(parsed);
        }
      } on FormatException {
        throw ApiException(
          'Terjadi gangguan layanan sementara. Silakan coba lagi.',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decodedBody['success'] != true) {
      throw ApiException(
        decodedBody['message']?.toString() ??
            'Email atau kata sandi tidak sesuai. Silakan periksa kembali.',
        statusCode: response.statusCode,
      );
    }

    final rawData = decodedBody['data'];
    if (rawData is! Map) {
      throw const ApiException(
        'Gagal memuat data akun. Silakan coba lagi.',
      );
    }

    final dataMap = Map<String, dynamic>.from(rawData);
    final sessionOwnerId = JsonParser.toInt(
      dataMap['owner_id'] ?? dataMap['id'],
    );

    if (sessionOwnerId < 1) {
      throw const ApiException(
        'Data akun tidak lengkap. Silakan coba lagi.',
      );
    }

    final token = JsonParser.toNullableString(
      dataMap['token'] ?? decodedBody['token'],
    );
    final name = JsonParser.toText(
      dataMap['name'] ?? dataMap['full_name'],
      fallback: 'Pengelola Kos',
    );
    final userEmail = JsonParser.toText(
      dataMap['email'],
      fallback: normalizedEmail,
    );
    final phone = JsonParser.toText(dataMap['phone']);

    ApiClient.instance.token = token;
    ApiConstants.configure(
      baseUrl: resolvedBaseUrl,
      ownerId: sessionOwnerId,
    );

    final store = AppController.instance;
    store.reset();
    store.updateProfile(name, userEmail, phone);
    await store.load();

    if (store.error != null) {
      ApiClient.instance.token = null;
      ApiConstants.clearSession();
      throw ApiException(store.error!);
    }

    final session = AuthSessionModel(
      ownerId: sessionOwnerId,
      baseUrl: ApiConstants.baseUrl,
      name: name,
      email: userEmail,
      phone: phone,
      token: token,
    );

    currentSession = session;
    signedIn = true;

    return session;
  }

  /// Mendaftarkan akun pengelola kos baru ke endpoint `POST api/register.php`,
  /// lalu langsung mengaktifkan sesi dan memuat data kos milik akun tersebut.
  Future<AuthSessionModel> register({
    required String name,
    required String email,
    required String password,
    String? baseUrl,
  }) async {
    final normalizedName = name.trim();
    final normalizedEmail = email.trim().toLowerCase();
    final resolvedBaseUrl = (baseUrl ?? ApiConstants.baseUrl)
        .trim()
        .replaceFirst(RegExp(r'/+$'), '');

    if (normalizedName.isEmpty) {
      throw const ApiException('Nama lengkap wajib diisi.');
    }

    if (normalizedEmail.isEmpty) {
      throw const ApiException('Email wajib diisi.');
    }

    if (password.trim().length < 6) {
      throw const ApiException('Kata sandi minimal 6 karakter.');
    }

    final uri = Uri.tryParse(
      '$resolvedBaseUrl/${ApiConstants.registerEndpoint}',
    );

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty) {
      throw const ApiException(
        'Layanan belum siap digunakan. Silakan coba lagi nanti.',
      );
    }

    signedIn = false;

    http.Response response;
    try {
      response = await _http
          .post(
            uri,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json; charset=utf-8',
            },
            body: jsonEncode({
              'name': normalizedName,
              'email': normalizedEmail,
              'password': password,
            }),
          )
          .timeout(ApiConstants.timeout);
    } on TimeoutException {
      throw const ApiException(
        'Koneksi habis waktu. Periksa jaringan internet Anda lalu coba lagi.',
      );
    } catch (_) {
      throw const ApiException(
        'Tidak dapat terhubung ke jaringan. Periksa koneksi internet Anda lalu coba lagi.',
      );
    }

    Map<String, dynamic> decodedBody = {};
    if (response.body.trim().isNotEmpty) {
      try {
        final parsed = jsonDecode(response.body);
        if (parsed is Map) {
          decodedBody = Map<String, dynamic>.from(parsed);
        }
      } on FormatException {
        throw ApiException(
          'Terjadi gangguan layanan sementara. Silakan coba lagi.',
          statusCode: response.statusCode,
        );
      }
    }

    if (response.statusCode < 200 ||
        response.statusCode >= 300 ||
        decodedBody['success'] != true) {
      throw ApiException(
        decodedBody['message']?.toString() ??
            'Pendaftaran gagal. Silakan periksa kembali data Anda.',
        statusCode: response.statusCode,
      );
    }

    final rawData = decodedBody['data'];
    if (rawData is! Map) {
      throw const ApiException(
        'Gagal memuat data akun baru. Silakan coba masuk.',
      );
    }

    final dataMap = Map<String, dynamic>.from(rawData);
    final sessionOwnerId = JsonParser.toInt(
      dataMap['owner_id'] ?? dataMap['id'],
    );

    if (sessionOwnerId < 1) {
      throw const ApiException(
        'Data akun baru tidak lengkap. Silakan coba masuk.',
      );
    }

    final token = JsonParser.toNullableString(
      dataMap['token'] ?? decodedBody['token'],
    );
    final registeredName = JsonParser.toText(
      dataMap['name'],
      fallback: normalizedName,
    );
    final registeredEmail = JsonParser.toText(
      dataMap['email'],
      fallback: normalizedEmail,
    );

    ApiClient.instance.token = token;
    ApiConstants.configure(
      baseUrl: resolvedBaseUrl,
      ownerId: sessionOwnerId,
    );

    final store = AppController.instance;
    store.reset();
    store.updateProfile(registeredName, registeredEmail, '');
    await store.load();

    if (store.error != null) {
      ApiClient.instance.token = null;
      ApiConstants.clearSession();
      throw ApiException(store.error!);
    }

    final session = AuthSessionModel(
      ownerId: sessionOwnerId,
      baseUrl: ApiConstants.baseUrl,
      name: registeredName,
      email: registeredEmail,
      phone: '',
      token: token,
    );

    currentSession = session;
    signedIn = true;

    return session;
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    throw const ApiException(
      'Fitur ubah kata sandi belum tersedia saat ini.',
    );
  }

  void logout() {
    signedIn = false;
    currentSession = null;

    ApiClient.instance.token = null;
    ApiConstants.clearSession();
    AppController.instance.reset();
  }
}
