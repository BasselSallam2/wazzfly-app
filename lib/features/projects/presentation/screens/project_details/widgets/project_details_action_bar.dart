import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/components/app_button.dart';
import '../../../../data/dtos/project_dto.dart';
import '../../../controllers/projects_providers.dart';
import 'project_details_helpers.dart';

class ProjectDetailsActionBar extends ConsumerWidget {
  const ProjectDetailsActionBar({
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
    final isClientOwner = role == 'client' && project.clientId == meId;
    final isFreelancerCandidate = role == 'freelancer';
    final isAssignedFreelancer =
        role == 'freelancer' && project.freelancerId == meId;

    final canClientAssign = isClientOwner &&
        (project.status == 'open' || project.status == 'pending');
    final canCancel = isClientOwner && canClientCancel(project.status);
    if (canClientAssign || canCancel) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (canClientAssign)
            AppButton.primary(
              label: project.freelancerId == null
                  ? 'Assign freelancer'
                  : 'Change freelancer',
              icon: const Icon(Icons.person_add_alt_1, size: 18),
              onPressed: () =>
                  context.push('/client/projects/${project.id}/assign'),
            ),
          if (canClientAssign && canCancel) const Gap(AppSpacing.md),
          if (canCancel)
            AppButton.secondary(
              label: 'Cancel project',
              onPressed: () => cancelProject(context, ref, project.id),
            ),
        ],
      );
    }

    final canFreelancerRespond = isFreelancerCandidate &&
        project.freelancerId == meId &&
        (project.status == 'pending' || project.status == 'open');
    if (canFreelancerRespond) {
      return Row(
        children: [
          Expanded(
            child: AppButton.primary(
              label: 'Accept',
              onPressed: () async {
                await ref
                    .read(projectActionProvider.notifier)
                    .accept(project.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Project accepted')),
                  );
                }
              },
            ),
          ),
          const Gap(AppSpacing.sm),
          Expanded(
            child: AppButton.secondary(
              label: 'Reject',
              onPressed: () async {
                final reason = await askReason(context, required: true);
                if (reason == null || reason.trim().isEmpty) return;
                await ref.read(projectActionProvider.notifier).reject(
                      projectId: project.id,
                      reason: reason.trim(),
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Assignment declined')),
                  );
                }
              },
            ),
          ),
        ],
      );
    }

    if (isAssignedFreelancer && project.status == 'in-progress') {
      return AppButton.tertiary(
        label: 'Open chat with client',
        icon: const Icon(Icons.chat_bubble_outline, size: 18),
        onPressed: () => context.push('/chats?with=${project.clientId}'),
      );
    }

    return const SizedBox.shrink();
  }
}
