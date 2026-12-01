// lib/features/complaints/services/complaint_service.dart

import '../../../core/models/app_record.dart';
import '../../../core/network/record_service.dart';

class ComplaintService extends RecordService {
  ComplaintService() : super('complaints.php', RecordKind.complaint);
}