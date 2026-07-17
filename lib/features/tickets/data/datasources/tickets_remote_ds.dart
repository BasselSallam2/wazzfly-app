import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../dtos/ticket_dtos.dart';

class TicketsRemoteDs {
  TicketsRemoteDs(this._dio);
  final Dio _dio;

  Future<Paginated<TicketDto>> list({Q? query}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.ticketBase,
      queryParameters: query?.build(),
    );
    return Paginated.fromApiEnvelope<TicketDto>(res.data, TicketDto.fromJson);
  }

  Future<TicketDto> getOne(String id) async {
    final res =
        await _dio.get<Map<String, dynamic>>(ApiPaths.ticketById(id));
    return TicketDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<TicketDto> create(CreateTicketRequest body) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.ticketBase,
      data: body.toJson(),
    );
    return TicketDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<void> addMessage({
    required String ticketId,
    required String text,
    List<String> attachments = const [],
  }) async {
    await _dio.post<dynamic>(
      ApiPaths.ticketAddMessage,
      data: {
        'ticketId': ticketId,
        'text': text,
        'attachments': attachments,
      },
    );
  }

  Future<void> delete(String id) async {
    await _dio.delete<dynamic>(ApiPaths.ticketById(id));
  }
}
