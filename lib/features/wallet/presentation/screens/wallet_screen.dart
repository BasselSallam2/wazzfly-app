import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_money_text.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/theme/components/app_status_chip.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/dtos/wallet_dtos.dart';
import '../controllers/wallet_providers.dart';

class WalletScreen extends ConsumerStatefulWidget {
  const WalletScreen({super.key, required this.role});
  final String role;

  @override
  ConsumerState<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends ConsumerState<WalletScreen> {
  String? _filter;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(authControllerProvider).valueOrNull?.user;
    final txAsync = ref.watch(transactionsProvider(_filter));
    if (user == null) {
      return const AppScaffold(
        appBar: AppAppBar(title: 'Wallet'),
        body: AppLoader(),
      );
    }

    return AppScaffold(
      appBar: AppAppBar(
        title: 'Wallet',
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(transactionsProvider(_filter));
              ref.read(authControllerProvider.notifier).refreshMe();
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(transactionsProvider(_filter));
          await ref.read(authControllerProvider.notifier).refreshMe();
        },
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Available balance',
                    style: AppTypography.bodySm.copyWith(color: Colors.white70),
                  ),
                  const Gap(AppSpacing.xs),
                  AppMoneyText(
                    user.balance ?? 0,
                    style: AppTypography.h1.copyWith(color: Colors.white),
                  ),
                  const Gap(AppSpacing.lg),
                  Row(
                    children: [
                      if (widget.role == 'client')
                        Expanded(
                          child: _OnPrimaryCardButton(
                            label: 'Charge',
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: () =>
                                context.push('/client/wallet/charge'),
                          ),
                        ),
                      if (widget.role == 'freelancer') ...[
                        Expanded(
                          child: _OnPrimaryCardButton(
                            label: 'Withdraw',
                            icon: const Icon(Icons.upload, size: 18),
                            onPressed: () =>
                                context.push('/freelancer/wallet/withdraw'),
                          ),
                        ),
                        const Gap(AppSpacing.sm),
                        Expanded(
                          child: _OnPrimaryCardButton(
                            label: 'Banks',
                            icon: const Icon(Icons.account_balance, size: 18),
                            onPressed: () =>
                                context.push('/freelancer/wallet/banks'),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const Gap(AppSpacing.lg),
            Text('Recent activity', style: AppTypography.h3),
            const Gap(AppSpacing.sm),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _FilterChip(
                    label: 'All',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  const Gap(AppSpacing.xs),
                  _FilterChip(
                    label: 'Charge',
                    selected: _filter == 'charge',
                    onTap: () => setState(() => _filter = 'charge'),
                  ),
                  const Gap(AppSpacing.xs),
                  _FilterChip(
                    label: 'Transfer',
                    selected: _filter == 'transfer',
                    onTap: () => setState(() => _filter = 'transfer'),
                  ),
                  const Gap(AppSpacing.xs),
                  _FilterChip(
                    label: 'Withdraw',
                    selected: _filter == 'Withdrawal',
                    onTap: () => setState(() => _filter = 'Withdrawal'),
                  ),
                ],
              ),
            ),
            const Gap(AppSpacing.md),
            txAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                child: AppLoader(),
              ),
              error: (e, _) => AppErrorState(
                message: e is Failure ? e.message : e.toString(),
                onRetry: () => ref.invalidate(transactionsProvider(_filter)),
              ),
              data: (page) {
                if (page.items.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.xl),
                    child: AppEmptyState(
                      icon: Icons.receipt_long_outlined,
                      title: 'No transactions yet',
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final t in page.items) _TxRow(tx: t),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Outlined action on the primary (navy) balance card: light text and border.
class _OnPrimaryCardButton extends StatelessWidget {
  const _OnPrimaryCardButton({
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback onPressed;
  final Widget? icon;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        foregroundColor: Colors.white,
        side: BorderSide(color: Colors.white.withValues(alpha: 0.65)),
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        textStyle: AppTypography.labelMd,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[icon!, const Gap(AppSpacing.sm)],
          Text(label),
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
    );
  }
}

class _TxRow extends StatelessWidget {
  const _TxRow({required this.tx});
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
