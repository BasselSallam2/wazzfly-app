import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../../data/datasources/projects_remote_ds.dart';
import '../../data/dtos/project_create_request.dart';
import '../../data/dtos/project_dto.dart';

final projectsRemoteDsProvider = Provider<ProjectsRemoteDs>(
  (ref) => ProjectsRemoteDs(ref.watch(dioProvider)),
);

class ProjectsListParams {
  const ProjectsListParams({this.status, this.client, this.freelancer});
  final String? status;
  final String? client;
  final String? freelancer;

  Q toQuery() {
    final q = Q().sort('-createdAt').limit(20);
    if (status != null) q.filter('status', status!);
    if (client != null) q.filter('client', client!);
    if (freelancer != null) q.filter('freelancer', freelancer!);
    return q;
  }

  @override
  bool operator ==(Object other) =>
      other is ProjectsListParams &&
      other.status == status &&
      other.client == client &&
      other.freelancer == freelancer;

  @override
  int get hashCode => Object.hash(status, client, freelancer);
}

final projectsListProvider = FutureProvider.autoDispose
    .family<Paginated<ProjectDto>, ProjectsListParams>((ref, p) async {
  return ref.watch(projectsRemoteDsProvider).list(query: p.toQuery());
});

final projectByIdProvider =
    FutureProvider.autoDispose.family<ProjectDto, String>((ref, id) {
  return ref.watch(projectsRemoteDsProvider).getOne(id);
});

class ProjectActionController extends AutoDisposeAsyncNotifier<void> {
  late final ProjectsRemoteDs _ds;

  @override
  Future<void> build() async {
    _ds = ref.watch(projectsRemoteDsProvider);
  }

  Future<ProjectDto> create(ProjectCreateRequest body) async {
    state = const AsyncLoading();
    final res = await _ds.create(body);
    state = const AsyncData(null);
    ref.invalidate(projectsListProvider);
    return res;
  }

  Future<void> assign({
    required String projectId,
    required String freelancerId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.assignFreelancer(
        projectId: projectId,
        freelancerId: freelancerId,
      );
      ref.invalidate(projectByIdProvider(projectId));
      ref.invalidate(projectsListProvider);
    });
  }

  Future<void> accept(String projectId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.acceptAssignment(projectId);
      ref.invalidate(projectByIdProvider(projectId));
      ref.invalidate(projectsListProvider);
    });
  }

  Future<void> reject({required String projectId, String? reason}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.rejectAssignment(projectId: projectId, reason: reason);
      ref.invalidate(projectByIdProvider(projectId));
      ref.invalidate(projectsListProvider);
    });
  }

  Future<void> cancel(String projectId) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.cancelProject(projectId);
      ref.invalidate(projectByIdProvider(projectId));
      ref.invalidate(projectsListProvider);
    });
  }

  Future<void> deliverMilestone({
    required String projectId,
    required String milestoneId,
    required String fileKey,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.deliverMilestone(
        projectId: projectId,
        milestoneId: milestoneId,
        fileKey: fileKey,
      );
      ref.invalidate(projectByIdProvider(projectId));
      ref.invalidate(projectsListProvider);
    });
  }

  Future<void> approveMilestone({
    required String projectId,
    required String milestoneId,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.approveMilestone(
        projectId: projectId,
        milestoneId: milestoneId,
      );
      ref.invalidate(projectByIdProvider(projectId));
      ref.invalidate(projectsListProvider);
    });
  }

  Future<void> rejectMilestone({
    required String projectId,
    required String milestoneId,
    required String reason,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.rejectMilestone(
        projectId: projectId,
        milestoneId: milestoneId,
        reason: reason,
      );
      ref.invalidate(projectByIdProvider(projectId));
      ref.invalidate(projectsListProvider);
    });
  }
}

final projectActionProvider =
    AutoDisposeAsyncNotifierProvider<ProjectActionController, void>(
  ProjectActionController.new,
);
