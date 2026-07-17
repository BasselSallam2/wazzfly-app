import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../dtos/notification_dto.dart';

class NotificationsRemoteDs {
  NotificationsRemoteDs(this._dio);
  final Dio _dio;

  Future<Paginated<NotificationDto>> list({Q? query}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.notificationBase,
      queryParameters: query?.build(),
    );
    return Paginated.fromApiEnvelope<NotificationDto>(
      res.data,
      NotificationDto.fromJson,
    );
  }

  Future<NotificationDto> getOne(String id) async {
    final res = await _dio
        .get<Map<String, dynamic>>(ApiPaths.notificationById(id));
    return NotificationDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<void> markRead(String id) async {
    await _dio.post<dynamic>(ApiPaths.notificationRead(id));
  }

  Future<void> markAllRead() async {
    await _dio.post<dynamic>(ApiPaths.notificationMarkAllRead);
  }

  Future<void> delete(String id) async {
    await _dio.delete<dynamic>(ApiPaths.notificationById(id));
  }
}
