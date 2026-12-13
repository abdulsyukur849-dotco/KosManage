// lib/core/constants/feature_schema.dart

import '../models/app_record.dart';

class FieldSpec {
  final String key;
  final String label;
  final String type;
  final bool required;
  final List<String> options;
  final String? hint;

  const FieldSpec(
      this.key,
      this.label, {
        this.type = 'text',
        this.required = true,
        this.options = const [],
        this.hint,
      });
}

class FeatureSchema {
  final String title;
  final String singular;
  final String subtitle;
  final int? navigationIndex;
  final List<String> filters;
  final List<FieldSpec> fields;

  const FeatureSchema({
    required this.title,
    required this.singular,
    required this.subtitle,
    required this.fields,
    this.navigationIndex,
    this.filters = const [],
  });

  static FeatureSchema of(RecordKind kind) => switch (kind) {
    RecordKind.room => const FeatureSchema(
      title: 'Manajemen Kamar',
      singular: 'Kamar',
      subtitle: 'Kelola seluruh kamar kos Anda',
      navigationIndex: 1,
      filters: [
        'Semua',
        'Terisi',
        'Kosong',
        'Perbaikan',
      ],
      fields: [
        FieldSpec(
          'number',
          'Nomor kamar',
          hint: 'Contoh: A-01 atau 101',
        ),
        FieldSpec(
          'price',
          'Harga sewa per bulan',
          type: 'money',
        ),
        FieldSpec(
          'status',
          'Status kamar',
          type: 'select',
          options: [
            'Kosong',
            'Terisi',
            'Perbaikan',
          ],
        ),
      ],
    ),
    RecordKind.tenant => const FeatureSchema(
      title: 'Manajemen Penghuni',
      singular: 'Penghuni',
      subtitle: 'Kelola data penghuni kos Anda',
      navigationIndex: 2,
      filters: [
        'Semua',
        'Aktif',
        'Keluar',
      ],
      fields: [
        FieldSpec('name', 'Nama lengkap'),
        FieldSpec(
          'phone',
          'Nomor telepon',
          type: 'phone',
        ),
        FieldSpec(
          'address',
          'Alamat',
          type: 'multiline',
          required: false,
        ),
        FieldSpec(
          'room_id',
          'Kamar',
          type: 'room',
        ),
        FieldSpec(
          'start_date',
          'Tanggal mulai sewa',
          type: 'date',
        ),
        FieldSpec(
          'end_date',
          'Tanggal selesai sewa',
          type: 'date',
          required: false,
        ),
        FieldSpec(
          'status',
          'Status penghuni',
          type: 'select',
          options: [
            'Aktif',
            'Keluar',
          ],
        ),
      ],
    ),
    RecordKind.payment => const FeatureSchema(
      title: 'Daftar Tagihan',
      singular: 'Tagihan',
      subtitle: 'Pantau tagihan dan pembayaran penghuni',
      filters: [
        'Semua',
        'Belum Bayar',
        'Lunas',
        'Terlambat',
      ],
      fields: [
        FieldSpec(
          'tenant_id',
          'Penghuni',
          type: 'tenant',
        ),
        FieldSpec(
          'period',
          'Periode tagihan',
          type: 'date',
        ),
        FieldSpec(
          'amount',
          'Nominal tagihan',
          type: 'money',
        ),
        FieldSpec(
          'due_date',
          'Tanggal jatuh tempo',
          type: 'date',
        ),
        FieldSpec(
          'note',
          'Catatan',
          type: 'multiline',
          required: false,
        ),
      ],
    ),
    RecordKind.expense => const FeatureSchema(
      title: 'Riwayat Pengeluaran',
      singular: 'Pengeluaran',
      subtitle: 'Catat biaya operasional kos',
      filters: [
        'Semua',
        'Utilitas',
        'Perawatan',
        'Kebersihan',
        'Lainnya',
      ],
      fields: [
        FieldSpec(
          'category',
          'Kategori',
          type: 'select',
          options: [
            'Utilitas',
            'Perawatan',
            'Kebersihan',
            'Lainnya',
          ],
        ),
        FieldSpec(
          'description',
          'Deskripsi',
          hint: 'Contoh: Token listrik, ganti keran',
        ),
        FieldSpec(
          'amount',
          'Nominal',
          type: 'money',
        ),
        FieldSpec(
          'date',
          'Tanggal pengeluaran',
          type: 'date',
        ),
      ],
    ),
    RecordKind.complaint => const FeatureSchema(
      title: 'Daftar Keluhan',
      singular: 'Keluhan',
      subtitle: 'Pantau dan tangani keluhan penghuni',
      filters: [
        'Semua',
        'Menunggu',
        'Diproses',
        'Selesai',
      ],
      fields: [
        FieldSpec(
          'tenant_id',
          'Penghuni',
          type: 'tenant',
        ),
        FieldSpec(
          'title',
          'Judul keluhan',
          hint: 'Contoh: AC tidak dingin, lampu mati',
        ),
        FieldSpec(
          'description',
          'Deskripsi keluhan',
          type: 'multiline',
        ),
        FieldSpec(
          'status',
          'Status',
          type: 'select',
          options: [
            'Menunggu',
            'Diproses',
            'Selesai',
          ],
        ),
      ],
    ),
  };
}