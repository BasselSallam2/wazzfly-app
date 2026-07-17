import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../data/dtos/project_dto.dart';
import '../../../controllers/projects_providers.dart';
import 'project_details_action_bar.dart';
import 'project_details_budget_card.dart';
import 'project_details_header.dart';
import 'project_details_milestone_card.dart';
import 'project_details_parties_card.dart';

class ProjectDetailsBody extends ConsumerWidget {
  const ProjectDetailsBody({
    super.key,
    required this.project,
    required this.role,
    required this.meId,
  });
  final ProjectDto project;
  final String role;
  final String? meId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(projectByIdProvider(project.id)),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.md,
          AppSpacing.lg,
          AppSpacing.xxl,
        ),
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          ProjectDetailsHeader(project: project),
          const Gap(AppSpacing.lg),
          ProjectDetailsPartiesCard(project: project),
          const Gap(AppSpacing.lg),
          ProjectDetailsBudgetCard(project: project),
          const Gap(AppSpacing.lg),
          Text('Milestones', style: AppTypography.h3),
          const Gap(AppSpacing.md),
          for (final m in project.milestones) ...[
            ProjectDetailsMilestoneCard(
              project: project,
              milestone: m,
              role: role,
              meId: meId,
            ),
            const Gap(AppSpacing.md),
          ],
          const Gap(AppSpacing.md),
          ProjectDetailsActionBar(project: project, role: role, meId: meId),
        ],
      ),
    );
  }
}
