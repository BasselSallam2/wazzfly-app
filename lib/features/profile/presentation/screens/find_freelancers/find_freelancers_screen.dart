import 'dart:async' show Timer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../../../chat/presentation/controllers/chats_providers.dart';
import '../../controllers/profile_providers.dart';
import 'widgets/assign_project_picker_sheet.dart';
import 'widgets/find_freelancers_filters.dart';
import 'widgets/find_freelancers_list_item.dart';

class FindFreelancersScreen extends ConsumerStatefulWidget {
  const FindFreelancersScreen({super.key});

  @override
  ConsumerState<FindFreelancersScreen> createState() =>
      _FindFreelancersScreenState();
}

class _FindFreelancersScreenState extends ConsumerState<FindFreelancersScreen> {
  final _name = TextEditingController();
  final _skill = TextEditingController();
  Timer? _debounce;
  String? _nameQ;
  String? _skillQ;

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _skill.dispose();
    super.dispose();
  }

  void _scheduleSearch() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _nameQ = _name.text.trim().isEmpty ? null : _name.text.trim();
        _skillQ = _skill.text.trim().isEmpty ? null : _skill.text.trim();
      });
    });
  }

  FreelancerSearchParams get _params => FreelancerSearchParams(
        nameQuery: _nameQ,
        skillQuery: _skillQ,
      );

  Future<void> _toggleConnect(String userId) async {
    final me = ref.read(authControllerProvider).valueOrNull?.user;
    if (me == null) {
      return;
    }
    final isConnected = me.connects?.contains(userId) ?? false;
    try {
      if (isConnected) {
        await ref.read(profileRemoteDsProvider).removeConnect(userId);
      } else {
        await ref.read(profileRemoteDsProvider).addConnect(userId);
      }
      await ref.read(authControllerProvider.notifier).refreshMe();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isConnected ? 'Removed from connects' : 'Added to connects',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is Failure ? e.message : e.toString()),
          ),
        );
      }
    }
  }

  Future<void> _openChat(String userId) async {
    try {
      final chat = await ref.read(openChatProvider.notifier).openWith(userId);
      if (mounted) {
        await context.push('/client/chats/${chat.id}');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is Failure ? e.message : e.toString()),
          ),
        );
      }
    }
  }

  void _openAssignProjectPicker() {
    final meId = ref.read(authControllerProvider).valueOrNull?.user?.id;
    if (meId == null) {
      return;
    }
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: AssignProjectPickerSheet(clientId: meId),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    final async = ref.watch(freelancerSearchProvider(_params));

    if (me == null) {
      return const AppScaffold(
        appBar: AppAppBar(title: 'Freelancers'),
        body: AppLoader(),
      );
    }

    return AppScaffold(
      appBar: const AppAppBar(title: 'Freelancers'),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FindFreelancersFilters(
            nameController: _name,
            skillController: _skill,
            onChanged: _scheduleSearch,
          ),
          Expanded(
            child: async.when(
              loading: () => const AppLoader(),
              error: (e, _) => AppErrorState(
                message: e is Failure ? e.message : e.toString(),
                onRetry: () => ref.invalidate(freelancerSearchProvider(_params)),
              ),
              data: (page) {
                if (page.items.isEmpty) {
                  return const AppEmptyState(
                    icon: Icons.groups_outlined,
                    title: 'No freelancers found',
                    body: 'Try different name or skills.',
                  );
                }
                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.lg,
                    0,
                    AppSpacing.lg,
                    AppSpacing.xxl,
                  ),
                  itemCount: page.items.length,
                  separatorBuilder: (_, __) => const Gap(AppSpacing.sm),
                  itemBuilder: (_, i) {
                    final u = page.items[i];
                    if (u.id == me.id) {
                      return const SizedBox.shrink();
                    }
                    final isConnected = me.connects?.contains(u.id) ?? false;
                    return FindFreelancersListItem(
                      user: u,
                      isConnected: isConnected,
                      onOpenProfile: () => context.push('/profile/${u.id}'),
                      onOpenChat: () => _openChat(u.id),
                      onAssign: _openAssignProjectPicker,
                      onToggleConnect: () => _toggleConnect(u.id),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
