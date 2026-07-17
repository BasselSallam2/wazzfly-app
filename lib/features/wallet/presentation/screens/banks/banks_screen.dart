import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_card.dart';
import '../../../../../core/theme/components/app_dialog.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../data/dtos/wallet_dtos.dart';
import '../../controllers/wallet_providers.dart';

class BanksScreen extends ConsumerWidget {
  const BanksScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(banksProvider);
    return AppScaffold(
      appBar: const AppAppBar(title: 'Banks'),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/freelancer/wallet/banks/new'),
        icon: const Icon(Icons.add),
        label: const Text('Add bank'),
      ),
      body: async.when(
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
              body: 'Add a bank account to receive withdrawals.',
              ctaLabel: 'Add bank',
              onCta: () => context.push('/freelancer/wallet/banks/new'),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.lg),
            itemCount: banks.length,
            separatorBuilder: (_, __) => const Gap(AppSpacing.md),
            itemBuilder: (_, i) => _BankRow(bank: banks[i]),
          );
        },
      ),
    );
  }
}

class _BankRow extends ConsumerWidget {
  const _BankRow({required this.bank});
  final BankDto bank;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppCard(
      child: Row(
        children: [
          const Icon(Icons.account_balance, color: AppColors.primary),
          const Gap(AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bank.title,
                  style: AppTypography.bodyMd
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                Text(
                  bank.cardName,
                  style: AppTypography.bodySm.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                Text(bank.masked, style: AppTypography.bodySm),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () async {
              final ok = await AppDialog.confirm(
                context,
                title: 'Remove bank?',
                destructive: true,
                confirmLabel: 'Remove',
              );
              if (!ok) return;
              await ref.read(bankFormProvider.notifier).remove(bank.id);
            },
          ),
        ],
      ),
    );
  }
}

class AddBankScreen extends ConsumerStatefulWidget {
  const AddBankScreen({super.key});

  @override
  ConsumerState<AddBankScreen> createState() => _AddBankScreenState();
}

class _AddBankScreenState extends ConsumerState<AddBankScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _cardName = TextEditingController();
  final _cardNumber = TextEditingController();
  final _expire = TextEditingController();
  final _account = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _cardName.dispose();
    _cardNumber.dispose();
    _expire.dispose();
    _account.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    try {
      await ref.read(bankFormProvider.notifier).create(
            BankDto(
              id: '',
              title: _title.text.trim(),
              cardName: _cardName.text.trim(),
              cardnumber: _cardNumber.text.trim(),
              expireDate: _expire.text.trim(),
              accountNumber: _account.text.trim(),
            ),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bank added')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e is Failure ? e.message : e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final loading = ref.watch(bankFormProvider).isLoading;
    return AppScaffold(
      appBar: const AppAppBar(title: 'Add bank'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppTextField(
                label: 'Bank title',
                controller: _title,
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
              ),
              const Gap(AppSpacing.md),
              AppTextField(
                label: 'Cardholder name',
                controller: _cardName,
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
              ),
              const Gap(AppSpacing.md),
              AppTextField(
                label: 'Card number',
                controller: _cardNumber,
                keyboardType: TextInputType.number,
                validator: (v) =>
                    (v == null || v.trim().length < 4) ? 'Invalid' : null,
              ),
              const Gap(AppSpacing.md),
              AppTextField(
                label: 'Expire date',
                hint: 'MM/YY',
                controller: _expire,
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
              ),
              const Gap(AppSpacing.md),
              AppTextField(
                label: 'Account number / IBAN',
                controller: _account,
                validator: (v) => v!.trim().isEmpty ? 'Required' : null,
              ),
              const Gap(AppSpacing.xl),
              AppButton.primary(
                label: 'Save',
                loading: loading,
                onPressed: loading ? null : _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
