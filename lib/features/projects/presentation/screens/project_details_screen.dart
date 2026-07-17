import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_button.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_dialog.dart';
import '../../../../core/theme/components/app_money_text.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/theme/components/app_status_chip.dart';
import '../../../../core/theme/components/app_text_field.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/util/remote_media_url.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/dtos/project_dto.dart';
import '../controllers/projects_providers.dart';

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
        data: (p) => _Body(project: p, role: me.type, meId: me.id),
      ),
    );
  }
}

class _Body extends ConsumerWidget {
  const _Body({required this.project, required this.role, required this.meId});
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
          _Header(project: project),
          const Gap(AppSpacing.lg),
          _PartiesCard(project: project),
          const Gap(AppSpacing.lg),
          _BudgetCard(project: project),
          const Gap(AppSpacing.lg),
          Text('Milestones', style: AppTypography.h3),
          const Gap(AppSpacing.md),
          for (final m in project.milestones) ...[
            _MilestoneCard(
              project: project,
              milestone: m,
              role: role,
              meId: meId,
            ),
            const Gap(AppSpacing.md),
          ],
          const Gap(AppSpacing.md),
          _ActionBar(project: project, role: role, meId: meId),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.project});
  final ProjectDto project;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(project.title, style: AppTypography.h2),
              ),
              const Gap(AppSpacing.sm),
              AppStatusChip(project.status, isProject: true),
            ],
          ),
          const Gap(AppSpacing.sm),
          Text(
            project.description,
            style: AppTypography.bodyMd.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          if (project.rejectReason?.isNotEmpty ?? false) ...[
            const Gap(AppSpacing.md),
            Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.errorContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                'Reason: ${project.rejectReason}',
                style: AppTypography.bodySm.copyWith(color: AppColors.error),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PartiesCard extends StatelessWidget {
  const _PartiesCard({required this.project});
  final ProjectDto project;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          _PartyTile(
            label: 'Client',
            name: project.clientName ?? '—',
            id: project.clientId,
            imageValue: project.clientAvatarValue,
          ),
          const Divider(height: AppSpacing.lg),
          _PartyTile(
            label: 'Freelancer',
            name: project.freelancerName ?? 'Unassigned',
            id: project.freelancerId,
            imageValue: project.freelancerAvatarValue,
          ),
        ],
      ),
    );
  }
}

class _PartyTile extends StatelessWidget {
  const _PartyTile({
    required this.label,
    required this.name,
    this.id,
    this.imageValue,
  });
  final String label;
  final String name;
  final String? id;
  final String? imageValue;

  @override
  Widget build(BuildContext context) {
    final avatarUrl = userImageUrlFromValue(imageValue);
    return Row(
      children: [
        CircleAvatar(
          radius: 18,
          backgroundColor: AppColors.surfaceContainerHigh,
          backgroundImage: (avatarUrl?.isNotEmpty ?? false)
              ? NetworkImage(avatarUrl!)
              : null,
          child: (avatarUrl == null || avatarUrl.isEmpty)
              ? const Icon(Icons.person, color: AppColors.onSurfaceVariant)
              : null,
        ),
        const Gap(AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTypography.labelSm.copyWith(
                  color: AppColors.onSurfaceVariant,
                ),
              ),
              const Gap(2),
              Text(
                name,
                style: AppTypography.bodyMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (id != null && id!.isNotEmpty)
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () =>
                GoRouter.of(context).push('/profile/$id'),
          ),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.project});
  final ProjectDto project;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: _Stat(
              label: 'Budget',
              value: AppMoneyText(project.budget, style: AppTypography.h3),
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.outlineVariant,
          ),
          Expanded(
            child: _Stat(
              label: 'Deposit',
              value: AppMoneyText(project.deposite, style: AppTypography.h3),
            ),
          ),
          Container(
            width: 1,
            height: 36,
            color: AppColors.outlineVariant,
          ),
          Expanded(
            child: _Stat(
              label: 'Deadline',
              value: Text(
                _fmtDate(project.deadline),
                style: AppTypography.bodyMd.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const Gap(AppSpacing.xs),
        value,
      ],
    );
  }
}

class _MilestoneCard extends ConsumerWidget {
  const _MilestoneCard({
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
                _fmtDate(milestone.deadline),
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
                onPressed: () => _openMilestoneDeliveryUrl(context, milestone),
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
    final reason = await _askReason(context, required: true);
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

Future<void> _openMilestoneDeliveryUrl(
  BuildContext context,
  MilestoneDto milestone,
) async {
  final u = milestoneDeliveryStreamUrlFromValue(milestone.deliveryFile);
  if (u == null) return;
  final uri = Uri.tryParse(u);
  if (uri == null) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid download link')),
      );
    }
    return;
  }
  try {
    if (!await canLaunchUrl(uri)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open download link')),
        );
      }
      return;
    }
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open download link')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not open download: $e')),
      );
    }
  }
}

class _ActionBar extends ConsumerWidget {
  const _ActionBar({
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
    final canClientCancel = isClientOwner && _canClientCancel(project.status);
    if (canClientAssign || canClientCancel) {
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
          if (canClientAssign && canClientCancel) const Gap(AppSpacing.md),
          if (canClientCancel)
            AppButton.secondary(
              label: 'Cancel project',
              onPressed: () => _cancelProject(context, ref, project.id),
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
                final reason = await _askReason(context, required: true);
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

bool _canClientCancel(String status) {
  return status != 'completed' && status != 'cancelled';
}

Future<void> _cancelProject(
  BuildContext context,
  WidgetRef ref,
  String projectId,
) async {
  final ok = await AppDialog.confirm(
    context,
    title: 'Cancel this project?',
    message:
        'The project will be marked as cancelled. This cannot be undone from the app.',
    confirmLabel: 'Cancel project',
  );
  if (!ok || !context.mounted) return;
  try {
    await ref.read(projectActionProvider.notifier).cancel(projectId);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Project cancelled')),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e is Failure ? e.message : e.toString()),
        ),
      );
    }
  }
}

Future<String?> _askReason(
  BuildContext context, {
  bool required = false,
}) async {
  final c = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Reason'),
      content: AppTextField(
        controller: c,
        hint: 'Tell them why',
        maxLines: 4,
        minLines: 2,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            final t = c.text.trim();
            if (required && t.isEmpty) return;
            Navigator.of(ctx).pop(t);
          },
          child: const Text('Submit'),
        ),
      ],
    ),
  );
}

String _fmtDate(String iso) {
  if (iso.isEmpty) return '—';
  try {
    return DateFormat.yMMMd().format(DateTime.parse(iso).toLocal());
  } catch (_) {
    return iso;
  }
}
