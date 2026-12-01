// lib/core/controllers/feature_controller.dart

import '../models/app_record.dart';
import 'app_controller.dart';

class FeatureController {
  final RecordKind kind;

  const FeatureController(this.kind);

  AppController get store => AppController.instance;

  List<AppRecord> get items => store.items(kind);

  AppRecord? find(String id) => store.find(kind, id);

  Future<void> save(Map<String, dynamic> data, {String? id}) =>
      store.save(kind, data, id: id);

  Future<void> delete(String id) => store.delete(kind, id);
}
