import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../auth/presentation/controllers/auth_controller.dart';

class CreateProjectReviewStep extends ConsumerWidget {
  const CreateProjectReviewStep({
    super.key,
    required this.title,
    required this.description,
    required this.projectType,
    required this.budget,
    required this.deposit,
    required this.deadline,
    required this.milestonesCount,
    required this.totalMilestones,
  });

  final String title;
  final String description;
  final String projectType;
  final String budget;
  final String deposit;
  final DateTime? deadline;
  final int milestonesCount;
  final num totalMilestones;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    if (me == null) {
      return AppCard(
        child: Text(
          'Loading wallet…',
          style: AppTypography.bodySm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      );
    }
    final balance = me.balance ?? 0;
    final ok = balance >= totalMilestones;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.h3),
          const Gap(AppSpacing.xs),
          Text(
            description,
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          ),
          const Divider(height: AppSpacing.lg),
          _row('Type', projectType),
          _row('Budget', '$budget KWD'),
          _row('Deposit', '$deposit KWD'),
          _row(
            'Deadline',
            deadline == null ? '—' : DateFormat.yMMMd().format(deadline!),
          ),
          _row('Milestones', '$milestonesCount'),
          _row('Total milestones', totalMilestones.toStringAsFixed(3)),
          _row(
            'Milestones + deposit',
            '${(totalMilestones + (num.tryParse(deposit) ?? 0)).toStringAsFixed(3)} KWD',
          ),
          _row('Budget (must match)', '$budget KWD'),
          const Divider(height: AppSpacing.lg),
          Row(
            children: [
              Icon(
                ok ? Icons.check_circle : Icons.warning_amber,
                color: ok ? AppColors.success : AppColors.warning,
              ),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Text(
                  ok
                      ? 'Wallet has enough to fund all milestones.'
                      : 'Wallet balance ${balance.toStringAsFixed(3)} KWD is below total milestones.',
                  style: AppTypography.bodySm,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Widget _row(String l, String v) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            l,
            style: AppTypography.bodySm
                .copyWith(color: AppColors.onSurfaceVariant),
          ),
          Text(v, style: AppTypography.bodySm),
        ],
      ),
    );
