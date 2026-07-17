import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_card.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/theme/components/app_status_chip.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../controllers/tickets_providers.dart';
import 'widgets/ticket_reply_composer.dart';
import 'widgets/ticket_thread_message.dart';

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
                      (m) => TicketThreadMessage(
                        message: m,
                        isMine: me?.id != null && m.senderId == me!.id,
                      ),
                    ),
                ],
              ),
            ),
            if (t.status != 'closed')
              TicketReplyComposer(
                controller: _input,
                sending: sending,
                onSend: _send,
              ),
          ],
        ),
      ),
    );
  }
}
