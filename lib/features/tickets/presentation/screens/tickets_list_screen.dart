import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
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
import '../controllers/tickets_providers.dart';

class TicketsListScreen extends ConsumerStatefulWidget {
  const TicketsListScreen({super.key});

  @override
  ConsumerState<TicketsListScreen> createState() => _TicketsListScreenState();
}

class _TicketsListScreenState extends ConsumerState<TicketsListScreen>
    with SingleTickerProviderStateMixin {
  static const _statuses = [null, 'pending', 'closed'];
  static const _labels = ['All', 'Pending', 'Closed'];

  late final TabController _tab =
      TabController(length: _statuses.length, vsync: this);

  @override
  void dispose() {
    _tab.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      appBar: AppAppBar(
        title: 'Support tickets',
        bottom: TabBar(
          controller: _tab,
          tabs: [for (final l in _labels) Tab(text: l)],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/tickets/new'),
        icon: const Icon(Icons.add),
        label: const Text('New ticket'),
      ),
      body: TabBarView(
        controller: _tab,
        children: [
          for (final s in _statuses) _TicketsList(params: TicketsListParams(status: s)),
        ],
      ),
    );
  }
}

class _TicketsList extends ConsumerWidget {
  const _TicketsList({required this.params});
  final TicketsListParams params;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(ticketsListProvider(params));
    return async.when(
      loading: () => const AppLoader(),
      error: (e, _) => AppErrorState(
        message: e is Failure ? e.message : e.toString(),
        onRetry: () => ref.invalidate(ticketsListProvider(params)),
      ),
      data: (page) {
        if (page.items.isEmpty) {
          return const AppEmptyState(
            icon: Icons.support_agent_outlined,
            title: 'No tickets yet',
            body: 'Open a ticket if you need help with a project or payment.',
          );
        }
        return RefreshIndicator(
          onRefresh: () async => ref.invalidate(ticketsListProvider(params)),
          child: ListView.separated(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.md,
              AppSpacing.lg,
              AppSpacing.xxl,
            ),
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: page.items.length,
            separatorBuilder: (_, __) => const Gap(AppSpacing.md),
            itemBuilder: (_, i) {
              final t = page.items[i];
              return AppCard(
                onTap: () => context.push('/tickets/${t.id}'),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            t.title,
                            style: AppTypography.bodyMd
                                .copyWith(fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const Gap(AppSpacing.sm),
                        AppStatusChip(t.status, dense: true),
                      ],
                    ),
                    const Gap(AppSpacing.xs),
                    Text(
                      t.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.bodySm.copyWith(
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const Gap(AppSpacing.sm),
                    Row(
                      children: [
                        const Icon(
                          Icons.flag_outlined,
                          size: 14,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const Gap(AppSpacing.xs),
                        Text(
                          t.type,
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                        const Spacer(),
                        Text(
                          _fmt(t.createdAt),
                          style: AppTypography.labelSm.copyWith(
                            color: AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  String _fmt(String iso) {
    if (iso.isEmpty) return '';
    try {
      return DateFormat.yMMMd().format(DateTime.parse(iso).toLocal());
    } catch (_) {
      return '';
    }
  }
}
