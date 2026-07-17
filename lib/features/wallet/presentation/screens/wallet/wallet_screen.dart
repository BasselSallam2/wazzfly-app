import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_money_text.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../controllers/wallet_providers.dart';
import 'widgets/wallet_filter_chip.dart';
import 'widgets/wallet_on_primary_card_button.dart';
import 'widgets/wallet_tx_row.dart';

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
                          child: WalletOnPrimaryCardButton(
                            label: 'Charge',
                            icon: const Icon(Icons.add, size: 18),
                            onPressed: () =>
                                context.push('/client/wallet/charge'),
                          ),
                        ),
                      if (widget.role == 'freelancer') ...[
                        Expanded(
                          child: WalletOnPrimaryCardButton(
                            label: 'Withdraw',
                            icon: const Icon(Icons.upload, size: 18),
                            onPressed: () =>
                                context.push('/freelancer/wallet/withdraw'),
                          ),
                        ),
                        const Gap(AppSpacing.sm),
                        Expanded(
                          child: WalletOnPrimaryCardButton(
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
                  WalletFilterChip(
                    label: 'All',
                    selected: _filter == null,
                    onTap: () => setState(() => _filter = null),
                  ),
                  const Gap(AppSpacing.xs),
                  WalletFilterChip(
                    label: 'Charge',
                    selected: _filter == 'charge',
                    onTap: () => setState(() => _filter = 'charge'),
                  ),
                  const Gap(AppSpacing.xs),
                  WalletFilterChip(
                    label: 'Transfer',
                    selected: _filter == 'transfer',
                    onTap: () => setState(() => _filter = 'transfer'),
                  ),
                  const Gap(AppSpacing.xs),
                  WalletFilterChip(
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
                    for (final t in page.items) WalletTxRow(tx: t),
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
