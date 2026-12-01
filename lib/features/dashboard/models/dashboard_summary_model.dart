import '../../complaints/models/complaint_model.dart';
import '../../expenses/models/expense_model.dart';
import '../../payments/models/payment_model.dart';
import '../../rooms/models/room_model.dart';
import '../../tenants/models/tenant_model.dart';

enum DashboardActivityType {
  paymentReceived,
  complaint,
}

/// Item pada bagian "Aktivitas Terbaru" di Dashboard Figma.
class DashboardActivityItem {
  final DashboardActivityType type;
  final String title;
  final String? roomNumber;
  final double? amount;
  final bool isNewBadge;
  final DateTime? timestamp;

  const DashboardActivityItem({
    required this.type,
    required this.title,
    this.roomNumber,
    this.amount,
    this.isNewBadge = false,
    this.timestamp,
  });
}

/// Model agregasi ringkasan Dashboard untuk periode bulan terpilih.
///
/// Karena backend `C:\laragon\www\kosmanage_api` belum menyediakan endpoint
/// khusus `/api/dashboard.php`, ringkasan Dashboard dihitung langsung dari
/// gabungan respons `rooms.php`, `tenants.php`, `payments.php`, `expenses.php`,
/// dan `complaints.php`.
class DashboardSummaryModel {
  final DateTime period;
  final double totalIncome;
  final double totalExpense;
  final int totalRooms;
  final int occupiedRooms;
  final int emptyRooms;
  final int maintenanceRooms;
  final int activeTenantsCount;
  final List<PaymentModel> unpaidPayments;
  final List<DashboardActivityItem> recentActivities;

  const DashboardSummaryModel({
    required this.period,
    required this.totalIncome,
    required this.totalExpense,
    required this.totalRooms,
    required this.occupiedRooms,
    required this.emptyRooms,
    required this.maintenanceRooms,
    required this.activeTenantsCount,
    required this.unpaidPayments,
    required this.recentActivities,
  });

  double get netBalance => totalIncome - totalExpense;

  double get occupancyRate =>
      totalRooms == 0 ? 0.0 : occupiedRooms / totalRooms;

  int get occupancyPercent => (occupancyRate * 100).round();

  int get unpaidCount => unpaidPayments.length;

  static bool _isSameMonth(DateTime? date, DateTime period) {
    return date != null &&
        date.year == period.year &&
        date.month == period.month;
  }

  factory DashboardSummaryModel.fromRecords({
    required List<RoomModel> rooms,
    required List<TenantModel> tenants,
    required List<PaymentModel> payments,
    required List<ExpenseModel> expenses,
    required List<ComplaintModel> complaints,
    DateTime? period,
  }) {
    final targetPeriod = period ?? DateTime.now();

    final occupied = rooms.where((r) => r.status == RoomStatus.terisi).length;
    final empty = rooms.where((r) => r.status == RoomStatus.kosong).length;
    final maintenance =
        rooms.where((r) => r.status == RoomStatus.perbaikan).length;

    final activeTenants = tenants.where((t) => t.isActive).toList();
    final tenantById = {for (final t in tenants) t.id: t};

    final income = payments
        .where((p) =>
            p.isPaid &&
            _isSameMonth(p.paidAtDate ?? p.billingMonthDate, targetPeriod))
        .fold<double>(0.0, (sum, p) => sum + p.amount);

    final expense = expenses
        .where((e) => _isSameMonth(e.expenseDateTime, targetPeriod))
        .fold<double>(0.0, (sum, e) => sum + e.amount);

    final unpaid = payments
        .where((p) => p.effectiveStatus() != PaymentStatus.lunas)
        .toList();

    final activities = <DashboardActivityItem>[
      ...payments.where((p) => p.isPaid).map(
            (p) => DashboardActivityItem(
              type: DashboardActivityType.paymentReceived,
              title: 'Pembayaran diterima · Kamar ${p.roomNumber}',
              roomNumber: p.roomNumber,
              amount: p.amount,
              timestamp: p.paidAtDate ?? p.createdAtDate,
            ),
          ),
      ...complaints.map((c) {
        final roomNumber = tenantById[c.tenantId]?.roomNumber;
        final suffix =
            roomNumber != null && roomNumber.isNotEmpty ? ' · Kamar $roomNumber' : '';
        return DashboardActivityItem(
          type: DashboardActivityType.complaint,
          title: '${c.title}$suffix',
          roomNumber: roomNumber,
          isNewBadge: c.isNew,
          timestamp: c.createdAtDate,
        );
      }),
    ]..sort((a, b) {
        final timeA = a.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        final timeB = b.timestamp ?? DateTime.fromMillisecondsSinceEpoch(0);
        return timeB.compareTo(timeA);
      });

    return DashboardSummaryModel(
      period: DateTime(targetPeriod.year, targetPeriod.month, 1),
      totalIncome: income,
      totalExpense: expense,
      totalRooms: rooms.length,
      occupiedRooms: occupied,
      emptyRooms: empty,
      maintenanceRooms: maintenance,
      activeTenantsCount: activeTenants.length,
      unpaidPayments: unpaid,
      recentActivities: activities,
    );
  }
}
