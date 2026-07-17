import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_card.dart';
import '../../../../../core/theme/components/app_money_text.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/theme/components/app_status_chip.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../controllers/wallet_providers.dart';

class TransactionDetailsScreen extends ConsumerWidget {
  const TransactionDetailsScreen({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(transactionByIdProvider(id));
    return AppScaffold(
      appBar: const AppAppBar(title: 'Transaction'),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () => ref.invalidate(transactionByIdProvider(id)),
        ),
        data: (t) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppMoneyText(
                      t.amount,
                      style: AppTypography.h2,
                    ),
                    AppStatusChip(t.type),
                  ],
                ),
                const Divider(),
                _row('Reference', t.id),
                if (t.relatedProject != null)
                  _row('Project', t.relatedProject!),
                if (t.fromUser != null) _row('From', t.fromUser!),
                if (t.toUser != null) _row('To', t.toUser!),
                if (t.balanceAfter != null)
                  _row(
                    'Balance after',
                    t.balanceAfter!.toStringAsFixed(3),
                  ),
                if (t.createdAt != null)
                  _row(
                    'Date',
                    DateFormat.yMMMd().add_jm().format(
                          DateTime.parse(t.createdAt!).toLocal(),
                        ),
                  ),
                if (t.description != null) ...[
                  const Divider(),
                  Text(
                    t.description!,
                    style: AppTypography.bodyMd.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _row(String l, String v) => Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l,
              style: AppTypography.bodySm
                  .copyWith(color: AppColors.onSurfaceVariant),
            ),
            Flexible(
              child: Text(
                v,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.bodySm,
              ),
            ),
          ],
        ),
      );
}
