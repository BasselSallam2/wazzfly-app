import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_card.dart';
import '../../../../../core/theme/components/app_money_text.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../../data/dtos/wallet_dtos.dart';
import '../../controllers/wallet_providers.dart';

class WithdrawScreen extends ConsumerStatefulWidget {
  const WithdrawScreen({super.key});

  @override
  ConsumerState<WithdrawScreen> createState() => _WithdrawScreenState();
}

class _WithdrawScreenState extends ConsumerState<WithdrawScreen> {
  final _amount = TextEditingController();
  BankDto? _bank;
  String? _err;

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final amt = num.tryParse(_amount.text) ?? 0;
    if (amt <= 0 || _bank == null) return;
    try {
      await ref
          .read(withdrawProvider.notifier)
          .withdraw(amount: amt, bankId: _bank!.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Withdrawal requested')),
      );
      context.pop();
    } catch (e) {
      setState(() => _err = e is Failure ? e.message : e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    final banksAsync = ref.watch(banksProvider);
    final loading = ref.watch(withdrawProvider).isLoading;
    if (me == null) {
      return const AppScaffold(
        appBar: AppAppBar(title: 'Withdraw'),
        body: AppLoader(),
      );
    }

    return AppScaffold(
      appBar: const AppAppBar(title: 'Withdraw'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppCard(
              child: Row(
                children: [
                  const Icon(
                    Icons.account_balance_wallet,
                    color: AppColors.primary,
                  ),
                  const Gap(AppSpacing.sm),
                  Text('Available: ', style: AppTypography.bodyMd),
                  AppMoneyText(
                    me.balance ?? 0,
                    style: AppTypography.bodyMd
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
            const Gap(AppSpacing.md),
            AppTextField(
              label: 'Amount (KWD)',
              controller: _amount,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,3}')),
              ],
            ),
            const Gap(AppSpacing.lg),
            Text('Destination bank', style: AppTypography.h3),
            const Gap(AppSpacing.sm),
            banksAsync.when(
              loading: () => const AppLoader(),
              error: (e, _) => AppErrorState(
                message: e is Failure ? e.message : e.toString(),
                onRetry: () => ref.invalidate(banksProvider),
              ),
              data: (banks) {
                if (banks.isEmpty) {
                  return AppEmptyState(
                    icon: Icons.account_balance_outlined,
                    title: 'No banks linked',
                    ctaLabel: 'Add bank',
                    onCta: () =>
                        context.push('/freelancer/wallet/banks/new'),
                  );
                }
                return RadioGroup<BankDto>(
                  groupValue: _bank,
                  onChanged: (v) => setState(() => _bank = v),
                  child: Column(
                    children: [
                      for (final b in banks)
                        RadioListTile<BankDto>(
                          contentPadding: EdgeInsets.zero,
                          value: b,
                          title: Text(b.title),
                          subtitle: Text(b.masked),
                        ),
                    ],
                  ),
                );
              },
            ),
            if (_err != null) ...[
              const Gap(AppSpacing.md),
              Text(
                _err!,
                style: AppTypography.bodySm.copyWith(color: AppColors.error),
              ),
            ],
            const Gap(AppSpacing.xl),
            AppButton.primary(
              label: 'Request withdrawal',
              loading: loading,
              onPressed: loading || _bank == null ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
