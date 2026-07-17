import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/util/remote_media_url.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_card.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../profile/presentation/controllers/profile_providers.dart';
import '../../controllers/projects_providers.dart';

class AssignFreelancerScreen extends ConsumerStatefulWidget {
  const AssignFreelancerScreen({super.key, required this.projectId});
  final String projectId;

  @override
  ConsumerState<AssignFreelancerScreen> createState() =>
      _AssignFreelancerScreenState();
}

class _AssignFreelancerScreenState
    extends ConsumerState<AssignFreelancerScreen> {
  String? _q;
  Timer? _t;

  void _onSearch(String v) {
    _t?.cancel();
    _t = Timer(const Duration(milliseconds: 350), () {
      setState(() => _q = v.trim().isEmpty ? null : v.trim());
    });
  }

  FreelancerSearchParams get _params =>
      FreelancerSearchParams(nameQuery: _q, skillQuery: null);

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(freelancerSearchProvider(_params));
    return AppScaffold(
      appBar: const AppAppBar(title: 'Assign freelancer'),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: AppTextField(
              hint: 'Search freelancers',
              prefix: const Icon(Icons.search),
              onChanged: _onSearch,
            ),
          ),
          Expanded(
            child: async.when(
              loading: () => const AppLoader(),
              error: (e, _) => AppErrorState(
                message: e is Failure ? e.message : e.toString(),
                onRetry: () => ref.invalidate(freelancerSearchProvider(_params)),
              ),
              data: (page) {
                if (page.items.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.person_search_outlined,
                    title: 'No freelancers match',
                    body: 'Try a different name or skill.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  itemCount: page.items.length,
                  separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final u = page.items[i];
                    final avatarUrl = userImageUrlFromValue(u.image);
                    return AppCard(
                      onTap: () => _assign(u.id),
                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 24,
                            backgroundColor: AppColors.surfaceContainerHigh,
                            backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                                ? NetworkImage(avatarUrl!)
                                : null,
                            child: (avatarUrl == null || avatarUrl.isEmpty)
                                ? const Icon(
                                    Icons.person,
                                    color: AppColors.onSurfaceVariant,
                                  )
                                : null,
                          ),
                          const Gap(AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  u.name,
                                  style: AppTypography.bodyMd
                                      .copyWith(fontWeight: FontWeight.w600),
                                ),
                                if (u.bio?.isNotEmpty ?? false)
                                  Text(
                                    u.bio!,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                if ((u.skills?.isNotEmpty ?? false)) ...[
                                  const Gap(AppSpacing.xs),
                                  Wrap(
                                    spacing: 6,
                                    children: [
                                      for (final s
                                          in u.skills!.take(3))
                                        Chip(label: Text(s)),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _assign(String freelancerId) async {
    try {
      await ref.read(projectActionProvider.notifier).assign(
            projectId: widget.projectId,
            freelancerId: freelancerId,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Freelancer assigned')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e is Failure ? e.message : e.toString())),
      );
    }
  }
}
