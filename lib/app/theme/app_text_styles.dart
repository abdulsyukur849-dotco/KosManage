import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Gaya tipografi terpusat KosManage berbasis font Inter dari Figma.
///
/// Catatan font: menggunakan family `Inter` dengan fallback sistem
/// (`Roboto`, `sans-serif`). Bila berkas `Inter-*.ttf` ditambahkan ke
/// `assets/fonts/` dan didaftarkan di `pubspec.yaml` (atau lewat `google_fonts`),
/// seluruh gaya teks otomatis memakai font Inter lokal.
abstract final class AppTextStyles {
  static const String fontFamily = 'Inter';
  static const List<String> fontFamilyFallback = ['Roboto', 'sans-serif'];

  static const TextStyle _base = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    color: AppColors.textPrimary,
  );

  /// Wordmark "KosManage" di halaman Login (35px Bold, -3% tracking).
  static const TextStyle brandWordmark = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 35,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.05,
    color: AppColors.primaryBrandText,
  );

  /// Judul halaman di header hijau seperti "Manajemen Kamar" / "Detail Kamar" (26px Bold).
  static const TextStyle pageTitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    color: AppColors.headerTitleCream,
  );

  /// Heading utama seperti "Selamat datang kembali" & nomor kamar besar (26px Bold).
  static const TextStyle heading = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.78,
    color: AppColors.textPrimary,
  );

  /// Angka KPI utama saldo Dashboard (26px Bold, line-height 33px).
  static const TextStyle kpiLarge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 26,
    fontWeight: FontWeight.w700,
    height: 33 / 26,
    color: AppColors.textStrong,
  );

  /// Angka KPI kartu ringkasan Manajemen Kamar (24.5px Bold).
  static const TextStyle kpiMedium = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 24.5,
    fontWeight: FontWeight.w700,
    color: AppColors.textStatNumber,
  );

  /// Angka persentase Okupansi Dashboard (22px Bold, line-height 27px).
  static const TextStyle kpiOccupancy = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 27 / 22,
    color: AppColors.textStrong,
  );

  /// Sorotan harga sewa di Detail Kamar (21px SemiBold).
  static const TextStyle priceHighlight = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 21,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  /// Nama brand "KosManage" di header aplikasi (20px Bold, line-height 25px).
  static const TextStyle appBarBrand = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    height: 25 / 20,
    color: AppColors.surface,
  );

  /// Judul bagian seperti "Daftar Kamar" & nomor kamar pada kartu (20px Bold).
  static const TextStyle sectionTitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 20,
    fontWeight: FontWeight.w700,
    color: AppColors.textHeading,
  );

  /// Teks sapaan "Selamat pagi," di Dashboard (18px Regular, line-height 23px).
  static const TextStyle greeting = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 18,
    fontWeight: FontWeight.w400,
    height: 23 / 18,
    color: AppColors.headerGreeting,
  );

  /// Judul sub-bagian & dialog seperti "Informasi Kamar" (18px Bold).
  static const TextStyle title = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: AppColors.textHeading,
  );

  /// Harga kamar sekunder pada Detail Kamar - Kosong (17px SemiBold).
  static const TextStyle priceSubtitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 17,
    fontWeight: FontWeight.w600,
    color: AppColors.primary,
  );

  /// Judul kartu pada Detail Kamar (16px Bold).
  static const TextStyle cardTitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w700,
    color: AppColors.textCardTitle,
  );

  /// Teks tombol besar seperti tombol "Masuk" Login (16px SemiBold).
  static const TextStyle buttonLarge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.48,
    color: AppColors.surface,
  );

  /// Nominal Pemasukan/Pengeluaran pada kartu Saldo Dashboard (15px Bold).
  static const TextStyle amountSmall = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 15,
    fontWeight: FontWeight.w700,
    height: 20 / 15,
    color: AppColors.primaryMedium,
  );

  /// Teks isi agak besar seperti subjudul header & nama penghuni kartu kamar (14.5px Regular).
  static const TextStyle bodyLarge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14.5,
    fontWeight: FontWeight.w400,
    color: AppColors.textSecondary,
  );

  /// Harga per bulan pada kartu kamar & nilai info kamar (14.5px SemiBold).
  static const TextStyle bodySemiBold = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14.5,
    fontWeight: FontWeight.w600,
    color: AppColors.textHeading,
  );

  /// Teks body standar (14px Regular).
  static const TextStyle body = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: AppColors.textPrimary,
  );

  /// Label field input & teks semibold 14px (14px SemiBold).
  static const TextStyle label = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.42,
    color: AppColors.textPrimary,
  );

  /// Teks tombol standar seperti "Edit Kamar", "Kosongkan Kamar", filter pill (14px SemiBold).
  static const TextStyle button = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    color: AppColors.surface,
  );

  /// Subjudul kartu & keterangan ringkas (13px Regular).
  static const TextStyle subtitle = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 13,
    fontWeight: FontWeight.w400,
    color: AppColors.textMuted,
  );

  /// Teks badge status kamar "Terisi" / "Kosong" & tombol FAB (13px SemiBold).
  static const TextStyle badge = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    color: AppColors.statusOccupiedText,
  );

  /// Judul kartu kecil Dashboard seperti "Okupansi", "Belum Lunas (2)" (13px Bold).
  static const TextStyle cardHeadingSmall = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 13,
    fontWeight: FontWeight.w700,
    height: 17 / 13,
    color: AppColors.textCardSmall,
  );

  /// Keterangan & label info baris (12px Regular, line-height 17px).
  static const TextStyle caption = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 17 / 12,
    color: AppColors.textMuted,
  );

  /// Keterangan kecil Dashboard seperti "Saldo Bersih Bulan Ini", aksi cepat (11.5px Regular).
  static const TextStyle captionSmall = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 11.5,
    fontWeight: FontWeight.w400,
    height: 15 / 11.5,
    color: AppColors.muted,
  );

  /// Label menu BottomNavigationBar (11px Regular, line-height 14px).
  static const TextStyle navLabel = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 14 / 11,
    color: AppColors.textNavInactive,
  );

  /// Teks legenda kecil & status dot (11px Regular, line-height 15px).
  static const TextStyle micro = TextStyle(
    fontFamily: fontFamily,
    fontFamilyFallback: fontFamilyFallback,
    fontSize: 11,
    fontWeight: FontWeight.w400,
    height: 15 / 11,
    color: AppColors.textSecondary,
  );

  /// Helper untuk membuat variasi warna/ketebalan dari teks dasar Inter.
  static TextStyle custom({
    required double fontSize,
    FontWeight fontWeight = FontWeight.w400,
    Color? color,
    double? height,
    double? letterSpacing,
  }) {
    return _base.copyWith(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? AppColors.textPrimary,
      height: height,
      letterSpacing: letterSpacing,
    );
  }
}
