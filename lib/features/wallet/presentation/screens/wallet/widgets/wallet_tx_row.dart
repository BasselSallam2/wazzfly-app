import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/theme/components/app_money_text.dart';
import '../../../../../../core/theme/components/app_status_chip.dart';
import '../../../../data/dtos/wallet_dtos.dart';

class WalletTxRow extends StatelessWidget {
  const WalletTxRow({super.key, required this.tx});
  final TransactionDto tx;

  @override
  Widget build(BuildContext context) {
    final inflow = tx.type == 'charge' || tx.type == 'transfer';
    final color = inflow ? AppColors.success : AppColors.error;
    return AppCard(
      onTap: () => GoRouter.of(context).push('/wallet/tx/${tx.id}'),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(_iconFor(tx.type), color: AppColors.onSurfaceVariant),
          ),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tx.description ?? _label(tx.type),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.bodyMd
                            .copyWith(fontWeight: FontWeight.w600),
                      ),
                    ),
                    AppStatusChip(tx.type, dense: true),
                  ],
                ),
                const Gap(2),
                Text(
                  _fmt(tx.createdAt),
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppMoneyText(
            inflow ? tx.amount : -tx.amount,
            signed: true,
            color: color,
            style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  IconData _iconFor(String t) {
    switch (t.toLowerCase()) {
      case 'charge':
        return Icons.add_circle_outline;
      case 'transfer':
        return Icons.swap_horiz;
      case 'withdrawal':
        return Icons.upload;
      default:
        return Icons.receipt_long_outlined;
    }
  }

  String _label(String t) => switch (t.toLowerCase()) {
        'charge' => 'Wallet top-up',
        'transfer' => 'Project transfer',
        'withdrawal' => 'Bank withdrawal',
        _ => t,
      };

  String _fmt(String? iso) {
    if (iso == null) return '';
    try {
      return DateFormat.yMMMd().add_jm().format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return iso;
    }
  }
}
