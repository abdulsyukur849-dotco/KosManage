# KosManage

Aplikasi manajemen kos berbasis **Flutter** beserta backend **REST API PHP & MySQL** (`backend/kosmanage_api`).

## Struktur Repositori

- `lib/` — Kode sumber aplikasi Flutter (arsitektur berbasis fitur: `auth`, `dashboard`, `rooms`, `tenants`, `payments`, `expenses`, `complaints`, `more`).
- `assets/` — Aset gambar dan ikon dari desain Figma KosManage.
- `backend/kosmanage_api/` — Backend REST API PHP (PDO MySQL):
  - `index.php` — Cek koneksi database.
  - `api/login.php` & `api/register.php` — Autentikasi & pendaftaran akun pengelola (bcrypt).
  - `api/rooms.php` — CRUD kamar.
  - `api/tenants.php` — CRUD penghuni (otomatis memperbarui status kamar & mencatat pembayaran awal masuk kos berstatus `lunas`).
  - `api/payments.php` — CRUD tagihan & pembayaran.
  - `api/expenses.php` — CRUD pengeluaran operasional.
  - `api/complaints.php` — CRUD keluhan penghuni.
  - `config/database.example.php` — Template konfigurasi koneksi MySQL.
  - `database/kosmanage_db.sql` — Skema database MySQL lengkap.

## Fitur Utama

- **Autentikasi (`Login` & `Daftar Akun`)**: verifikasi email & kata sandi dengan hash bcrypt serta isolasi data per pemilik (`owner_id`).
- **Beranda (`Dashboard`)**: ringkasan saldo bersih bulanan, pemasukan, pengeluaran, grafik okupansi kamar, daftar tagihan belum lunas, aktivitas terbaru, dan pintasan aksi cepat.
- **Manajemen Kamar & Detail Kamar**: pencarian, filter status (`Semua`, `Terisi`, `Kosong`), tampilan detail otomatis untuk kamar terisi vs kosong, edit kamar, kosongkan kamar, dan hapus kamar.
- **Manajemen Penghuni**: daftar penghuni aktif/keluar, pencarian, tambah penghuni baru dengan **pembayaran awal bulan pertama otomatis tercatat sebagai pendapatan**, keluarkan penghuni, dan hapus penghuni.
- **Keuangan**: ringkasan pemasukan & pengeluaran per periode, saldo bersih, riwayat pemasukan/tagihan, riwayat pengeluaran, laporan keuangan, dan grafik tren 6 bulan terakhir.
- **Keluhan Penghuni & Pengaturan (`Lainnya`)**: manajemen status keluhan (`Menunggu`, `Diproses`, `Selesai`), profil pengelola, notifikasi, dan logout.
- **Custom Form Controls**: kalender date picker custom berbahasa Indonesia, option picker bottom sheet dengan pencarian, serta choice pill group.

## Cara Menjalankan Backend (`backend/kosmanage_api`)

1. Salin folder `backend/kosmanage_api` ke root web server Anda (mis. `C:\laragon\www\kosmanage_api` untuk Laragon).
2. Import skema database `backend/kosmanage_api/database/kosmanage_db.sql` ke MySQL.
3. Salin `config/database.example.php` menjadi `config/database.php`, lalu sesuaikan `$host`, `$dbname`, `$username`, dan `$password` MySQL Anda.
4. Pastikan web server & MySQL aktif, lalu uji di browser: `http://localhost/kosmanage_api/index.php`.

## Konfigurasi Base URL API di Flutter

Atur alamat backend REST API pada `lib/core/constants/api_constants.dart`:

- **Android Emulator**: `http://10.0.2.2/kosmanage_api/api` (default)
- **Perangkat Fisik (Wi-Fi LAN)**: sesuaikan `localWifiHost` dan pilih `ApiEnvironment.localWifi`
- **Hosting Online / Produksi**: isi `productionBaseUrl` dan pilih `ApiEnvironment.production`, atau kirim saat build:

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://domain-anda.com/kosmanage_api/api
```

## Menjalankan Aplikasi Flutter

```bash
flutter pub get
flutter analyze
flutter run
```
