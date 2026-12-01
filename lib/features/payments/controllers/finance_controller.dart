import 'package:flutter/foundation.dart';

import '../../../core/controllers/app_controller.dart';
import '../../../core/models/app_record.dart';
import '../../complaints/models/complaint_model.dart';
import '../../expenses/models/expense_model.dart';
import '../models/payment_model.dart';

/// Data satu bulan pada grafik batang "Tren Keuangan".
class MonthlyFinanceTrend {
  final DateTime period;
  final String shortMonth;
  final double income;
  final double expense;

  const MonthlyFinanceTrend({
    required this.period,
    required this.shortMonth,
    required this.income,
    required this.expense,
  });
}

/// Controller halaman `Keuangan` yang menyinkronkan data pemasukan (`payments.php`)
/// dan pengeluaran (`expenses.php`) secara real-time melalui [AppController].
class FinanceController extends ChangeNotifier {
  final AppController _store;

  DateTime _selectedPeriod;
  bool _hasLoadedOnce = false;

  FinanceController({AppController? store})
      : _store = store ?? AppController.instance,
        _selectedPeriod = DateTime(DateTime.now().year, DateTime.now().month, 1) {
    _store.addListener(_onStoreChanged);
  }

  DateTime get selectedPeriod => _selectedPeriod;
  bool get isLoading => _store.loading;
  String? get error => _store.error;

  bool get showSkeleton =>
      _store.loading &&
      !_hasLoadedOnce &&
      payments.isEmpty &&
      expenses.isEmpty;

  List<PaymentModel> get payments => _store
      .items(RecordKind.payment)
      .map((r) => PaymentModel.fromJson(_toMap(r)))
      .toList();

  List<ExpenseModel> get expenses => _store
      .items(RecordKind.expense)
      .map((r) => ExpenseModel.fromJson(_toMap(r)))
      .toList();

  int get notificationCount {
    final unpaid = payments
        .where((p) => p.effectiveStatus() != PaymentStatus.lunas)
        .length;
    final pendingComplaints = _store
        .items(RecordKind.complaint)
        .map((r) => ComplaintModel.fromJson(_toMap(r)))
        .where((c) => c.isNew)
        .length;
    return unpaid + pendingComplaints;
  }

  double incomeFor(DateTime period) {
    return payments
        .where((p) =>
            p.isPaid &&
            _isSameMonth(p.paidAtDate ?? p.billingMonthDate, period))
        .fold<double>(0.0, (sum, p) => sum + p.amount);
  }

  double expenseFor(DateTime period) {
    return expenses
        .where((e) => _isSameMonth(e.expenseDateTime, period))
        .fold<double>(0.0, (sum, e) => sum + e.amount);
  }

  double get totalIncome => incomeFor(_selectedPeriod);
  double get totalExpense => expenseFor(_selectedPeriod);
  double get netBalance => totalIncome - totalExpense;

  int get paidCountThisMonth => payments
      .where((p) =>
          p.isPaid &&
          _isSameMonth(p.paidAtDate ?? p.billingMonthDate, _selectedPeriod))
      .length;

  int get unpaidCountTotal => payments
      .where((p) => p.effectiveStatus() != PaymentStatus.lunas)
      .length;

  int get expenseCountThisMonth => expenses
      .where((e) => _isSameMonth(e.expenseDateTime, _selectedPeriod))
      .length;

  /// Tren 6 bulan berakhir pada [selectedPeriod] (terurut kronologis).
  List<MonthlyFinanceTrend> get sixMonthTrend {
    const shortMonths = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'Mei',
      'Jun',
      'Jul',
      'Agt',
      'Sep',
      'Okt',
      'Nov',
      'Des',
    ];

    return List.generate(6, (index) {
      final offset = 5 - index;
      final date = DateTime(_selectedPeriod.year, _selectedPeriod.month - offset, 1);
      return MonthlyFinanceTrend(
        period: date,
        shortMonth: shortMonths[date.month - 1],
        income: incomeFor(date),
        expense: expenseFor(date),
      );
    });
  }

  List<DateTime> get availablePeriods {
    final now = DateTime.now();
    final set = <DateTime>{
      for (var i = 0; i < 6; i++) DateTime(now.year, now.month - i, 1),
      _selectedPeriod,
    };

    for (final p in payments) {
      final date = p.paidAtDate ?? p.billingMonthDate;
      if (date != null) set.add(DateTime(date.year, date.month, 1));
    }
    for (final e in expenses) {
      final date = e.expenseDateTime;
      if (date != null) set.add(DateTime(date.year, date.month, 1));
    }

    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  void selectPeriod(DateTime period) {
    final normalized = DateTime(period.year, period.month, 1);
    if (_selectedPeriod == normalized) return;
    _selectedPeriod = normalized;
    notifyListeners();
  }

  Future<void> loadIfEmpty() async {
    if (payments.isNotEmpty || expenses.isNotEmpty) {
      _hasLoadedOnce = true;
      return;
    }
    await refresh();
  }

  Future<void> refresh() async {
    await _store.load();
    _hasLoadedOnce = true;
    notifyListeners();
  }

  bool _isSameMonth(DateTime? date, DateTime period) {
    return date != null &&
        date.year == period.year &&
        date.month == period.month;
  }

  Map<String, dynamic> _toMap(AppRecord record) {
    return {
      'id': record.id,
      ...record.data,
    };
  }

  void _onStoreChanged() {
    if (!_store.loading) {
      _hasLoadedOnce = true;
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _store.removeListener(_onStoreChanged);
    super.dispose();
  }
}
