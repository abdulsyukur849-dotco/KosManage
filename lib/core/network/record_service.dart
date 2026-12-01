// lib/core/network/record_service.dart

import '../constants/api_constants.dart';
import '../models/app_record.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'api_mapper.dart';

class RecordService {
  final String endpoint;
  final RecordKind kind;

  String? lastSyncWarning;

  RecordService(this.endpoint, this.kind);

  Future<List<AppRecord>> fetchAll() async {
    final response = await ApiClient.instance.request(
      'GET',
      endpoint,
      query: {
        'owner_id': ApiConstants.ownerId.toString(),
      },
    );

    final data = response['data'];

    if (data is! List) {
      throw const ApiException(
        'Respons daftar API tidak memiliki array data.',
      );
    }

    return data.map((item) {
      if (item is! Map) {
        throw const ApiException(
          'Format item pada respons API tidak valid.',
        );
      }

      return ApiMapper.fromApi(
        kind,
        Map<String, dynamic>.from(item),
      );
    }).toList();
  }

  Future<AppRecord> save(
      Map<String, dynamic> data, {
        String? id,
      }) async {
    lastSyncWarning = null;

    final payload = ApiMapper.toApi(
      kind,
      data,
      ApiConstants.ownerId,
    );

    final response = await ApiClient.instance.request(
      id == null ? 'POST' : 'PUT',
      endpoint,
      query: id == null ? null : {'id': id},
      body: payload,
    );

    String savedId;

    if (id != null) {
      savedId = id;
    } else {
      final responseData = response['data'];

      if (responseData is! Map || responseData['id'] == null) {
        throw const ApiException(
          'Server melaporkan penyimpanan berhasil, '
              'tetapi ID data baru tidak tersedia. '
              'Muat ulang daftar sebelum menyimpan lagi.',
        );
      }

      savedId = ApiMapper.positiveId(
        responseData['id'],
        'id',
      ).toString();
    }

    // Respons PUT backend hanya berisi success dan message.
    // Ambil ulang data setelah POST maupun PUT.
    try {
      final records = await fetchAll();

      for (final record in records) {
        if (record.id == savedId) {
          return record;
        }
      }

      throw const ApiException(
        'Data tersimpan tidak ditemukan saat pemuatan ulang.',
      );
    } catch (exception) {
      // Mutasi sudah berhasil. Berikan peringatan sinkronisasi
      // agar pengguna tidak mengulangi POST dan membuat duplikasi.
      lastSyncWarning =
      'Data sudah tersimpan, tetapi sinkronisasi belum berhasil: '
          '$exception';

      return AppRecord(
        id: savedId,
        data: Map<String, dynamic>.from(data),
      );
    }
  }

  Future<void> delete(String id) async {
    await ApiClient.instance.request(
      'DELETE',
      endpoint,
      query: {
        'id': id,
        'owner_id': ApiConstants.ownerId.toString(),
      },
    );
  }
}