// lib/core/constants/api_constants.dart

/// Pilihan target backend terpusat (hanya untuk konfigurasi build/developer,
/// tidak ditampilkan di UI pengguna akhir).
enum ApiEnvironment {
  /// Hosting online / produksi (tanpa perlu menyalakan Laragon).
  production,

  /// Android Emulator lokal (Laragon di komputer host via 10.0.2.2).
  androidEmulator,

  /// Perangkat fisik dalam 1 jaringan Wi-Fi lokal dengan Laragon.
  localWifi,

  /// Perangkat fisik via USB (`adb reverse tcp:80 tcp:80`).
  adbReverse,

  /// Alamat kustom lewat `--dart-define=API_BASE_URL=...`.
  custom,
}

abstract final class ApiConstants {
  static const bool useApi = true;

  // ---------------------------------------------------------------------------
  // KONFIGURASI HOSTING ONLINE (UBAH DI SINI SAAT DEPLOY)
  // ---------------------------------------------------------------------------
  /// 1. Ganti URL di bawah ini dengan alamat hosting `kosmanage_api/api` Anda.
  /// 2. Ubah `defaultEnvironment` menjadi `ApiEnvironment.production`.
  ///
  /// Alternatif tanpa mengubah kode saat build APK:
  /// `flutter build apk --dart-define=API_BASE_URL=https://domain-anda.com/kosmanage_api/api`
  static const String productionBaseUrl =
      'https://domain-anda.com/kosmanage_api/api';

  // Konfigurasi lokal untuk pengembangan dengan Laragon
  static const String apiPath = '/kosmanage_api/api';
  static const String localWifiHost = '192.168.1.27';
  static const String emulatorHost = '10.0.2.2';
  static const String adbReverseHost = '127.0.0.1';

  static const String emulatorBaseUrl = 'http://$emulatorHost$apiPath';
  static const String localWifiBaseUrl = 'http://$localWifiHost$apiPath';
  static const String adbReverseBaseUrl = 'http://$adbReverseHost$apiPath';

  /// Default mengarah ke `adbReverse` (`http://127.0.0.1/kosmanage_api/api`)
  /// untuk perangkat fisik Android via USB (`adb reverse tcp:80 tcp:80`).
  /// Ganti ke `ApiEnvironment.production` setelah `productionBaseUrl` diisi
  /// URL hosting online Anda.
  static const ApiEnvironment defaultEnvironment =
      ApiEnvironment.adbReverse;

  // ---------------------------------------------------------------------------
  // Nama Endpoint REST API (`kosmanage_api/api/`)
  // ---------------------------------------------------------------------------
  static const String healthCheckEndpoint = 'index.php';
  static const String loginEndpoint = 'login.php';
  static const String registerEndpoint = 'register.php';
  static const String roomsEndpoint = 'rooms.php';
  static const String tenantsEndpoint = 'tenants.php';
  static const String paymentsEndpoint = 'payments.php';
  static const String expensesEndpoint = 'expenses.php';
  static const String complaintsEndpoint = 'complaints.php';

  static const int defaultOwnerId = 1;

  static const String _envBaseUrl = String.fromEnvironment('API_BASE_URL');

  static ApiEnvironment _environment =
      _envBaseUrl.isNotEmpty ? ApiEnvironment.custom : defaultEnvironment;

  static String _baseUrl = _envBaseUrl.isNotEmpty
      ? _envBaseUrl
      : baseUrlFor(defaultEnvironment);

  static int _ownerId = const int.fromEnvironment(
    'OWNER_ID',
    defaultValue: 0,
  );

  static ApiEnvironment get environment => _environment;
  static String get baseUrl => _baseUrl;
  static int get ownerId => _ownerId;

  static String get rootUrl {
    if (_baseUrl.endsWith('/api')) {
      return _baseUrl.substring(0, _baseUrl.length - 4);
    }
    return _baseUrl;
  }

  static String get healthCheckUrl => '$rootUrl/$healthCheckEndpoint';

  static bool get configured => _ownerId > 0 && _baseUrl.isNotEmpty;

  static const Duration timeout = Duration(seconds: 25);

  static String baseUrlFor(ApiEnvironment env) {
    return switch (env) {
      ApiEnvironment.production => productionBaseUrl,
      ApiEnvironment.androidEmulator => emulatorBaseUrl,
      ApiEnvironment.localWifi => localWifiBaseUrl,
      ApiEnvironment.adbReverse => adbReverseBaseUrl,
      ApiEnvironment.custom => _baseUrl,
    };
  }

  static void useEnvironment(ApiEnvironment env, {int? ownerId}) {
    _environment = env;
    if (env != ApiEnvironment.custom) {
      _baseUrl = baseUrlFor(env);
    }
    if (ownerId != null && ownerId > 0) {
      _ownerId = ownerId;
    }
  }

  static void configure({
    required String baseUrl,
    required int ownerId,
  }) {
    final normalized = baseUrl.trim().replaceFirst(RegExp(r'/+$'), '');
    final uri = Uri.tryParse(normalized);

    if (uri == null ||
        !['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw const FormatException('Konfigurasi koneksi tidak valid.');
    }

    if (ownerId < 1) {
      throw const FormatException('Sesi akun tidak valid.');
    }

    _baseUrl = normalized;
    _ownerId = ownerId;

    if (normalized == productionBaseUrl) {
      _environment = ApiEnvironment.production;
    } else if (normalized == emulatorBaseUrl) {
      _environment = ApiEnvironment.androidEmulator;
    } else if (normalized == localWifiBaseUrl) {
      _environment = ApiEnvironment.localWifi;
    } else if (normalized == adbReverseBaseUrl) {
      _environment = ApiEnvironment.adbReverse;
    } else {
      _environment = ApiEnvironment.custom;
    }
  }

  static void clearSession() {
    _ownerId = 0;
  }
}
