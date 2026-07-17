import 'dart:convert';

import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../dtos/project_create_request.dart';
import '../dtos/project_dto.dart';

class ProjectsRemoteDs {
  ProjectsRemoteDs(this._dio);
  final Dio _dio;

  Future<Paginated<ProjectDto>> list({
    Q? query,
  }) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.projectBase,
      queryParameters: query?.build(),
    );
    return Paginated.fromApiEnvelope<ProjectDto>(res.data, ProjectDto.fromJson);
  }

  Future<ProjectDto> getOne(String id) async {
    const populate = [
      {
        'path': 'client',
        'select': 'name email avatar fileUrl image',
      },
      {
        'path': 'freelancer',
        'select': 'name email avatar fileUrl image',
      },
    ];
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.projectById(id),
      queryParameters: {'populate': jsonEncode(populate)},
    );
    return ProjectDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<ProjectDto> create(ProjectCreateRequest body) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.projectBase,
      data: body.toJson(),
    );
    return ProjectDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<ProjectDto> update(String id, Map<String, dynamic> patch) async {
    final res = await _dio.put<Map<String, dynamic>>(
      ApiPaths.projectById(id),
      data: patch,
    );
    return ProjectDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<void> delete(String id) async {
    await _dio.delete<dynamic>(ApiPaths.projectById(id));
  }

  Future<void> assignFreelancer({
    required String projectId,
    required String freelancerId,
  }) async {
    await _dio.post<dynamic>(
      ApiPaths.projectAssign,
      data: {'projectId': projectId, 'freelancerId': freelancerId},
    );
  }

  Future<void> acceptAssignment(String projectId) async {
    await _dio.post<dynamic>(
      ApiPaths.projectAccept,
      data: {'projectId': projectId},
    );
  }

  Future<void> rejectAssignment({
    required String projectId,
    String? reason,
  }) async {
    await _dio.post<dynamic>(
      ApiPaths.projectReject,
      data: {
        'projectId': projectId,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    );
  }

  Future<void> cancelProject(String projectId) async {
    await _dio.post<dynamic>(
      ApiPaths.projectCancel,
      data: {'projectId': projectId},
    );
  }

  Future<void> deliverMilestone({
    required String projectId,
    required String milestoneId,
    required String fileKey,
  }) async {
    await _dio.post<dynamic>(
      ApiPaths.projectDeliverMilestone,
      data: {
        'projectId': projectId,
        'milestoneId': milestoneId,
        'file': fileKey,
      },
    );
  }

  Future<void> approveMilestone({
    required String projectId,
    required String milestoneId,
  }) async {
    await _dio.post<dynamic>(
      ApiPaths.projectApproveMilestone,
      data: {'projectId': projectId, 'milestoneId': milestoneId},
    );
  }

  Future<void> rejectMilestone({
    required String projectId,
    required String milestoneId,
    required String reason,
  }) async {
    await _dio.post<dynamic>(
      ApiPaths.projectRejectMilestone,
      data: {
        'projectId': projectId,
        'milestoneId': milestoneId,
        'reason': reason,
      },
    );
  }
}
