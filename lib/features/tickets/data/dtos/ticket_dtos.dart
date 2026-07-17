import '../../../../core/util/mongo_id.dart';

class TicketMessageDto {
  TicketMessageDto({
    required this.id,
    required this.text,
    required this.createdAt,
    this.senderId,
    this.senderName,
    this.attachments = const [],
  });

  final String id;
  final String text;
  final String createdAt;
  final String? senderId;
  final String? senderName;
  final List<String> attachments;

  factory TicketMessageDto.fromJson(Map<String, dynamic> j) {
    final s = j['sender'];
    String? sId;
    String? sName;
    if (s is Map) {
      sId = (s['_id'] ?? s['id'])?.toString();
      sName = s['name']?.toString();
    } else if (s is String) {
      sId = s;
    }
    return TicketMessageDto(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      text: (j['text'] ?? j['message'] ?? '').toString(),
      createdAt: (j['createdAt'] ?? '').toString(),
      senderId: sId,
      senderName: sName,
      attachments: ((j['attachments'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
    );
  }
}

class TicketDto {
  TicketDto({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    required this.status,
    required this.createdAt,
    this.project,
    this.attachments = const [],
    this.messages = const [],
  });

  /// `refund` | `scam`
  final String type;

  /// `pending` | `closed` | `open`
  final String status;
  final String id;
  final String title;
  final String description;
  final String createdAt;
  final Map<String, dynamic>? project;
  final List<String> attachments;
  final List<TicketMessageDto> messages;

  factory TicketDto.fromJson(Map<String, dynamic> j) {
    final p = j['project'];
    return TicketDto(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      type: (j['type'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      status: (j['status'] ?? 'pending').toString(),
      createdAt: (j['createdAt'] ?? '').toString(),
      project: p is Map<String, dynamic> ? p : null,
      attachments: ((j['attachments'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      messages: ((j['messages'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(TicketMessageDto.fromJson)
          .toList(),
    );
  }
}

class CreateTicketRequest {
  CreateTicketRequest({
    required this.type,
    required this.title,
    required this.description,
    this.project,
    this.attachments = const [],
  });

  final String type;
  final String title;
  final String description;
  final String? project;
  final List<String> attachments;

  Map<String, dynamic> toJson() => {
        'type': type,
        'title': title,
        'description': description,
        if (project != null && isValidMongoObjectId(project)) 'project': project,
        'attachments': attachments,
      };
}
