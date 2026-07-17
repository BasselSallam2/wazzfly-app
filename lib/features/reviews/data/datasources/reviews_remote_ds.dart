import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../dtos/review_dtos.dart';

class ReviewsRemoteDs {
  ReviewsRemoteDs(this._dio);
  final Dio _dio;

  Future<Paginated<ReviewDto>> listForUser(String userId, {Q? query}) async {
    final q = (query ?? Q()).filter('user', userId);
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.reviewBase,
      queryParameters: q.build(),
    );
    return Paginated.fromApiEnvelope<ReviewDto>(res.data, ReviewDto.fromJson);
  }

  Future<ReviewDto> create(CreateReviewRequest body) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.reviewBase,
      data: body.toJson(),
    );
    return ReviewDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<ReviewDto> update(
    String id, {
    int? stars,
    String? title,
    String? description,
  }) async {
    final body = <String, dynamic>{};
    if (stars != null) body['stars'] = stars;
    if (title != null) body['title'] = title;
    if (description != null) body['description'] = description;
    final res = await _dio.put<Map<String, dynamic>>(
      ApiPaths.reviewById(id),
      data: body,
    );
    return ReviewDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<void> delete(String id) async {
    await _dio.delete<dynamic>(ApiPaths.reviewById(id));
  }
}
