/// Chat / Message DTOs aligned with `postman-collection.json`.
library;

class ChatMessageDto {
  ChatMessageDto({
    required this.id,
    required this.text,
    required this.createdAt,
    this.senderId,
    this.senderName,
    this.attachments = const [],
    this.seenBy = const [],
    this.pending = false,
    this.failed = false,
  });

  final String id;
  final String text;
  final String createdAt;
  final String? senderId;
  final String? senderName;
  final List<String> attachments;
  final List<String> seenBy;

  /// Optimistic flags (not from server).
  final bool pending;
  final bool failed;

  factory ChatMessageDto.fromJson(Map<String, dynamic> j) {
    final sender = j['sender'] ?? j['from'];
    String? sId;
    String? sName;
    if (sender is Map) {
      sId = (sender['_id'] ?? sender['id'])?.toString();
      sName = sender['name']?.toString();
    } else if (sender is String) {
      sId = sender;
    }
    return ChatMessageDto(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      text: (j['text'] ?? j['message'] ?? '').toString(),
      createdAt: (j['createdAt'] ?? '').toString(),
      senderId: sId,
      senderName: sName,
      attachments: ((j['attachments'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      seenBy: ((j['seenBy'] as List?) ?? const [])
          .map((e) => e is Map ? (e['_id'] ?? e['id']).toString() : e.toString())
          .toList(),
    );
  }

  ChatMessageDto copyWith({
    String? id,
    String? text,
    String? createdAt,
    String? senderId,
    String? senderName,
    List<String>? attachments,
    List<String>? seenBy,
    bool? pending,
    bool? failed,
  }) =>
      ChatMessageDto(
        id: id ?? this.id,
        text: text ?? this.text,
        createdAt: createdAt ?? this.createdAt,
        senderId: senderId ?? this.senderId,
        senderName: senderName ?? this.senderName,
        attachments: attachments ?? this.attachments,
        seenBy: seenBy ?? this.seenBy,
        pending: pending ?? this.pending,
        failed: failed ?? this.failed,
      );
}

class ChatDto {
  ChatDto({
    required this.id,
    required this.participants,
    this.lastMessage,
    this.unreadCount = 0,
    this.updatedAt,
  });

  final String id;
  final List<Map<String, dynamic>> participants;
  final ChatMessageDto? lastMessage;
  final int unreadCount;
  final String? updatedAt;

  Map<String, dynamic>? otherParticipant(String myId) {
    for (final p in participants) {
      final pid = (p['_id'] ?? p['id'])?.toString();
      if (pid != null && pid != myId) return p;
    }
    return participants.isNotEmpty ? participants.first : null;
  }

  factory ChatDto.fromJson(Map<String, dynamic> j) {
    final parts = <Map<String, dynamic>>[];
    final raw = j['participants'] ?? j['members'] ?? j['users'] ?? const <dynamic>[];
    if (raw is List) {
      for (final p in raw) {
        if (p is Map<String, dynamic>) {
          parts.add(p);
        } else if (p is String) {
          parts.add({'_id': p});
        }
      }
    }

    ChatMessageDto? lastFromMessages;
    final msgList = j['messages'];
    if (msgList is List && msgList.isNotEmpty) {
      final m = msgList.last;
      if (m is Map<String, dynamic>) {
        lastFromMessages = ChatMessageDto.fromJson(m);
      }
    }

    final lastRaw = j['lastMessage'];
    final lastMessage = lastRaw is Map<String, dynamic>
        ? ChatMessageDto.fromJson(lastRaw)
        : lastFromMessages;

    return ChatDto(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      participants: parts,
      lastMessage: lastMessage,
      unreadCount: (j['unreadCount'] as num?)?.toInt() ?? 0,
      updatedAt: j['updatedAt'] as String?,
    );
  }
}
