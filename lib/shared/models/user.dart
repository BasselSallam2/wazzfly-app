/// User model. Backend returns `{ _id, name, email, type, ... }`.
/// `type` ∈ {`client`, `freelancer`, `admin`}.
class UserDto {
  UserDto({
    required this.id,
    required this.name,
    required this.email,
    required this.type,
    this.phoneNumber,
    this.dateOfBirth,
    this.image,
    this.bio,
    this.balance,
    this.connects,
    this.skills,
    this.certificates,
    this.isOrganization,
    this.organizationName,
    this.organizationAddress,
    this.organizationMail,
    this.createdAt,
    this.completedProjects,
    this.rating,
    this.ratingCount,
  });

  final String id;
  final String name;
  final String email;
  final String type; // client | freelancer | admin
  final String? phoneNumber;
  final String? dateOfBirth;
  final String? image;
  final String? bio;
  final num? balance;
  /// Client-only: list of related user id refs (`connects` in MongoDB is `ObjectId[]`).
  final List<String>? connects;
  final List<String>? skills;
  final List<Map<String, dynamic>>? certificates;
  final bool? isOrganization;
  final String? organizationName;
  final String? organizationAddress;
  final String? organizationMail;
  final String? createdAt;
  final num? completedProjects;
  final num? rating;
  final num? ratingCount;

  bool get isClient => type == 'client';
  bool get isFreelancer => type == 'freelancer';
  bool get isAdmin => type == 'admin';

  factory UserDto.fromJson(Map<String, dynamic> j) => UserDto(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        name: (j['name'] ?? '').toString(),
        email: (j['email'] ?? '').toString(),
        type: (j['type'] ?? 'client').toString(),
        phoneNumber: j['phoneNumber'] as String?,
        dateOfBirth: j['dateOfBirth'] as String?,
        image: (j['image'] ?? j['avatar'])?.toString(),
        bio: j['bio'] as String?,
        balance: _asNum(j['balance'] ?? j['wallet']),
        connects: _parseObjectIdList(j['connects']),
        skills: (j['skills'] as List?)?.map((e) => e.toString()).toList(),
        certificates: (j['certificates'] as List?)?.map((e) {
          if (e is Map<String, dynamic>) {
            return e;
          }
          if (e is Map) {
            return e.map((k, v) => MapEntry(k.toString(), v));
          }
          return <String, dynamic>{};
        }).where((m) => m.isNotEmpty).toList(),
        isOrganization: j['isOrganization'] as bool?,
        organizationName: j['organizationName'] as String?,
        organizationAddress:
            (j['organizationAddress'] ?? j['organizationaddress']) as String?,
        organizationMail: j['organizationMail'] as String?,
        createdAt: j['createdAt'] as String?,
        completedProjects: _completedProjectsCount(j),
        rating: _asNum(j['rating']),
        ratingCount: _asNum(j['ratingCount']),
      );

  Map<String, dynamic> toJson() => {
        '_id': id,
        'name': name,
        'email': email,
        'type': type,
        if (phoneNumber != null) 'phoneNumber': phoneNumber,
        if (dateOfBirth != null) 'dateOfBirth': dateOfBirth,
        if (image != null) 'image': image,
        if (bio != null) 'bio': bio,
        if (balance != null) 'balance': balance,
        if (connects != null) 'connects': connects,
        if (skills != null) 'skills': skills,
        if (certificates != null) 'certificates': certificates,
        if (isOrganization != null) 'isOrganization': isOrganization,
        if (organizationName != null) 'organizationName': organizationName,
        if (organizationAddress != null)
          'organizationAddress': organizationAddress,
        if (organizationMail != null) 'organizationMail': organizationMail,
        if (createdAt != null) 'createdAt': createdAt,
        if (completedProjects != null) 'completedProjects': completedProjects,
        if (rating != null) 'rating': rating,
        if (ratingCount != null) 'ratingCount': ratingCount,
      };
}

num? _asNum(dynamic v) {
  if (v == null) {
    return null;
  }
  if (v is num) {
    return v;
  }
  if (v is String) {
    return num.tryParse(v);
  }
  return null;
}

/// Backed by `projects[]` length or a numeric `completedProjects` if present.
num? _completedProjectsCount(Map<String, dynamic> j) {
  final c = j['completedProjects'];
  if (c is num) {
    return c;
  }
  final p = j['projects'];
  if (p is List) {
    return p.length;
  }
  return _asNum(c);
}

List<String>? _parseObjectIdList(dynamic v) {
  if (v == null) {
    return null;
  }
  if (v is! List) {
    return null;
  }
  return v.map((e) {
    if (e is String) {
      return e;
    }
    if (e is Map) {
      return (e['_id'] ?? e['id'] ?? '').toString();
    }
    return e.toString();
  }).where((s) => s.isNotEmpty).toList();
}
