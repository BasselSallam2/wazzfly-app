import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../data/dtos/ticket_dtos.dart';

class TicketThreadMessage extends StatelessWidget {
  const TicketThreadMessage({super.key, required this.message, required this.isMine});
  final TicketMessageDto message;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.82,
        ),
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: isMine
              ? AppColors.primary
              : AppColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: isMine
              ? null
              : Border.all(color: AppColors.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment:
              isMine ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          children: [
            if (message.senderName != null)
              Text(
                message.senderName!,
                style: AppTypography.labelSm.copyWith(
                  color: isMine
                      ? Colors.white.withValues(alpha: 0.85)
                      : AppColors.onSurfaceVariant,
                ),
              ),
            Text(
              message.text,
              style: AppTypography.bodyMd.copyWith(
                color: isMine ? Colors.white : AppColors.onSurface,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              _fmt(message.createdAt),
              style: AppTypography.labelSm.copyWith(
                color: isMine
                    ? Colors.white.withValues(alpha: 0.7)
                    : AppColors.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _fmt(String iso) {
    if (iso.isEmpty) return '';
    try {
      return DateFormat.yMMMd().add_jm().format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return '';
    }
  }
}
