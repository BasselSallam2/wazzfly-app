class ReviewDto {
  ReviewDto({
    required this.id,
    required this.rating,
    this.title = '',
    required this.comment,
    required this.createdAt,
    this.userId,
    this.reviewerId,
    this.reviewerName,
    this.reviewerImage,
  });

  final String id;
  final int rating;
  /// Backend field [title].
  final String title;
  final String comment;
  final String createdAt;
  final String? userId;
  final String? reviewerId;
  final String? reviewerName;
  final String? reviewerImage;

  factory ReviewDto.fromJson(Map<String, dynamic> j) {
    Map<String, dynamic>? toMap(Object? v) =>
        v is Map ? v.cast<String, dynamic>() : null;

    final reviewer = toMap(j['reviewer']) ?? toMap(j['from']);
    final user = toMap(j['user']) ?? toMap(j['to']);

    return ReviewDto(
      id: (j['_id'] ?? j['id'] ?? '').toString(),
      rating: (j['stars'] as num?)?.toInt() ??
          (j['rating'] as num?)?.toInt() ??
          0,
      title: (j['title'] ?? '').toString(),
      comment: (j['description'] ?? j['comment'] ?? j['text'] ?? '')
          .toString(),
      createdAt: (j['createdAt'] ?? '').toString(),
      userId: (user?['_id'] ?? user?['id'] ?? j['user'] ?? j['to'])?.toString(),
      reviewerId: (reviewer?['_id'] ?? reviewer?['id'])?.toString() ??
          (j['reviewer'] is String ? j['reviewer'] as String : null),
      reviewerName: reviewer?['name']?.toString(),
      reviewerImage: reviewer?['image']?.toString(),
    );
  }
}

class CreateReviewRequest {
  CreateReviewRequest({
    required this.user,
    required this.stars,
    required this.title,
    required this.description,
  });

  final String user;
  final int stars;
  final String title;
  final String description;

  Map<String, dynamic> toJson() => {
        'user': user,
        'stars': stars,
        'title': title,
        'description': description,
      };
}
