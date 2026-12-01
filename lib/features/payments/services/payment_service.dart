// lib/features/payments/services/payment_service.dart

import '../../../core/models/app_record.dart';
import '../../../core/network/record_service.dart';

class PaymentService extends RecordService {
  PaymentService() : super('payments.php', RecordKind.payment);
}