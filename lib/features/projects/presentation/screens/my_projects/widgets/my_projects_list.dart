import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/error/failure.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/components/app_states.dart';
import '../../../controllers/projects_providers.dart';
import '../../../widgets/project_card.dart';

class MyProjectsList extends ConsumerWidget {
  const MyProjectsList({super.key, required this.params, required this.role});
  final ProjectsListParams params;
  final String role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectsListProvider(params));
    return async.when(
      loading: () => const AppLoader(),
      error: (e, _) => AppErrorState(
        message: e is Failure ? e.message : e.toString(),
        onRetry: () => ref.invalidate(projectsListProvider(params)),
      ),
      data: (page) {
        if (page.items.isEmpty) {
          return AppEmptyState(
            icon: Icons.folder_outlined,
            title: 'No projects here yet',
            body: _emptyStateBody(role, params.status),
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(projectsListProvider(params)),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: page.items.length,
            separatorBuilder: (_, __) => const Gap(AppSpacing.md),
            itemBuilder: (ctx, i) {
              final p = page.items[i];
              return ProjectCard(
                project: p,
                onTap: () => context.push('/$role/projects/${p.id}'),
              );
            },
          ),
        );
      },
    );
  }
}

String _emptyStateBody(String role, String? status) {
  if (role == 'client') {
    if (status == 'pending') {
      return 'When you assign a freelancer, the project appears here until they accept or decline.';
    }
    return 'Tap "New project" to post your first job.';
  }
  if (status == 'pending') {
    return 'Projects you\'re assigned to show here. Open one to accept or reject.';
  }
  return 'When you accept a project it shows up here.';
}
