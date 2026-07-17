import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../controllers/tickets_providers.dart';
import 'widgets/tickets_list_tab.dart';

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
          for (final s in _statuses) TicketsListTab(params: TicketsListParams(status: s)),
        ],
      ),
    );
  }
}
