import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../app_typography.dart';

class AppMoneyText extends StatelessWidget {
  const AppMoneyText(
    this.amount, {
    super.key,
    this.currency = 'KWD',
    this.style,
    this.signed = false,
    this.color,
  });

  final num amount;
  final String currency;
  final TextStyle? style;
  final bool signed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(
      locale: Localizations.localeOf(context).toString(),
      symbol: '$currency ',
      decimalDigits: 3,
    );
    final str = signed && amount > 0 ? '+${fmt.format(amount)}' : fmt.format(amount);
    return Text(
      str,
      style: (style ?? AppTypography.bodyMd).copyWith(color: color),
    );
  }
}
