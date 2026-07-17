import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../dtos/chat_dtos.dart';

class ChatRemoteDs {
  ChatRemoteDs(this._dio);
  final Dio _dio;

  static String get _participantsPopulate => jsonEncode([
        {
          'path': 'participants',
          'select': 'name email avatar fileUrl image',
        },
      ]);

  /// List + room header: participants with display fields.
  static Q listQuery() {
    return Q()
        .sort('-updatedAt')
        .limit(50)
        .populate(_participantsPopulate);
  }

  Future<Paginated<ChatDto>> list({Q? query}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.chatBase,
      queryParameters: query?.build(),
    );
    return Paginated.fromApiEnvelope<ChatDto>(res.data, ChatDto.fromJson);
  }

  Future<ChatDto> openWith(String otherUserId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.chatBase,
      data: {'with': otherUserId},
    );
    return ChatDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<ChatDto> getOne(String id) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.chatById(id),
      queryParameters: {'populate': _participantsPopulate},
    );
    return ChatDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<Paginated<ChatMessageDto>> messages(String chatId, {Q? query}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.chatById(chatId),
      queryParameters: query?.build(),
    );
    final data = res.data?['data'];
    if (data is Map<String, dynamic> && data['messages'] is List) {
      final list = (data['messages'] as List)
          .whereType<Map<String, dynamic>>()
          .map(ChatMessageDto.fromJson)
          .toList();
      return Paginated(items: list, total: list.length, page: 1, limit: list.length);
    }
    return Paginated.fromJson<ChatMessageDto>(
      data,
      ChatMessageDto.fromJson,
    );
  }

  Future<ChatMessageDto> sendMessage({
    required String chatId,
    required String text,
    List<String> attachments = const [],
  }) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.chatMessage(chatId),
      data: {'text': text, 'attachments': attachments},
    );
    final data = (res.data?['data'] as Map?)?.cast<String, dynamic>();
    if (data == null) {
      throw StateError('sendMessage: missing data');
    }
    final msgs = data['messages'];
    if (msgs is List && msgs.isNotEmpty) {
      final last = msgs.last;
      if (last is Map<String, dynamic>) {
        return ChatMessageDto.fromJson(last);
      }
    }
    return ChatMessageDto.fromJson(data);
  }

  Future<void> delete(String chatId) async {
    await _dio.delete<dynamic>(ApiPaths.chatById(chatId));
  }
}
