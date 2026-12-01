// lib/features/expenses/services/expense_service.dart

import '../../../core/models/app_record.dart';
import '../../../core/network/record_service.dart';

class ExpenseService extends RecordService {
  ExpenseService() : super('expenses.php', RecordKind.expense);
}
