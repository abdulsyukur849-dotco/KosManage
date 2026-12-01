// lib/core/utils/formatters.dart

String _formatThousands(num value) {
  final absInt = value.abs().round();
  return absInt.toString().replaceAllMapped(
        RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
        (Match m) => '${m[1]}.',
      );
}

/// Format mata uang Rupiah dengan spasi (`Rp 600.000`, `-Rp 200.000`).
String rupiah(dynamic number) {
  final num value = _toNum(number);
  final prefix = value < 0 ? '-Rp ' : 'Rp ';
  return '$prefix${_formatThousands(value)}';
}

/// Format mata uang Rupiah rapat sesuai desain Figma (`Rp2.750.000`, `-Rp250.000`).
String rupiahCompact(dynamic number) {
  final num value = _toNum(number);
  final prefix = value < 0 ? '-Rp' : 'Rp';
  return '$prefix${_formatThousands(value)}';
}

num _toNum(dynamic number) {
  if (number is num) return number;
  if (number is String) return double.tryParse(number.trim()) ?? 0;
  return 0;
}

String displayDate(String? rawDate) {
  if (rawDate == null || rawDate.isEmpty) return '—';
  final dt = DateTime.tryParse(rawDate.replaceFirst(' ', 'T'));
  if (dt == null) return rawDate;
  return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}';
}

String dateOnly(DateTime dt) {
  return '${dt.year}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';
}

String monthLabel(dynamic dateOrString) {
  DateTime? dt;
  if (dateOrString is DateTime) {
    dt = dateOrString;
  } else if (dateOrString is String) {
    dt = DateTime.tryParse(dateOrString);
  }
  if (dt == null) return '$dateOrString';

  const months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];
  return '${months[dt.month - 1]} ${dt.year}';
}

/// Format bulan ringkas untuk pill pilihan bulan Dashboard (`Nov 2026`).
String shortMonthLabel(DateTime dt) {
  const shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${shortMonths[dt.month - 1]} ${dt.year}';
}

/// Format waktu relatif untuk kartu "Aktivitas Terbaru" (`08.24`, `Kemarin`, `12 Nov`).
String relativeActivityTime(DateTime? timestamp, {DateTime? now}) {
  if (timestamp == null) return '';

  final ref = now ?? DateTime.now();
  final today = DateTime(ref.year, ref.month, ref.day);
  final date = DateTime(timestamp.year, timestamp.month, timestamp.day);
  final diffDays = today.difference(date).inDays;

  if (diffDays == 0) {
    final hour = timestamp.hour.toString().padLeft(2, '0');
    final minute = timestamp.minute.toString().padLeft(2, '0');
    return '$hour.$minute';
  }
  if (diffDays == 1) {
    return 'Kemarin';
  }

  const shortMonths = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'Mei',
    'Jun',
    'Jul',
    'Agu',
    'Sep',
    'Okt',
    'Nov',
    'Des',
  ];
  return '${timestamp.day} ${shortMonths[timestamp.month - 1]}';
}

/// Sapaan otomatis sesuai jam lokal perangkat.
String timeGreeting({DateTime? now}) {
  final hour = (now ?? DateTime.now()).hour;
  if (hour >= 4 && hour < 11) return 'Selamat pagi,';
  if (hour >= 11 && hour < 15) return 'Selamat siang,';
  if (hour >= 15 && hour < 18) return 'Selamat sore,';
  return 'Selamat malam,';
}
