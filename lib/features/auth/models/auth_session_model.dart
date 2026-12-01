import '../../../core/utils/json_parser.dart';

/// Model sesi pengelola kos.
///
/// Catatan backend (`C:\laragon\www\kosmanage_api`):
/// Saat ini backend PHP belum memiliki endpoint `auth.php` / `login.php` dan
/// memfilter seluruh resource menggunakan parameter `owner_id`. Model ini tetap
/// menyimpan `email`, `name`, `phone`, dan `token` (opsional) agar kompatibel
/// dengan desain layar Login Figma maupun penambahan endpoint auth di masa depan.
class AuthSessionModel {
  final int ownerId;
  final String baseUrl;
  final String name;
  final String email;
  final String phone;
  final String? token;

  const AuthSessionModel({
    required this.ownerId,
    required this.baseUrl,
    this.name = 'Pengelola Kos',
    this.email = '',
    this.phone = '',
    this.token,
  });

  bool get isValid => ownerId > 0 && baseUrl.isNotEmpty;

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      ownerId: JsonParser.toInt(json['owner_id'] ?? json['id']),
      baseUrl: JsonParser.toText(json['base_url']),
      name: JsonParser.toText(
        json['full_name'] ?? json['name'],
        fallback: 'Pengelola Kos',
      ),
      email: JsonParser.toText(json['email']),
      phone: JsonParser.toText(json['phone']),
      token: JsonParser.toNullableString(json['token']),
    );
  }

  Map<String, dynamic> toJson() => {
        'owner_id': ownerId,
        'base_url': baseUrl,
        'name': name,
        'email': email,
        'phone': phone,
        if (token != null) 'token': token,
      };

  AuthSessionModel copyWith({
    int? ownerId,
    String? baseUrl,
    String? name,
    String? email,
    String? phone,
    String? token,
  }) {
    return AuthSessionModel(
      ownerId: ownerId ?? this.ownerId,
      baseUrl: baseUrl ?? this.baseUrl,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      token: token ?? this.token,
    );
  }
}
