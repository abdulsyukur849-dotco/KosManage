import 'package:flutter/material.dart';

/// Palet warna, gradien, radius, dan bayangan terpusat KosManage.
/// Diekstrak dari desain Figma (Login, Dashboard, Manajemen Kamar,
/// Detail Kamar, Detail Kamar - Kosong, dan komponen bersama).
abstract final class AppColors {
  // ---------------------------------------------------------------------------
  // Brand / Primary
  // ---------------------------------------------------------------------------
  /// Warna utama KosManage (#176B5B) — header, tombol utama, harga, komponen.
  static const Color primary = Color(0xFF176B5B);

  /// Variasi hijau tua untuk gradien tombol Login (#0B533A).
  static const Color primaryDark = Color(0xFF0B533A);

  /// Variasi hijau gelap untuk motif & aksen (#0B3D2B).
  static const Color primaryDeep = Color(0xFF0B3D2B);

  /// Warna wordmark "KosManage" di halaman Login (#124E3C).
  static const Color primaryBrandText = Color(0xFF124E3C);

  /// Warna pill filter aktif & tombol "Tambah Kamar" (#006C46).
  static const Color primaryAccent = Color(0xFF006C46);

  /// Warna ikon/teks navigasi aktif & nominal pemasukan (#155B4A).
  static const Color primaryMedium = Color(0xFF155B4A);

  /// Akhir gradien tombol Login (#127351).
  static const Color primaryLight = Color(0xFF127351);

  /// Warna tengah gradien header Detail Kamar (#267C67).
  static const Color primarySoft = Color(0xFF267C67);

  /// Warna sekunder & ring grafik okupansi terisi (#1B8A70).
  static const Color secondary = Color(0xFF1B8A70);

  /// Warna teks sapaan "Selamat pagi," di header (#A6E1C9).
  static const Color headerGreeting = Color(0xFFA6E1C9);

  /// Warna teks judul halaman di header hijau (#FAF8EC).
  static const Color headerTitleCream = Color(0xFFFAF8EC);

  /// Warna tautan "Lupa kata sandi?" di halaman Login (#0E6647).
  static const Color link = Color(0xFF0E6647);

  // ---------------------------------------------------------------------------
  // Backgrounds & Surfaces
  // ---------------------------------------------------------------------------
  /// Background utama aplikasi (#F6F8F7).
  static const Color background = Color(0xFFF6F8F7);

  /// Background krem lembut pada akhir gradien Login & Manajemen Kamar (#F4EFE6).
  static const Color backgroundCream = Color(0xFFF4EFE6);

  /// Background krem muda pada halaman form (#F8F7EF).
  static const Color backgroundForm = Color(0xFFF8F7EF);

  /// Permukaan kartu & input putih bersih (#FFFFFF).
  static const Color surface = Color(0xFFFFFFFF);

  /// Permukaan kartu hangat pada Manajemen Kamar & kolom pencarian (#FCFAF8).
  static const Color surfaceWarm = Color(0xFFFCFAF8);

  /// Latar tombol sekunder/batal pada dialog (#F2F5F3).
  static const Color surfaceMuted = Color(0xFFF2F5F3);

  /// Latar tombol ikon notifikasi di header (#F0F4EA).
  static const Color surfaceBell = Color(0xFFF0F4EA);

  /// Latar bulat ikon kamar & kotak fasilitas (#EEF5EF).
  static const Color iconSurface = Color(0xFFEEF5EF);

  /// Latar bulat ikon pada kartu ringkasan Manajemen Kamar (#EFF4EC).
  static const Color iconSurfaceAlt = Color(0xFFEFF4EC);

  /// Latar chip fasilitas belum dipilih & tautan (#EDF3EA).
  static const Color chipSurface = Color(0xFFEDF3EA);

  /// Latar pill menu navigasi bawah aktif (#D5E4DA).
  static const Color sage = Color(0xFFD5E4DA);

  /// Alias eksplisit untuk latar tab aktif di BottomNavigationBar.
  static const Color navActiveBg = Color(0xFFD5E4DA);

  /// Latar tombol pengingat lonceng kecil pada kartu Belum Lunas (#F4EEE5).
  static const Color reminderBg = Color(0xFFF4EEE5);

  /// Latar ikon pembayaran diterima di Aktivitas Terbaru (#F3EEE5).
  static const Color activityPaymentBg = Color(0xFFF3EEE5);

  // ---------------------------------------------------------------------------
  // Borders & Dividers
  // ---------------------------------------------------------------------------
  /// Garis tepi standar 1px untuk kartu, input, dan chip (#DCE6DF).
  static const Color border = Color(0xFFDCE6DF);

  /// Garis tepi 1px untuk input halaman Login (#DCE3DF).
  static const Color borderInput = Color(0xFFDCE3DF);

  /// Garis tepi tipis 0.7px untuk kartu daftar aktivitas (#E3E4E1).
  static const Color borderSubtle = Color(0xFFE3E4E1);

  /// Garis tepi tombol batal dialog (#DEE5E1).
  static const Color borderDialog = Color(0xFFDEE5E1);

  /// Garis pemisah antar baris informasi kamar (#E5EAE7).
  static const Color divider = Color(0xFFE5EAE7);

  /// Garis pemisah daftar pada Dashboard (#E0E1DE).
  static const Color dividerWarm = Color(0xFFE0E1DE);

  /// Garis pemisah pada kartu Saldo Bersih (#DEDFDD).
  static const Color dividerSummary = Color(0xFFDEDFDD);

  /// Garis pemisah vertikal pemasukan/pengeluaran (#E4E5E2).
  static const Color dividerVertical = Color(0xFFE4E5E2);

  // ---------------------------------------------------------------------------
  // Text Colors
  // ---------------------------------------------------------------------------
  /// Warna teks utama (#1A2421).
  static const Color textPrimary = Color(0xFF1A2421);

  /// Warna judul bagian & nomor kamar (#1C2820).
  static const Color textHeading = Color(0xFF1C2820);

  /// Warna judul kartu & nilai info di Detail Kamar (#203C35).
  static const Color textCardTitle = Color(0xFF203C35);

  /// Warna angka KPI besar seperti saldo & okupansi (#191724).
  static const Color textStrong = Color(0xFF191724);

  /// Warna teks judul kartu ringkasan angka (#121713).
  static const Color textStatNumber = Color(0xFF121713);

  /// Warna teks label di kartu ringkasan Dashboard (#141714).
  static const Color textCardSmall = Color(0xFF141714);

  /// Warna teks sekunder umum (#626B65).
  static const Color textSecondary = Color(0xFF626B65);

  /// Warna label baris informasi & subjudul (#687D75).
  static const Color textMuted = Color(0xFF687D75);

  /// Warna placeholder input (#7A8681).
  static const Color textHint = Color(0xFF7A8681);

  /// Warna placeholder pencarian kamar (#68716C).
  static const Color textSearchHint = Color(0xFF68716C);

  /// Warna teks tab navigasi tidak aktif (#50534F).
  static const Color textNavInactive = Color(0xFF50534F);

  /// Warna teks tab filter tidak aktif (#34463A).
  static const Color textFilterInactive = Color(0xFF34463A);

  /// Warna teks subtitle Login (#3D4A45).
  static const Color textSubtitleLogin = Color(0xFF3D4A45);

  /// Warna teks catatan kaki Login (#5C6863).
  static const Color textFooterLogin = Color(0xFF5C6863);

  /// Warna teks dialog (#263A35).
  static const Color textDialog = Color(0xFF263A35);

  /// Warna teks & ikon redup (#777A77).
  static const Color muted = Color(0xFF777A77);

  // ---------------------------------------------------------------------------
  // Semantic & Status Colors
  // ---------------------------------------------------------------------------
  /// Badge status kamar "Terisi" — latar (#D9EEDD) & teks (#23663D).
  static const Color statusOccupiedBg = Color(0xFFD9EEDD);
  static const Color statusOccupiedText = Color(0xFF23663D);

  /// Badge status kamar "Kosong" — latar (#F9E9C6) & teks (#875A20).
  static const Color statusEmptyBg = Color(0xFFF9E9C6);
  static const Color statusEmptyText = Color(0xFF875A20);

  /// Badge status kamar "Perbaikan" — latar (#FFE5D2) & teks (#AE503C).
  static const Color statusMaintenanceBg = Color(0xFFFFE5D2);
  static const Color statusMaintenanceText = Color(0xFFAE503C);

  /// Tombol "Kosongkan Kamar" pada Detail Kamar (#FBF2E0 & border #E6CE9C).
  static const Color emptyActionBg = Color(0xFFFBF2E0);
  static const Color emptyActionBorder = Color(0xFFE6CE9C);

  /// Warna positif / pemasukan bertambah (#1C6B56).
  static const Color success = Color(0xFF1C6B56);

  /// Warna peringatan / dot "Belum bayar" (#E8A338).
  static const Color warning = Color(0xFFE8A338);

  /// Latar peringatan hangat (#F9E9C6).
  static const Color warningLight = Color(0xFFF9E9C6);

  /// Warna bahaya / dot "Terlambat" (#C43735).
  static const Color danger = Color(0xFFC43735);

  /// Lencana merah "Baru" (#BD3837).
  static const Color dangerBadge = Color(0xFFBD3837);

  /// Titik indikator notifikasi merah (#E34A43).
  static const Color dangerNotification = Color(0xFFE34A43);

  /// Latar lembut ikon keluhan / pesan error (#F9E7E1).
  static const Color dangerLight = Color(0xFFF9E7E1);

  /// Warna nominal pengeluaran di Dashboard (#AE503C).
  static const Color expenseText = Color(0xFFAE503C);

  /// Warna error standar tema (#C43735).
  static const Color error = Color(0xFFC43735);

  /// Warna track kosong pada grafik donat Okupansi (#D3D5D1).
  static const Color chartTrack = Color(0xFFD3D5D1);

  // ---------------------------------------------------------------------------
  // Gradients (Figma Exact)
  // ---------------------------------------------------------------------------
  /// Gradien latar halaman Login (180deg).
  static const LinearGradient loginBackgroundGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.24, 0.52],
    colors: [
      Color(0xFF125B41),
      Color(0xFF83A593),
      Color(0xFFF4EFE6),
    ],
  );

  /// Gradien tombol "Masuk" di halaman Login (90deg).
  static const LinearGradient loginButtonGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [
      primaryDark,
      primaryLight,
    ],
  );

  /// Gradien latar halaman utama seperti Manajemen Kamar (180deg).
  static const LinearGradient mainScreenGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.17, 0.28, 0.50],
    colors: [
      primary,
      Color(0xFF1D6655),
      Color(0xFFBBD2C0),
      backgroundCream,
    ],
  );

  /// Gradien header halaman Detail Kamar (180deg).
  static const LinearGradient detailHeaderGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    stops: [0.0, 0.60, 1.0],
    colors: [
      primary,
      primarySoft,
      background,
    ],
  );
}

/// Konstanta border radius standar dari Figma.
abstract final class AppRadius {
  static const double badgeSmall = 5.0;
  static const double badge = 7.0;
  static const double badgeMedium = 8.0;
  static const double iconBox = 9.0;
  static const double inputLogin = 10.0;
  static const double buttonLogin = 10.0;
  static const double quickAction = 10.0;
  static const double cardCompact = 11.0;
  static const double card = 12.0;
  static const double input = 12.0;
  static const double chip = 12.0;
  static const double balanceCard = 13.0;
  static const double button = 14.0;
  static const double monthPill = 14.0;
  static const double searchBar = 15.0;
  static const double dialog = 16.0;
  static const double roomCard = 17.0;
  static const double filterPill = 19.0;
  static const double fab = 22.0;
  static const double navPill = 28.0;
}

/// Konstanta shadow standar dari Figma.
abstract final class AppShadows {
  /// Input Login: 0px 4px 12px rgba(13, 78, 58, 0.08)
  static const List<BoxShadow> input = [
    BoxShadow(
      color: Color(0x140D4E3A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];

  /// Kartu saldo Dashboard: 0px 7px 12px rgba(24, 60, 46, 0.17)
  static const List<BoxShadow> balanceCard = [
    BoxShadow(
      color: Color(0x2B183C2E),
      blurRadius: 12,
      offset: Offset(0, 7),
    ),
  ];

  /// Kartu Dashboard (Okupansi, Belum Lunas, Aktivitas): 0px 5px 10px rgba(78, 69, 55, 0.14)
  static const List<BoxShadow> dashboardCard = [
    BoxShadow(
      color: Color(0x244E4537),
      blurRadius: 10,
      offset: Offset(0, 5),
    ),
  ];

  /// Tombol Aksi Cepat Dashboard: 0px 5px 9px rgba(41, 69, 54, 0.13)
  static const List<BoxShadow> quickAction = [
    BoxShadow(
      color: Color(0x21294536),
      blurRadius: 9,
      offset: Offset(0, 5),
    ),
  ];

  /// Kartu ringkasan Manajemen Kamar: 0px 1.8px 4.5px rgba(51, 69, 46, 0.12)
  static const List<BoxShadow> summaryCard = [
    BoxShadow(
      color: Color(0x1F33452E),
      blurRadius: 4.5,
      offset: Offset(0, 1.8),
    ),
  ];

  /// Kartu kamar & search bar: 0px 3px 6px rgba(41, 59, 46, 0.12)
  static const List<BoxShadow> roomCard = [
    BoxShadow(
      color: Color(0x1F293B2E),
      blurRadius: 6,
      offset: Offset(0, 3),
    ),
  ];

  /// Tombol utama Login: 0px 6px 16px rgba(11, 83, 58, 0.22)
  static const List<BoxShadow> loginButton = [
    BoxShadow(
      color: Color(0x380B533A),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];

  /// Tombol Edit Kamar: 0px 2px 6px rgba(23, 107, 92, 0.14)
  static const List<BoxShadow> primaryButton = [
    BoxShadow(
      color: Color(0x24176B5C),
      blurRadius: 6,
      offset: Offset(0, 2),
    ),
  ];

  /// Tombol Tambah Kamar (FAB): 0px 4px 8px rgba(0, 69, 36, 0.22)
  static const List<BoxShadow> fab = [
    BoxShadow(
      color: Color(0x38004524),
      blurRadius: 8,
      offset: Offset(0, 4),
    ),
  ];

  /// Dialog konfirmasi: 0px 8px 24px rgba(0, 20, 15, 0.16)
  static const List<BoxShadow> dialog = [
    BoxShadow(
      color: Color(0x2900140F),
      blurRadius: 24,
      offset: Offset(0, 8),
    ),
  ];
}
