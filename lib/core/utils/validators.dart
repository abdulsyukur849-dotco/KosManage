abstract final class Validators {
  static String? required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Wajib diisi';
    }
    return null;
  }

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email wajib diisi';
    }
    final emailRegExp = RegExp(r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,}$');
    if (!emailRegExp.hasMatch(text)) {
      return 'Masukkan alamat email yang valid';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.trim().isEmpty) {
      return 'Kata sandi wajib diisi';
    }
    if (text.length < 4) {
      return 'Kata sandi minimal 4 karakter';
    }
    return null;
  }

  static String? validateEmail(String? value) => email(value);

  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName wajib diisi';
    }
    return null;
  }

  static String? amount(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Wajib diisi';
    }
    final num = double.tryParse(value);
    if (num == null || num <= 0) {
      return 'Jumlah harus berupa angka lebih dari 0';
    }
    return null;
  }

  static String? phone(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Nomor telepon wajib diisi';
    }
    if (text.length > 20) {
      return 'Nomor telepon maksimal 20 karakter';
    }
    final digitsOnly = text.replaceAll(RegExp(r'[\s\-\(\)\+]'), '');
    if (!RegExp(r'^\d{8,15}$').hasMatch(digitsOnly)) {
      return 'Masukkan nomor telepon yang valid (8-15 digit)';
    }
    return null;
  }
}
