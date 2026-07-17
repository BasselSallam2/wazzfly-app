import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_button.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_money_text.dart';
import '../../../../core/theme/components/app_text_field.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../controllers/wallet_providers.dart';

/// [initialAmount] — e.g. shortfall (required total − current wallet) when deep-linked from create project.
class ChargeWalletScreen extends ConsumerStatefulWidget {
  const ChargeWalletScreen({super.key, this.initialAmount});

  final num? initialAmount;

  @override
  ConsumerState<ChargeWalletScreen> createState() => _ChargeWalletScreenState();
}

String _defaultChargeFieldText([num? initialAmount]) {
  if (initialAmount != null && initialAmount > 0) {
    return initialAmount.toStringAsFixed(3);
  }
  return '10';
}

class _ChargeWalletScreenState extends ConsumerState<ChargeWalletScreen> {
  late final TextEditingController _amount;
  bool _busy = false;
  String? _err;

  num get _amountNum => num.tryParse(_amount.text) ?? 0;

  @override
  void initState() {
    super.initState();
    _amount = TextEditingController(
      text: _defaultChargeFieldText(widget.initialAmount),
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  Future<void> _continue(num clientTax) async {
    if (_amountNum <= 0) return;
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      final res =
          await ref.read(chargeWalletProvider.notifier).charge(_amountNum);
      if (!mounted) return;
      final done = await Navigator.of(context).push<_ConfirmFromGateway>(
        MaterialPageRoute(
          builder: (_) => _PaymentWebView(
            url: res.paymentUrl,
            paymentId: res.paymentId,
          ),
        ),
      );
      if (done == null) {
        if (mounted) setState(() => _busy = false);
        return;
      }
      await ref.read(chargeWalletProvider.notifier).confirm(
            done.ourPaymentId,
            redirectQuery: done.redirectQuery,
          );
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          icon: const Icon(
            Icons.check_circle_rounded,
            color: AppColors.success,
            size: 56,
          ),
          title: Text(
            'Payment successful',
            style: AppTypography.h2.copyWith(fontSize: 20),
            textAlign: TextAlign.center,
          ),
          content: Text(
            'Your wallet has been credited. You can use this balance to fund your projects.',
            style: AppTypography.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            AppButton.primary(
              label: 'View wallet',
              expand: false,
              onPressed: () {
                Navigator.of(dialogContext).pop();
                if (context.mounted) {
                  context.go('/client/wallet');
                }
              },
            ),
          ],
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _err = e is Failure ? e.message : e.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = ref.watch(settingsProvider);

    return AppScaffold(
      appBar: const AppAppBar(title: 'Charge wallet'),
      body: settings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Text(
            'Could not load tax settings: ${e is Failure ? e.message : e.toString()}',
          ),
        ),
        data: (s) {
          final clientTax = s.clientTax;
          final realPaid = _amountNum + (_amountNum * clientTax / 100);
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Top up your wallet to fund projects.',
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurfaceVariant,
                  ),
                ),
                const Gap(AppSpacing.lg),
                AppTextField(
                  label: 'Amount (KWD)',
                  controller: _amount,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,3}'),
                    ),
                  ],
                  onChanged: (_) => setState(() {}),
                ),
                const Gap(AppSpacing.md),
                AppCard(
                  child: Column(
                    children: [
                      _Row(
                        label: 'Amount',
                        value: AppMoneyText(_amountNum),
                      ),
                      const Divider(),
                      _Row(
                        label: 'Tax (${clientTax.toString()}%)',
                        value: AppMoneyText(
                          _amountNum * clientTax / 100,
                        ),
                      ),
                      const Divider(),
                      _Row(
                        label: 'You will be charged',
                        value: AppMoneyText(
                          realPaid,
                          style: AppTypography.bodyMd
                              .copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                ),
                if (_err != null) ...[
                  const Gap(AppSpacing.md),
                  Text(
                    _err!,
                    style:
                        AppTypography.bodySm.copyWith(color: AppColors.error),
                  ),
                ],
                const Gap(AppSpacing.xl),
                AppButton.primary(
                  label: 'Continue to payment',
                  loading: _busy,
                  onPressed: _busy || _amountNum <= 0
                      ? null
                      : () => _continue(clientTax),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// [redirectQuery] is the full return URL query (incl. MyFatoorah `PaymentId` / `Id`) for backend validation.
class _ConfirmFromGateway {
  const _ConfirmFromGateway({
    required this.ourPaymentId,
    this.redirectQuery,
  });
  final String ourPaymentId;
  final Map<String, String>? redirectQuery;
}

bool _isMongoId(String s) {
  if (s.length != 24) return false;
  return RegExp(r'^[0-9a-fA-F]{24}$').hasMatch(s);
}

String _ourPaymentIdFromConfirmUri(Uri uri, String createdPaymentId) {
  final c = uri.queryParameters['chargeId'];
  if (c != null && c.isNotEmpty && _isMongoId(c)) return c;
  for (final e in uri.queryParametersAll.entries) {
    if (e.key.toLowerCase() == 'chargeid' && e.value.isNotEmpty) {
      final v = e.value.first;
      if (_isMongoId(v)) return v;
    }
  }
  final p = uri.queryParameters['paymentId'];
  if (p != null && p.isNotEmpty && _isMongoId(p) && p == createdPaymentId) {
    return p;
  }
  return createdPaymentId;
}

Map<String, String> _queryMapFromUri(Uri uri) {
  final m = <String, String>{};
  for (final e in uri.queryParametersAll.entries) {
    if (e.value.isNotEmpty) m[e.key] = e.value.first;
  }
  return m;
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final Widget value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTypography.bodyMd
                .copyWith(color: AppColors.onSurfaceVariant),
          ),
          value,
        ],
      ),
    );
  }
}

class _PaymentWebView extends StatefulWidget {
  const _PaymentWebView({required this.url, required this.paymentId});
  final String url;
  final String paymentId;

  @override
  State<_PaymentWebView> createState() => _PaymentWebViewState();
}

class _PaymentWebViewState extends State<_PaymentWebView> {
  double _progress = 0;
  bool _popped = false;

  /// Let the return URL [GET] complete first so the server can verify with MyFatoorah.
  /// Prefer `chargeId` from the callback; only use `paymentId` when it is a 24-char hex id
  /// (MyFatoorah may reuse `paymentId` for a numeric gateway id).
  void _onConfirmUrlLoadDone(Uri? uri) {
    if (_popped || uri == null) return;
    if (!uri.path.contains('/payment/charge-wallet/confirm')) return;
    _popped = true;
    final ourId = _ourPaymentIdFromConfirmUri(uri, widget.paymentId);
    final q = _queryMapFromUri(uri);
    if (!mounted) return;
    Navigator.of(context).pop(
      _ConfirmFromGateway(ourPaymentId: ourId, redirectQuery: q),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppAppBar(
        title: 'Payment',
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Column(
        children: [
          if (_progress < 1)
            LinearProgressIndicator(value: _progress),
          Expanded(
            child: InAppWebView(
              initialUrlRequest: URLRequest(url: WebUri(widget.url)),
              onProgressChanged: (_, p) =>
                  setState(() => _progress = p / 100.0),
              onLoadStop: (controller, uri) {
                if (uri != null) _onConfirmUrlLoadDone(uri);
              },
              shouldOverrideUrlLoading: (controller, action) async {
                // Do not pop here — the request would not finish yet and confirm would get wrong/empty data.
                return NavigationActionPolicy.ALLOW;
              },
            ),
          ),
        ],
      ),
    );
  }
}
