import 'package:get/get.dart';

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

/// Controller halaman `Keuangan` berbasis GetX yang menyinkronkan data
/// pemasukan (`payments.php`) dan pengeluaran (`expenses.php`) secara real-time
/// melalui [AppController].
class FinanceController extends GetxController {
  final AppController _store;

  final Rx<DateTime> selectedPeriodRx;
  final RxBool hasLoadedOnceRx = false.obs;

  Worker? _loadingWorker;

  FinanceController({AppController? store})
      : _store = store ?? AppController.instance,
        selectedPeriodRx =
            DateTime(DateTime.now().year, DateTime.now().month, 1).obs;

  @override
  void onInit() {
    super.onInit();
    _loadingWorker = ever<bool>(_store.isLoading, (loading) {
      if (!loading) {
        hasLoadedOnceRx.value = true;
      }
    });
  }

  @override
  void onClose() {
    _loadingWorker?.dispose();
    super.onClose();
  }

  DateTime get selectedPeriod => selectedPeriodRx.value;
  bool get isLoading => _store.loading;
  String? get error => _store.error;

  bool get showSkeleton =>
      _store.loading &&
      !hasLoadedOnceRx.value &&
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

  double get totalIncome => incomeFor(selectedPeriod);
  double get totalExpense => expenseFor(selectedPeriod);
  double get netBalance => totalIncome - totalExpense;

  int get paidCountThisMonth => payments
      .where((p) =>
          p.isPaid &&
          _isSameMonth(p.paidAtDate ?? p.billingMonthDate, selectedPeriod))
      .length;

  int get unpaidCountTotal => payments
      .where((p) => p.effectiveStatus() != PaymentStatus.lunas)
      .length;

  double get unpaidAmountTotal => payments
      .where((p) => p.effectiveStatus() != PaymentStatus.lunas)
      .fold<double>(0.0, (sum, p) => sum + p.amount);

  int get expenseCountThisMonth => expenses
      .where((e) => _isSameMonth(e.expenseDateTime, selectedPeriod))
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

    final period = selectedPeriod;
    return List.generate(6, (index) {
      final offset = 5 - index;
      final date = DateTime(period.year, period.month - offset, 1);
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
      selectedPeriod,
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
    if (selectedPeriodRx.value == normalized) return;
    selectedPeriodRx.value = normalized;
  }

  Future<void> loadIfEmpty() async {
    if (payments.isNotEmpty || expenses.isNotEmpty) {
      hasLoadedOnceRx.value = true;
      return;
    }
    await refreshData();
  }

  Future<void> refreshData() async {
    await _store.load();
    hasLoadedOnceRx.value = true;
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
}
