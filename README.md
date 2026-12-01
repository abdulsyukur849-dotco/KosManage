# KosManage App

Aplikasi manajemen kos berbasis **Flutter** yang terintegrasi dengan REST API PHP & MySQL (`kosmanage_api`).

## Fitur Utama

- **Autentikasi (`Login` & `Daftar Akun`)**: verifikasi email & kata sandi dengan hash bcrypt serta isolasi data per pemilik (`owner_id`).
- **Beranda (`Dashboard`)**: ringkasan saldo bersih bulanan, pemasukan, pengeluaran, grafik okupansi kamar, daftar tagihan belum lunas, aktivitas terbaru, dan pintasan aksi cepat.
- **Manajemen Kamar & Detail Kamar**: pencarian, filter status (`Semua`, `Terisi`, `Kosong`), tampilan detail otomatis untuk kamar terisi vs kosong, edit kamar, kosongkan kamar, dan hapus kamar.
- **Manajemen Penghuni**: daftar penghuni aktif/keluar, pencarian, tambah penghuni baru dengan **pembayaran awal bulan pertama otomatis tercatat sebagai pendapatan**, keluarkan penghuni, dan hapus penghuni.
- **Keuangan**: ringkasan pemasukan & pengeluaran per periode, saldo bersih, riwayat pemasukan/tagihan, riwayat pengeluaran, laporan keuangan, dan grafik tren 6 bulan terakhir.
- **Keluhan Penghuni & Pengaturan (`Lainnya`)**: manajemen status keluhan (`Menunggu`, `Diproses`, `Selesai`), profil pengelola, notifikasi, dan logout.
- **Custom Form Controls**: kalender date picker custom berbahasa Indonesia, option picker bottom sheet dengan pencarian, serta choice pill group.

## Konfigurasi Base URL API

Atur alamat backend REST API pada `lib/core/constants/api_constants.dart`:

- **Android Emulator**: `http://10.0.2.2/kosmanage_api/api` (default)
- **Perangkat Fisik (Wi-Fi LAN)**: sesuaikan `localWifiHost` dan pilih `ApiEnvironment.localWifi`
- **Hosting Online / Produksi**: isi `productionBaseUrl` dan pilih `ApiEnvironment.production`, atau kirim saat build:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://domain-anda.com/kosmanage_api/api
```

## Menjalankan Proyek

```bash
flutter pub get
flutter analyze
flutter run
```
