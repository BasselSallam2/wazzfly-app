import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/theme/components/app_status_chip.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/dtos/ticket_dtos.dart';
import '../controllers/tickets_providers.dart';

class TicketDetailsScreen extends ConsumerStatefulWidget {
  const TicketDetailsScreen({super.key, required this.id});
  final String id;

  @override
  ConsumerState<TicketDetailsScreen> createState() =>
      _TicketDetailsScreenState();
}

class _TicketDetailsScreenState extends ConsumerState<TicketDetailsScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    final ctrl = ref.read(ticketReplyProvider(widget.id).notifier);
    await ctrl.send(text);
    _input.clear();
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    final async = ref.watch(ticketByIdProvider(widget.id));
    final sending = ref.watch(ticketReplyProvider(widget.id)).isLoading;

    return AppScaffold(
      appBar: const AppAppBar(title: 'Ticket'),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () => ref.invalidate(ticketByIdProvider(widget.id)),
        ),
        data: (t) => Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                t.title,
                                style: AppTypography.h3,
                              ),
                            ),
                            AppStatusChip(t.status, dense: true),
                          ],
                        ),
                        const Gap(AppSpacing.xs),
                        Text(
                          'Type: ${t.type}',
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const Gap(AppSpacing.sm),
                        Text(
                          t.description,
                          style: AppTypography.bodyMd,
                        ),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.lg),
                  Text(
                    'Conversation',
                    style: AppTypography.bodyMd
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  const Gap(AppSpacing.sm),
                  if (t.messages.isEmpty)
                    Text(
                      'No replies yet.',
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    )
                  else
                    ...t.messages.map(
                      (m) => _ThreadMessage(
                        message: m,
                        isMine: me?.id != null && m.senderId == me!.id,
                      ),
                    ),
                ],
              ),
            ),
            if (t.status != 'closed')
              SafeArea(
                top: false,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    border: Border(
                      top: BorderSide(color: AppColors.outlineVariant),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _input,
                          minLines: 1,
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'Type a reply…',
                            filled: true,
                            fillColor: AppColors.surfaceContainerHigh,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(24),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ),
                      const Gap(AppSpacing.sm),
                      Material(
                        color: AppColors.primary,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: sending ? null : _send,
                          child: SizedBox(
                            width: 44,
                            height: 44,
                            child: sending
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.send, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ThreadMessage extends StatelessWidget {
  const _ThreadMessage({required this.message, required this.isMine});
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
