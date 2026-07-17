import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../controllers/projects_providers.dart';
import 'widgets/project_details_body.dart';

class ProjectDetailsScreen extends ConsumerWidget {
  const ProjectDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(projectByIdProvider(id));
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    if (me == null) {
      return const AppScaffold(
        appBar: AppAppBar(title: 'Project'),
        body: AppLoader(),
      );
    }

    return AppScaffold(
      appBar: AppAppBar(
        title: 'Project',
        actions: [
          if (async.hasValue)
            IconButton(
              icon: const Icon(Icons.flag_outlined),
              tooltip: 'Report project',
              onPressed: () => context.push(
                '/tickets/new?project=${async.value!.id}',
              ),
            ),
        ],
      ),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () => ref.invalidate(projectByIdProvider(id)),
        ),
        data: (p) => ProjectDetailsBody(project: p, role: me.type, meId: me.id),
      ),
    );
  }
}
