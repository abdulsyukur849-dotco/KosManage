// lib/features/tenants/services/tenant_service.dart

import '../../../core/models/app_record.dart';
import '../../../core/network/record_service.dart';

class TenantService extends RecordService {
  TenantService() : super('tenants.php', RecordKind.tenant);
}