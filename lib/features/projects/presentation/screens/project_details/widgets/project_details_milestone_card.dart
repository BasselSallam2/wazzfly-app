import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_button.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/theme/components/app_dialog.dart';
import '../../../../../../core/theme/components/app_money_text.dart';
import '../../../../../../core/theme/components/app_status_chip.dart';
import '../../../../../../core/util/remote_media_url.dart';
import '../../../../data/dtos/project_dto.dart';
import '../../../controllers/projects_providers.dart';
import 'project_details_helpers.dart';

class ProjectDetailsMilestoneCard extends ConsumerWidget {
  const ProjectDetailsMilestoneCard({
    super.key,
    required this.project,
    required this.milestone,
    required this.role,
    required this.meId,
  });

  final ProjectDto project;
  final MilestoneDto milestone;
  final String role;
  final String? meId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isFreelancerOnProject =
        role == 'freelancer' && project.freelancerId == meId;
    final isClientOwner = role == 'client' && project.clientId == meId;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  milestone.title,
                  style: AppTypography.bodyMd.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              AppStatusChip(milestone.status, dense: true),
            ],
          ),
          if (milestone.description != null && milestone.description!.isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            Text(
              milestone.description!,
              style: AppTypography.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
            ),
          ],
          const Gap(AppSpacing.xs),
          Row(
            children: [
              const Icon(
                Icons.payments_outlined,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
              const Gap(AppSpacing.xs),
              AppMoneyText(milestone.amount, style: AppTypography.bodySm),
              const Gap(AppSpacing.md),
              const Icon(
                Icons.event_outlined,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
              const Gap(AppSpacing.xs),
              Text(
                fmtDate(milestone.deadline),
                style: AppTypography.bodySm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          if (milestone.deliveryFile?.isNotEmpty ?? false) ...[
            const Gap(AppSpacing.sm),
            Row(
              children: [
                const Icon(
                  Icons.attach_file,
                  size: 16,
                  color: AppColors.onSurfaceVariant,
                ),
                const Gap(AppSpacing.xs),
                Text(
                  'Delivery file attached',
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
          if (milestone.rejectReason?.isNotEmpty ?? false) ...[
            const Gap(AppSpacing.sm),
            Container(
              padding: const EdgeInsets.all(AppSpacing.sm),
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Rejected: ${milestone.rejectReason}',
                style: AppTypography.bodySm.copyWith(color: AppColors.error),
              ),
            ),
          ],
          const Gap(AppSpacing.md),
          if (isFreelancerOnProject &&
              project.status == 'in-progress' &&
              (milestone.status == 'pending' ||
                  milestone.status == 'rejected'))
            AppButton.primary(
              label: 'Deliver milestone',
              icon: const Icon(Icons.cloud_upload_outlined, size: 18),
              onPressed: () => GoRouter.of(context).push(
                '/freelancer/projects/${project.id}/milestone/${milestone.id}/deliver',
              ),
            ),
          if (isClientOwner &&
              (milestone.status == 'delevired' ||
                  milestone.status == 'delivered')) ...[
            if (milestoneDeliveryStreamUrlFromValue(milestone.deliveryFile) !=
                null) ...[
              AppButton.secondary(
                label: 'Download',
                icon: const Icon(Icons.download_outlined, size: 18),
                onPressed: () => openMilestoneDeliveryUrl(context, milestone),
              ),
              const Gap(AppSpacing.sm),
            ],
            Row(
              children: [
                Expanded(
                  child: AppButton.primary(
                    label: 'Approve',
                    onPressed: () => _approve(context, ref),
                  ),
                ),
                const Gap(AppSpacing.sm),
                Expanded(
                  child: AppButton.secondary(
                    label: 'Reject',
                    onPressed: () => _reject(context, ref),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _approve(BuildContext context, WidgetRef ref) async {
    final ok = await AppDialog.confirm(
      context,
      title: 'Approve milestone?',
      message: 'The freelancer will be paid net of platform tax.',
      confirmLabel: 'Approve',
    );
    if (!ok) return;
    await ref.read(projectActionProvider.notifier).approveMilestone(
          projectId: project.id,
          milestoneId: milestone.id,
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Milestone approved')),
      );
    }
  }

  Future<void> _reject(BuildContext context, WidgetRef ref) async {
    final reason = await askReason(context, required: true);
    if (reason == null || reason.trim().isEmpty) return;
    await ref.read(projectActionProvider.notifier).rejectMilestone(
          projectId: project.id,
          milestoneId: milestone.id,
          reason: reason.trim(),
        );
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Milestone rejected')),
      );
    }
  }
}
