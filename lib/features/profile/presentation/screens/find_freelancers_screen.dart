import 'dart:async' show Timer;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/util/remote_media_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_button.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/theme/components/app_text_field.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../chat/presentation/controllers/chats_providers.dart';
import '../../../projects/presentation/controllers/projects_providers.dart';
import '../controllers/profile_providers.dart';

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
          child: Consumer(
            builder: (context, ref, _) {
              final async = ref.watch(
                projectsListProvider(
                  ProjectsListParams(client: meId),
                ),
              );
              return Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: async.when(
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.all(AppSpacing.xl),
                      child: AppLoader(),
                    ),
                  ),
                  error: (e, _) => Text(
                    e is Failure ? e.message : e.toString(),
                    style: AppTypography.bodySm.copyWith(color: AppColors.error),
                  ),
                  data: (page) {
                    if (page.items.isEmpty) {
                      return const Text('Create a project first.');
                    }
                    return ConstrainedBox(
                      constraints: BoxConstraints(
                        maxHeight: MediaQuery.of(ctx).size.height * 0.5,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('Assign to project', style: AppTypography.h3),
                          const Gap(AppSpacing.md),
                          Flexible(
                            child: ListView(
                              shrinkWrap: true,
                              children: [
                                for (final p in page.items)
                                  ListTile(
                                    title: Text(
                                      p.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    subtitle: Text(
                                      p.status,
                                      style: AppTypography.bodySm.copyWith(
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                    onTap: () {
                                      Navigator.of(ctx).pop();
                                      context.push(
                                        '/client/projects/${p.id}/assign',
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          ),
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
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.lg,
              AppSpacing.sm,
            ),
            child: AppTextField(
              label: 'Name',
              controller: _name,
              hint: 'Search by name or email',
              prefix: const Icon(Icons.person_search),
              onChanged: (_) => _scheduleSearch(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.md,
            ),
            child: AppTextField(
              label: 'Skills',
              controller: _skill,
              hint: 'e.g. Flutter, design',
              prefix: const Icon(Icons.psychology_outlined),
              onChanged: (_) => _scheduleSearch(),
            ),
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
                    final avatarUrl = userImageUrlFromValue(u.image);
                    final isConnected = me.connects?.contains(u.id) ?? false;
                    return AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 26,
                                backgroundColor:
                                    AppColors.surfaceContainerHigh,
                                backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                                    ? NetworkImage(avatarUrl!)
                                    : null,
                                child: (avatarUrl?.isEmpty ?? true)
                                    ? const Icon(
                                        Icons.person,
                                        color: AppColors.onSurfaceVariant,
                                      )
                                    : null,
                              ),
                              const Gap(AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      u.name,
                                      style: AppTypography.bodyMd
                                          .copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    if (u.bio?.isNotEmpty ?? false) ...[
                                      const Gap(4),
                                      Text(
                                        u.bio!,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: AppTypography.bodySm.copyWith(
                                          color: AppColors.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                    if ((u.skills?.isNotEmpty ?? false)) ...[
                                      const Gap(AppSpacing.xs),
                                      Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: [
                                          for (final s in u.skills!.take(6))
                                            Chip(
                                              label: Text(
                                                s,
                                                style: AppTypography.labelSm,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Gap(AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.sm,
                            children: [
                              AppButton.tertiary(
                                label: 'Profile',
                                icon: const Icon(Icons.open_in_new, size: 16),
                                onPressed: () =>
                                    context.push('/profile/${u.id}'),
                              ),
                              AppButton.tertiary(
                                label: 'Chat',
                                icon: const Icon(
                                  Icons.chat_bubble_outline,
                                  size: 16,
                                ),
                                onPressed: () => _openChat(u.id),
                              ),
                              AppButton.tertiary(
                                label: 'Assign',
                                icon: const Icon(
                                  Icons.person_add_alt_1,
                                  size: 16,
                                ),
                                onPressed: _openAssignProjectPicker,
                              ),
                              AppButton.tertiary(
                                label: isConnected ? 'Unconnect' : 'Connect',
                                icon: Icon(
                                  isConnected
                                      ? Icons.link_off
                                      : Icons.link,
                                  size: 16,
                                ),
                                onPressed: () => _toggleConnect(u.id),
                              ),
                            ],
                          ),
                        ],
                      ),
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
