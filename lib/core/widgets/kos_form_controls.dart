import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_text_styles.dart';
import '../utils/formatters.dart';

/// Item pilihan untuk [KosOptionSheet] dan [KosChoiceChips].
class KosOptionItem {
  final String value;
  final String label;
  final String? subtitle;
  final IconData? icon;

  const KosOptionItem({
    required this.value,
    required this.label,
    this.subtitle,
    this.icon,
  });
}

const List<String> _indonesianMonths = [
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

const List<String> _indonesianWeekdays = [
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _shortWeekdays = [
  'Sen',
  'Sel',
  'Rab',
  'Kam',
  'Jum',
  'Sab',
  'Min',
];

/// Memformat `YYYY-MM-DD` menjadi tampilan ramah dibaca (`1 Desember 2026`).
String formatIndonesianDate(String rawDate) {
  final dt = DateTime.tryParse(rawDate.trim());
  if (dt == null) return rawDate;
  return '${dt.day} ${_indonesianMonths[dt.month - 1]} ${dt.year}';
}

/// Memformat `YYYY-MM-DD` menjadi bulan dan tahun Indonesia (`Desember 2026`).
String formatIndonesianMonthYear(String rawDate) {
  final dt = DateTime.tryParse(rawDate.trim());
  if (dt == null) return rawDate;
  return '${_indonesianMonths[dt.month - 1]} ${dt.year}';
}

/// Menambahkan [months] bulan ke [base] dengan menjaga agar hari tidak
/// melampaui jumlah hari pada bulan tujuan (mis. 31 Jan + 1 bulan -> 28/29 Feb).
DateTime addMonths(DateTime base, int months) {
  final totalMonths = base.year * 12 + (base.month - 1) + months;
  final targetYear = totalMonths ~/ 12;
  final targetMonth = (totalMonths % 12) + 1;
  final lastDayOfMonth = DateTime(targetYear, targetMonth + 1, 0).day;
  final clampedDay = base.day > lastDayOfMonth ? lastDayOfMonth : base.day;
  return DateTime(targetYear, targetMonth, clampedDay);
}

/// Item tombol pintas tanggal untuk [showKosDatePicker] dan [KosDateFormField].
class KosDatePreset {
  final String label;
  final DateTime date;

  const KosDatePreset({
    required this.label,
    required this.date,
  });
}

String _formatFullIndonesianDate(DateTime dt) {
  final weekday = _indonesianWeekdays[dt.weekday - 1];
  final month = _indonesianMonths[dt.month - 1];
  return '$weekday, ${dt.day} $month ${dt.year}';
}

// =============================================================================
// 1. CUSTOM KOSMANAGE CALENDAR DATE PICKER (BOTTOM SHEET)
// =============================================================================

/// Menampilkan pemilih tanggal kalender custom bergaya KosManage Figma
/// (menggantikan `showDatePicker` bawaan sistem).
Future<DateTime?> showKosDatePicker({
  required BuildContext context,
  required DateTime initialDate,
  String title = 'Pilih Tanggal',
  DateTime? firstDate,
  DateTime? lastDate,
  List<KosDatePreset>? quickPresets,
}) {
  final minDate = firstDate ?? DateTime(2000, 1, 1);
  final maxDate = lastDate ?? DateTime(2100, 12, 31);

  return showModalBottomSheet<DateTime>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _KosCalendarSheet(
      title: title,
      initialDate: initialDate,
      firstDate: minDate,
      lastDate: maxDate,
      quickPresets: quickPresets,
    ),
  );
}

class _KosCalendarSheet extends StatefulWidget {
  final String title;
  final DateTime initialDate;
  final DateTime firstDate;
  final DateTime lastDate;
  final List<KosDatePreset>? quickPresets;

  const _KosCalendarSheet({
    required this.title,
    required this.initialDate,
    required this.firstDate,
    required this.lastDate,
    this.quickPresets,
  });

  @override
  State<_KosCalendarSheet> createState() => _KosCalendarSheetState();
}

class _KosCalendarSheetState extends State<_KosCalendarSheet> {
  late DateTime _selectedDate;
  late DateTime _displayedMonth;
  bool _selectingYear = false;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime(
      widget.initialDate.year,
      widget.initialDate.month,
      widget.initialDate.day,
    );
    _displayedMonth = DateTime(_selectedDate.year, _selectedDate.month, 1);
  }

  void _selectAndJump(DateTime date) {
    final normalized = DateTime(date.year, date.month, date.day);
    setState(() {
      _selectedDate = normalized;
      _displayedMonth = DateTime(normalized.year, normalized.month, 1);
      _selectingYear = false;
    });
  }

  void _changeMonth(int delta) {
    final next = DateTime(_displayedMonth.year, _displayedMonth.month + delta, 1);
    if (next.year < widget.firstDate.year || next.year > widget.lastDate.year) {
      return;
    }
    setState(() => _displayedMonth = next);
  }

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),

              // Header emerald dengan tanggal terpilih
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: AppColors.loginButtonGradient,
                  borderRadius: BorderRadius.circular(AppRadius.dialog),
                  boxShadow: AppShadows.primaryButton,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.surface.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.calendar_month_rounded,
                        color: AppColors.surface,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.title,
                            style: AppTextStyles.caption.copyWith(
                              color: AppColors.headerGreeting,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            _formatFullIndonesianDate(_selectedDate),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.cardTitle.copyWith(
                              color: AppColors.headerTitleCream,
                              fontSize: 16.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Pintasan cepat (bawaan atau kustom via quickPresets)
              Builder(
                builder: (_) {
                  final presets = widget.quickPresets ??
                      [
                        KosDatePreset(label: 'Hari Ini', date: today),
                        KosDatePreset(
                          label: 'Awal Bulan',
                          date: DateTime(today.year, today.month, 1),
                        ),
                        KosDatePreset(
                          label: '+7 Hari',
                          date: today.add(const Duration(days: 7)),
                        ),
                        KosDatePreset(
                          label: '+30 Hari',
                          date: today.add(const Duration(days: 30)),
                        ),
                      ];

                  if (presets.isEmpty) {
                    return const SizedBox.shrink();
                  }

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(presets.length, (index) {
                          final preset = presets[index];
                          return Padding(
                            padding: EdgeInsets.only(
                              right: index < presets.length - 1 ? 8 : 0,
                            ),
                            child: _QuickDateChip(
                              label: preset.label,
                              selected: _isSameDay(_selectedDate, preset.date),
                              onTap: () => _selectAndJump(preset.date),
                            ),
                          );
                        }),
                      ),
                    ),
                  );
                },
              ),

              // Bar navigasi bulan & tahun
              Row(
                children: [
                  _NavIconBox(
                    icon: Icons.chevron_left_rounded,
                    onTap: _selectingYear ? null : () => _changeMonth(-1),
                  ),
                  Expanded(
                    child: Center(
                      child: InkWell(
                        onTap: () =>
                            setState(() => _selectingYear = !_selectingYear),
                        borderRadius: BorderRadius.circular(10),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '${_indonesianMonths[_displayedMonth.month - 1]} ${_displayedMonth.year}',
                                style: AppTextStyles.cardTitle.copyWith(
                                  color: AppColors.textHeading,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Icon(
                                _selectingYear
                                    ? Icons.keyboard_arrow_up_rounded
                                    : Icons.keyboard_arrow_down_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  _NavIconBox(
                    icon: Icons.chevron_right_rounded,
                    onTap: _selectingYear ? null : () => _changeMonth(1),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Konten utama: Grid Tahun atau Grid Hari
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: _selectingYear
                    ? _buildYearGrid()
                    : _buildMonthCalendar(today),
              ),
              const SizedBox(height: 16),

              // Tombol aksi bawah
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: AppColors.surfaceMuted,
                          foregroundColor: AppColors.textDialog,
                          side: const BorderSide(color: AppColors.borderDialog),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.card),
                          ),
                        ),
                        child: const Text('Batal'),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: SizedBox(
                      height: 46,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, _selectedDate),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.surface,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.card),
                          ),
                        ),
                        child: const Text('Pilih Tanggal'),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildYearGrid() {
    final baseYear = DateTime.now().year;
    final years = List.generate(15, (i) => baseYear - 5 + i);

    return SizedBox(
      key: const ValueKey('year-grid'),
      height: 248,
      child: GridView.builder(
        itemCount: years.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 2.2,
        ),
        itemBuilder: (context, index) {
          final year = years[index];
          final isSelected = year == _displayedMonth.year;

          return Material(
            color: isSelected ? AppColors.primary : AppColors.chipSurface,
            borderRadius: BorderRadius.circular(AppRadius.chip),
            child: InkWell(
              onTap: () {
                setState(() {
                  _displayedMonth = DateTime(year, _displayedMonth.month, 1);
                  _selectingYear = false;
                });
              },
              borderRadius: BorderRadius.circular(AppRadius.chip),
              child: Center(
                child: Text(
                  '$year',
                  style: AppTextStyles.button.copyWith(
                    color: isSelected
                        ? AppColors.surface
                        : AppColors.textCardTitle,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildMonthCalendar(DateTime today) {
    final daysInMonth =
        DateTime(_displayedMonth.year, _displayedMonth.month + 1, 0).day;
    final firstWeekdayOffset = _displayedMonth.weekday - 1; // Senin = 0
    final totalCells = firstWeekdayOffset + daysInMonth;
    final rowCount = (totalCells / 7).ceil();

    return Column(
      key: ValueKey('month-${_displayedMonth.year}-${_displayedMonth.month}'),
      children: [
        // Baris nama hari (Sen - Min)
        Row(
          children: List.generate(7, (index) {
            final isSunday = index == 6;
            return Expanded(
              child: Center(
                child: Text(
                  _shortWeekdays[index],
                  style: AppTextStyles.caption.copyWith(
                    fontWeight: FontWeight.w600,
                    color: isSunday
                        ? AppColors.expenseText
                        : AppColors.textMuted,
                  ),
                ),
              ),
            );
          }),
        ),
        const SizedBox(height: 8),
        // Grid tanggal
        Column(
          children: List.generate(rowCount, (row) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Row(
                children: List.generate(7, (col) {
                  final cellIndex = row * 7 + col;
                  final dayNum = cellIndex - firstWeekdayOffset + 1;

                  if (dayNum < 1 || dayNum > daysInMonth) {
                    return const Expanded(child: SizedBox(height: 38));
                  }

                  final cellDate = DateTime(
                    _displayedMonth.year,
                    _displayedMonth.month,
                    dayNum,
                  );
                  final isSelected = _isSameDay(cellDate, _selectedDate);
                  final isToday = _isSameDay(cellDate, today);
                  final isSunday = col == 6;

                  return Expanded(
                    child: Center(
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            setState(() => _selectedDate = cellDate);
                          },
                          customBorder: const CircleBorder(),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppColors.primary
                                  : isToday
                                      ? AppColors.iconSurface
                                      : Colors.transparent,
                              shape: BoxShape.circle,
                              border: !isSelected && isToday
                                  ? Border.all(
                                      color: AppColors.primary,
                                      width: 1.5,
                                    )
                                  : null,
                              boxShadow:
                                  isSelected ? AppShadows.primaryButton : null,
                            ),
                            child: Center(
                              child: Text(
                                '$dayNum',
                                style: AppTextStyles.body.copyWith(
                                  fontSize: 13.5,
                                  fontWeight: isSelected || isToday
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isSelected
                                      ? AppColors.surface
                                      : isToday
                                          ? AppColors.primary
                                          : isSunday
                                              ? AppColors.expenseText
                                              : AppColors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _QuickDateChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _QuickDateChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.primary : AppColors.chipSurface,
      borderRadius: BorderRadius.circular(AppRadius.filterPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.filterPill),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          child: Text(
            label,
            style: AppTextStyles.caption.copyWith(
              color: selected ? AppColors.surface : AppColors.textCardTitle,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}

class _NavIconBox extends StatelessWidget {
  final IconData icon;
  final VoidCallback? onTap;

  const _NavIconBox({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.iconSurface,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Icon(
            icon,
            color: onTap == null ? AppColors.border : AppColors.primary,
            size: 22,
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 2. CUSTOM KOSMANAGE OPTION PICKER BOTTOM SHEET
// =============================================================================

/// Menampilkan bottom sheet pemilih opsi custom bergaya KosManage Figma
/// (menggantikan dropdown bawaan sistem dan `SimpleDialog`).
Future<String?> showKosOptionSheet({
  required BuildContext context,
  required String title,
  String? subtitle,
  required List<KosOptionItem> options,
  String? selectedValue,
  String emptyMessage = 'Belum ada pilihan yang tersedia.',
  IconData headerIcon = Icons.tune_rounded,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => _KosOptionPickerSheet(
      title: title,
      subtitle: subtitle,
      options: options,
      selectedValue: selectedValue,
      emptyMessage: emptyMessage,
      headerIcon: headerIcon,
    ),
  );
}

class _KosOptionPickerSheet extends StatefulWidget {
  final String title;
  final String? subtitle;
  final List<KosOptionItem> options;
  final String? selectedValue;
  final String emptyMessage;
  final IconData headerIcon;

  const _KosOptionPickerSheet({
    required this.title,
    this.subtitle,
    required this.options,
    this.selectedValue,
    required this.emptyMessage,
    required this.headerIcon,
  });

  @override
  State<_KosOptionPickerSheet> createState() => _KosOptionPickerSheetState();
}

class _KosOptionPickerSheetState extends State<_KosOptionPickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final showSearch = widget.options.length > 4;
    final filtered = widget.options.where((item) {
      if (_query.trim().isEmpty) return true;
      final q = _query.trim().toLowerCase();
      return item.label.toLowerCase().contains(q) ||
          (item.subtitle ?? '').toLowerCase().contains(q);
    }).toList();

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.72,
      ),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            10,
            18,
            MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: AppColors.iconSurface,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.headerIcon,
                      color: AppColors.primary,
                      size: 21,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.title,
                          style: AppTextStyles.cardTitle,
                        ),
                        if (widget.subtitle != null &&
                            widget.subtitle!.isNotEmpty)
                          Text(
                            widget.subtitle!,
                            style: AppTextStyles.caption,
                          ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
              if (showSearch) ...[
                const SizedBox(height: 12),
                Container(
                  height: 44,
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: TextField(
                    onChanged: (v) => setState(() => _query = v),
                    style: AppTextStyles.body,
                    decoration: InputDecoration(
                      hintText: 'Cari pilihan...',
                      hintStyle: AppTextStyles.body.copyWith(
                        color: AppColors.textHint,
                      ),
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: AppColors.textHint,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 11,
                      ),
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 12),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 28),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.inbox_outlined,
                        size: 36,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.emptyMessage,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.caption,
                      ),
                    ],
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final isSelected = item.value == widget.selectedValue;

                      return Material(
                        color: isSelected
                            ? AppColors.iconSurface
                            : AppColors.surfaceWarm,
                        borderRadius: BorderRadius.circular(AppRadius.button),
                        child: InkWell(
                          onTap: () => Navigator.pop(context, item.value),
                          borderRadius: BorderRadius.circular(AppRadius.button),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(AppRadius.button),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primary
                                    : AppColors.border,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                if (item.icon != null) ...[
                                  Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.chipSurface,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: Icon(
                                      item.icon,
                                      size: 19,
                                      color: isSelected
                                          ? AppColors.surface
                                          : AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                ],
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.label,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTextStyles.bodySemiBold
                                            .copyWith(
                                          color: isSelected
                                              ? AppColors.primary
                                              : AppColors.textHeading,
                                        ),
                                      ),
                                      if (item.subtitle != null &&
                                          item.subtitle!.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          item.subtitle!,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: AppTextStyles.caption,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 22,
                                  height: 22,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? AppColors.primary
                                        : Colors.transparent,
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected
                                          ? AppColors.primary
                                          : AppColors.border,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: isSelected
                                      ? const Icon(
                                          Icons.check_rounded,
                                          size: 14,
                                          color: AppColors.surface,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// 3. CUSTOM FORM FIELDS (DATE PICKER FIELD, OPTION SELECTOR FIELD, CHOICE CHIPS)
// =============================================================================

/// Field input tanggal custom yang menampilkan tanggal format Indonesia
/// (`1 Desember 2026`) dan membuka [showKosDatePicker] saat diketuk.
class KosDateFormField extends StatelessWidget {
  final String value;
  final String title;
  final String hint;
  final bool enabled;
  final bool optional;
  final List<KosDatePreset>? quickPresets;
  final DateTime? defaultInitialDate;
  final String Function(String rawDate)? displayFormatter;
  final String? Function(String?)? validator;
  final ValueChanged<String> onChanged;

  const KosDateFormField({
    super.key,
    required this.value,
    required this.title,
    this.hint = 'Pilih tanggal',
    this.enabled = true,
    this.optional = false,
    this.quickPresets,
    this.defaultInitialDate,
    this.displayFormatter,
    this.validator,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: ValueKey('kos-date-$title-$value'),
      initialValue: value,
      validator: validator,
      builder: (state) {
        final hasValue = value.trim().isNotEmpty;
        final hasError = state.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: enabled ? AppColors.surface : AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.input),
              child: InkWell(
                onTap: !enabled
                    ? null
                    : () async {
                        final initial = DateTime.tryParse(value) ??
                            defaultInitialDate ??
                            DateTime.now();
                        final picked = await showKosDatePicker(
                          context: context,
                          initialDate: initial,
                          title: title,
                          quickPresets: quickPresets,
                        );
                        if (picked == null || !state.mounted) return;
                        final formatted = dateOnly(picked);
                        state.didChange(formatted);
                        onChanged(formatted);
                      },
                borderRadius: BorderRadius.circular(AppRadius.input),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    border: Border.all(
                      color: hasError ? AppColors.error : AppColors.border,
                      width: hasError ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.iconSurface,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Icon(
                          Icons.calendar_month_rounded,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          hasValue
                              ? (displayFormatter ?? formatIndonesianDate)(
                                  value,
                                )
                              : hint,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.body.copyWith(
                            color: hasValue
                                ? AppColors.textPrimary
                                : AppColors.textHint,
                            fontWeight:
                                hasValue ? FontWeight.w500 : FontWeight.w400,
                          ),
                        ),
                      ),
                      if (optional && hasValue && enabled)
                        InkWell(
                          onTap: () {
                            state.didChange('');
                            onChanged('');
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: const Padding(
                            padding: EdgeInsets.all(4),
                            child: Icon(
                              Icons.close_rounded,
                              size: 18,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasError && state.errorText != null) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  state.errorText!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Field pemilih opsi custom (untuk Kamar, Penghuni, atau daftar panjang)
/// yang membuka [showKosOptionSheet] saat diketuk.
class KosSelectFormField extends StatelessWidget {
  final String value;
  final String title;
  final String? subtitle;
  final String hint;
  final IconData leadingIcon;
  final List<KosOptionItem> options;
  final String emptyMessage;
  final bool enabled;
  final String? Function(String?)? validator;
  final ValueChanged<String> onChanged;

  const KosSelectFormField({
    super.key,
    required this.value,
    required this.title,
    this.subtitle,
    this.hint = 'Pilih data',
    required this.leadingIcon,
    required this.options,
    this.emptyMessage = 'Belum ada pilihan yang tersedia.',
    this.enabled = true,
    this.validator,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    KosOptionItem? selectedItem;
    for (final item in options) {
      if (item.value == value) {
        selectedItem = item;
        break;
      }
    }

    return FormField<String>(
      key: ValueKey('kos-select-$title-$value-${options.length}'),
      initialValue: selectedItem?.value ?? '',
      validator: validator,
      builder: (state) {
        final hasSelection = selectedItem != null;
        final hasError = state.hasError;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Material(
              color: enabled ? AppColors.surface : AppColors.surfaceMuted,
              borderRadius: BorderRadius.circular(AppRadius.input),
              child: InkWell(
                onTap: !enabled
                    ? null
                    : () async {
                        final picked = await showKosOptionSheet(
                          context: context,
                          title: title,
                          subtitle: subtitle,
                          options: options,
                          selectedValue: selectedItem?.value,
                          emptyMessage: emptyMessage,
                          headerIcon: leadingIcon,
                        );
                        if (picked == null || !state.mounted) return;
                        state.didChange(picked);
                        onChanged(picked);
                      },
                borderRadius: BorderRadius.circular(AppRadius.input),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppRadius.input),
                    border: Border.all(
                      color: hasError ? AppColors.error : AppColors.border,
                      width: hasError ? 1.5 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 32,
                        height: 32,
                        decoration: BoxDecoration(
                          color: AppColors.iconSurface,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: Icon(
                          leadingIcon,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              hasSelection ? selectedItem.label : hint,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.body.copyWith(
                                color: hasSelection
                                    ? AppColors.textPrimary
                                    : AppColors.textHint,
                                fontWeight: hasSelection
                                    ? FontWeight.w500
                                    : FontWeight.w400,
                              ),
                            ),
                            if (hasSelection &&
                                selectedItem.subtitle != null &&
                                selectedItem.subtitle!.isNotEmpty)
                              Text(
                                selectedItem.subtitle!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.micro.copyWith(
                                  color: AppColors.textMuted,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (hasError && state.errorText != null) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  state.errorText!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Pilihan pill/chip interaktif inline untuk opsi singkat (Status, Kategori,
/// Metode Pembayaran) sehingga tidak memakai dropdown popup bawaan sistem.
class KosChoiceGroupField extends StatelessWidget {
  static bool _isCheckLikeIcon(IconData? icon) {
    return icon == Icons.check_rounded ||
        icon == Icons.check_circle_rounded ||
        icon == Icons.check_circle_outline_rounded ||
        icon == Icons.task_alt_rounded ||
        icon == Icons.done_rounded ||
        icon == Icons.done_all_rounded;
  }

  final String value;
  final List<KosOptionItem> options;
  final bool enabled;
  final String? Function(String?)? validator;
  final ValueChanged<String> onChanged;

  const KosChoiceGroupField({
    super.key,
    required this.value,
    required this.options,
    this.enabled = true,
    this.validator,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return FormField<String>(
      key: ValueKey('kos-choice-$value-${options.length}'),
      initialValue: value,
      validator: validator,
      builder: (state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: options.map((item) {
                final isSelected = item.value == value;
                final showTrailingCheck =
                    isSelected && !_isCheckLikeIcon(item.icon);

                return Material(
                  color: isSelected ? AppColors.primary : AppColors.chipSurface,
                  borderRadius: BorderRadius.circular(AppRadius.chip),
                  child: InkWell(
                    onTap: !enabled
                        ? null
                        : () {
                            state.didChange(item.value);
                            onChanged(item.value);
                          },
                    borderRadius: BorderRadius.circular(AppRadius.chip),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(AppRadius.chip),
                        border: Border.all(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.border,
                          width: 1,
                        ),
                        boxShadow:
                            isSelected ? AppShadows.primaryButton : const [],
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (item.icon != null) ...[
                            Icon(
                              item.icon,
                              size: 16,
                              color: isSelected
                                  ? AppColors.surface
                                  : AppColors.primary,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            item.label,
                            style: AppTextStyles.caption.copyWith(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? AppColors.surface
                                  : AppColors.textCardTitle,
                            ),
                          ),
                          if (showTrailingCheck) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.check_rounded,
                              size: 15,
                              color: AppColors.surface,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
            if (state.hasError && state.errorText != null) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: Text(
                  state.errorText!,
                  style: AppTextStyles.caption.copyWith(
                    color: AppColors.error,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// Prefix `Rp` permanen untuk seluruh input nominal agar selalu tampil sejak awal
/// (baik saat field fokus maupun belum fokus) dan sejajar vertikal dengan teks input.
class KosCurrencyPrefix extends StatelessWidget {
  final bool enabled;

  const KosCurrencyPrefix({
    super.key,
    this.enabled = true,
  });

  static const BoxConstraints constraints = BoxConstraints(
    minWidth: 0,
    minHeight: 0,
  );

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 14, right: 8),
      child: Text(
        'Rp',
        style: AppTextStyles.body.copyWith(
          fontWeight: FontWeight.w600,
          color: enabled ? AppColors.textSecondary : AppColors.textMuted,
        ),
      ),
    );
  }
}

/// Filter chip / pill bersama dengan latar aktif `#006C46` dan tidak aktif
/// `#EDF3EA` agar konsisten dan jelas terlihat di atas motif background.
class KosFilterPill extends StatelessWidget {
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final double? height;
  final EdgeInsetsGeometry padding;
  final double fontSize;

  const KosFilterPill({
    super.key,
    required this.label,
    required this.isActive,
    required this.onTap,
    this.height,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    this.fontSize = 13,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOut,
      height: height,
      decoration: BoxDecoration(
        color: isActive ? AppColors.primaryAccent : AppColors.chipSurface,
        borderRadius: BorderRadius.circular(AppRadius.filterPill),
        boxShadow: isActive ? AppShadows.roomCard : const [],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(AppRadius.filterPill),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(AppRadius.filterPill),
          child: height != null
              ? Center(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.button.copyWith(
                      fontSize: fontSize,
                      color: isActive
                          ? AppColors.surface
                          : AppColors.textFilterInactive,
                    ),
                  ),
                )
              : Padding(
                  padding: padding,
                  child: Text(
                    label,
                    style: AppTextStyles.button.copyWith(
                      fontSize: fontSize,
                      color: isActive
                          ? AppColors.surface
                          : AppColors.textFilterInactive,
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}
