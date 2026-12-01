// lib/features/rooms/services/room_service.dart

import '../../../core/models/app_record.dart';
import '../../../core/network/record_service.dart';

class RoomService extends RecordService {
  RoomService() : super('rooms.php', RecordKind.room);
}