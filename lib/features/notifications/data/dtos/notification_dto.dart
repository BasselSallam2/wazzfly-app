class NotificationDto {
  NotificationDto({
    required this.id,
    required this.title,
    required this.body,
    required this.read,
    required this.createdAt,
    this.type,
    this.linkRef,
    this.linkType,
  });

  final String id;
  final String title;
  final String body;
  final bool read;
  final String createdAt;
  final String? type;
  final String? linkRef;
  final String? linkType;

  factory NotificationDto.fromJson(Map<String, dynamic> j) {
    return NotificationDto(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      body: (j['body'] ?? j['message'] ?? j['description'] ?? '').toString(),
      read: j['read'] == true || j['isRead'] == true,
      createdAt: (j['createdAt'] ?? '').toString(),
      type: j['type']?.toString(),
      linkRef: (j['linkRef'] ?? j['refId'] ?? j['link'])?.toString(),
      linkType: (j['linkType'] ?? j['refType'])?.toString(),
    );
  }

  NotificationDto copyWith({bool? read}) => NotificationDto(
        id: id,
        title: title,
        body: body,
        read: read ?? this.read,
        createdAt: createdAt,
        type: type,
        linkRef: linkRef,
        linkType: linkType,
      );
}
