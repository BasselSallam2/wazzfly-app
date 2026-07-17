import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/error/failure.dart';
import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_states.dart';
import '../../../../../projects/presentation/controllers/projects_providers.dart';

class AssignProjectPickerSheet extends ConsumerWidget {
  const AssignProjectPickerSheet({super.key, required this.clientId});
  final String clientId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(
      projectsListProvider(
        ProjectsListParams(client: clientId),
      ),
    );
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: async.when(
        loading: () => const Center(
          child: Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: AppLoader(),
          ),
        ),
        error: (e, _) => Text(
          e is Failure ? e.message : e.toString(),
          style: AppTypography.bodySm.copyWith(color: AppColors.error),
        ),
        data: (page) {
          if (page.items.isEmpty) {
            return const Text('Create a project first.');
          }
          return ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.5,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Assign to project', style: AppTypography.h3),
                const Gap(AppSpacing.md),
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final p in page.items)
                        ListTile(
                          title: Text(
                            p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            p.status,
                            style: AppTypography.bodySm.copyWith(
                              color: AppColors.onSurfaceVariant,
                            ),
                          ),
                          onTap: () {
                            Navigator.of(context).pop();
                            context.push(
                              '/client/projects/${p.id}/assign',
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
