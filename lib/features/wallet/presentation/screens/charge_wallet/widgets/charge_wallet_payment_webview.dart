import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';

import '../../../../../../core/widgets/app_app_bar.dart';
import '../../../../../../core/widgets/app_scaffold.dart';

/// [redirectQuery] is the full return URL query (incl. MyFatoorah `PaymentId` / `Id`) for backend validation.
class ConfirmFromGateway {
  const ConfirmFromGateway({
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

class ChargeWalletPaymentWebView extends StatefulWidget {
  const ChargeWalletPaymentWebView({
    super.key,
    required this.url,
    required this.paymentId,
  });
  final String url;
  final String paymentId;

  @override
  State<ChargeWalletPaymentWebView> createState() =>
      _ChargeWalletPaymentWebViewState();
}

class _ChargeWalletPaymentWebViewState
    extends State<ChargeWalletPaymentWebView> {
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
      ConfirmFromGateway(ourPaymentId: ourId, redirectQuery: q),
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
