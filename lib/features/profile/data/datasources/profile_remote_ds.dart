import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../../../../shared/models/user.dart';

class ProfileRemoteDs {
  ProfileRemoteDs(this._dio);
  final Dio _dio;

  Future<UserDto> me() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiPaths.userMe);
    return UserDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<UserDto> publicById(String id) async {
    final res = await _dio.get<Map<String, dynamic>>(ApiPaths.userById(id));
    return UserDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  /// Self-update via `PUT /user/me`. Backend whitelists allowed fields.
  Future<UserDto> updateMe(Map<String, dynamic> patch) async {
    final res = await _dio.put<Map<String, dynamic>>(
      ApiPaths.userMe,
      data: patch,
    );
    return UserDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<Paginated<UserDto>> listFreelancers({Q? query}) async {
    final q = (query ?? Q())..filter('type', 'freelancer');
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.userBase,
      queryParameters: q.build(),
    );
    return Paginated.fromApiEnvelope<UserDto>(res.data, UserDto.fromJson);
  }

  /// Client only — `POST /user/add-connect/:userId`
  Future<UserDto> addConnect(String otherUserId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.userAddConnect(otherUserId),
    );
    return UserDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  /// Client only — `POST /user/remove-connect/:userId`
  Future<UserDto> removeConnect(String otherUserId) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.userRemoveConnect(otherUserId),
    );
    return UserDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }
}
