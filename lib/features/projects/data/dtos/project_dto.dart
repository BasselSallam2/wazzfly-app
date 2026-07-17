/// Project + Milestone DTOs aligned with `postman-collection.json`.
/// Field names (incl. `Budget`, `deposite`, `delevired`) mirror backend casing.
library;

class MilestoneDto {
  MilestoneDto({
    required this.id,
    required this.title,
    this.description,
    required this.amount,
    required this.deadline,
    required this.status,
    this.deliveryFile,
    this.rejectReason,
    this.deliveredAt,
    this.approvedAt,
  });

  final String id;
  final String title;
  final String? description;
  final num amount;
  final String deadline;
  final String status; // pending | delevired | approved | rejected
  final String? deliveryFile;
  final String? rejectReason;
  final String? deliveredAt;
  final String? approvedAt;

  factory MilestoneDto.fromJson(Map<String, dynamic> j) => MilestoneDto(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        description: j['description'] as String?,
        amount: (j['amount'] as num?) ?? 0,
        deadline: (j['deadline'] ?? '').toString(),
        status: (j['status'] ?? 'pending').toString(),
        deliveryFile: _deliveryFileFromJson(j),
        rejectReason: j['rejectReason'] as String? ?? j['reason'] as String?,
        deliveredAt: j['deliveredAt'] as String?,
        approvedAt: j['approvedAt'] as String?,
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'title': title,
        if (description != null) 'description': description,
        'amount': amount,
        'deadline': deadline,
        'status': status,
        if (deliveryFile != null) 'file': deliveryFile,
        if (rejectReason != null) 'rejectReason': rejectReason,
      };

  /// Backend stores deliverables on `milestones[].files` (array of URL or key).
  static String? _deliveryFileFromJson(Map<String, dynamic> j) {
    final direct = j['file'] as String? ?? j['deliveryFile'] as String?;
    if (direct != null && direct.isNotEmpty) return direct;
    final files = j['files'];
    if (files is List) {
      for (final f in files) {
        if (f is String && f.isNotEmpty) return f;
      }
    }
    return null;
  }
}

class ProjectDto {
  ProjectDto({
    required this.id,
    required this.title,
    required this.description,
    required this.budget,
    required this.deposite,
    required this.deadline,
    required this.projectType,
    required this.status,
    required this.milestones,
    this.client,
    this.freelancer,
    this.createdAt,
    this.updatedAt,
    this.rejectReason,
  });

  final String id;
  final String title;
  final String description;
  final num budget;
  final num deposite;
  final String deadline;
  final String projectType; // fixed | hourly
  final String status; // open | pending | in-progress | completed | cancelled | rejected
  final List<MilestoneDto> milestones;
  final Map<String, dynamic>? client;
  final Map<String, dynamic>? freelancer;
  final String? createdAt;
  final String? updatedAt;
  final String? rejectReason;

  String? get clientId =>
      client?['_id']?.toString() ?? client?['id']?.toString();
  String? get clientName => client?['name']?.toString();

  String? get freelancerId =>
      freelancer?['_id']?.toString() ?? freelancer?['id']?.toString();
  String? get freelancerName => freelancer?['name']?.toString();

  /// Image key or URL for [userImageUrlFromValue] (populated user fields).
  String? get clientAvatarValue {
    final c = client;
    if (c == null) return null;
    final v = c['image'] ?? c['avatar'] ?? c['fileUrl'];
    return v?.toString();
  }

  String? get freelancerAvatarValue {
    final f = freelancer;
    if (f == null) return null;
    final v = f['image'] ?? f['avatar'] ?? f['fileUrl'];
    return v?.toString();
  }

  num get totalMilestones =>
      milestones.fold<num>(0, (s, m) => s + m.amount);

  factory ProjectDto.fromJson(Map<String, dynamic> j) {
    final clientRaw = j['client'];
    final flRaw = j['freelancer'];
    return ProjectDto(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      title: (j['title'] ?? '').toString(),
      description: (j['description'] ?? '').toString(),
      budget: (j['Budget'] as num?) ?? (j['budget'] as num?) ?? 0,
      deposite: (j['deposite'] as num?) ?? (j['deposit'] as num?) ?? 0,
      deadline: (j['deadline'] ?? '').toString(),
      projectType: (j['projectType'] ?? 'fixed').toString(),
      status: (j['status'] ?? 'open').toString(),
      milestones: ((j['milestones'] as List?) ?? const [])
          .whereType<Map<String, dynamic>>()
          .map(MilestoneDto.fromJson)
          .toList(),
      client: clientRaw is Map<String, dynamic>
          ? clientRaw
          : (clientRaw is String ? {'_id': clientRaw} : null),
      freelancer: flRaw is Map<String, dynamic>
          ? flRaw
          : (flRaw is String ? {'_id': flRaw} : null),
      createdAt: j['createdAt'] as String?,
      updatedAt: j['updatedAt'] as String?,
      rejectReason: j['rejectReason'] as String?,
    );
  }
}
