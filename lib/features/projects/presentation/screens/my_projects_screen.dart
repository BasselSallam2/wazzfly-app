import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../controllers/projects_providers.dart';
import '../widgets/project_card.dart';

class MyProjectsScreen extends ConsumerStatefulWidget {
  const MyProjectsScreen({super.key, required this.role});
  final String role; // client | freelancer

  @override
  ConsumerState<MyProjectsScreen> createState() => _MyProjectsScreenState();
}

class _MyProjectsScreenState extends ConsumerState<MyProjectsScreen>
    with SingleTickerProviderStateMixin {
  static const _statuses = [
    null,
    'open',
    'pending',
    'in-progress',
    'completed',
    'cancelled',
    'rejected',
  ];
  static const _baseLabels = [
    'All',
    'Open',
    'Pending',
    'In Progress',
    'Completed',
    'Cancelled',
    'Rejected',
  ];

  late final TabController _tab =
      TabController(length: _statuses.length, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  List<String> get _tabLabels {
    if (widget.role != 'freelancer') return _baseLabels;
    return [
      for (var i = 0; i < _baseLabels.length; i++)
        i == 2 ? 'Invites' : _baseLabels[i],
    ];
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).valueOrNull?.user;
    final me = user?.id;
    if (me == null || me.isEmpty) {
      return const AppScaffold(
        appBar: AppAppBar(title: 'Projects'),
        body: AppLoader(),
      );
    }

    return AppScaffold(
      appBar: AppAppBar(
        title: 'Projects',
        actions: [
          if (widget.role == 'client')
            IconButton(
              tooltip: 'Find freelancers',
              icon: const Icon(Icons.person_search_outlined),
              onPressed: () => context.push('/client/freelancers'),
            ),
        ],
        bottom: TabBar(
          controller: _tab,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [for (final l in _tabLabels) Tab(text: l)],
        ),
      ),
      floatingActionButton: widget.role == 'client'
          ? FloatingActionButton.extended(
              onPressed: () => context.push('/client/projects/new'),
              icon: const Icon(Icons.add),
              label: const Text('New project'),
            )
          : FloatingActionButton.extended(
              onPressed: () => context.push('/freelancer/projects/browse'),
              icon: const Icon(Icons.search),
              label: const Text('Browse'),
            ),
      body: TabBarView(
        controller: _tab,
        children: [
          for (final status in _statuses)
            _ProjectsList(
              params: ProjectsListParams(
                status: status,
                client: widget.role == 'client' ? me : null,
                freelancer: widget.role == 'freelancer' ? me : null,
              ),
              role: widget.role,
            ),
        ],
      ),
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

class _ProjectsList extends ConsumerWidget {
  const _ProjectsList({required this.params, required this.role});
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

class BrowseProjectsScreen extends ConsumerWidget {
  const BrowseProjectsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    const params = ProjectsListParams(status: 'open');
    final async = ref.watch(projectsListProvider(params));

    return AppScaffold(
      appBar: const AppAppBar(title: 'Browse projects'),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () => ref.invalidate(projectsListProvider(params)),
        ),
        data: (page) {
          if (page.items.isEmpty) {
            return const AppEmptyState(
              icon: Icons.search_off_outlined,
              title: 'No open projects right now',
              body: 'Check back later — new projects are posted every day.',
            );
          }
          return RefreshIndicator(
            onRefresh: () async =>
                ref.invalidate(projectsListProvider(params)),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.md,
                AppSpacing.lg,
                AppSpacing.xxl,
              ),
              physics: const AlwaysScrollableScrollPhysics(),
              itemCount: page.items.length,
              separatorBuilder: (_, __) =>
                  const Divider(color: AppColors.outlineVariant, height: 24),
              itemBuilder: (ctx, i) {
                final p = page.items[i];
                return ProjectCard(
                  project: p,
                  onTap: () =>
                      context.push('/freelancer/projects/${p.id}'),
                );
              },
            ),
          );
        },
      ),
    );
  }
}
