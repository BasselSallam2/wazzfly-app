import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../core/error/failure.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/components/app_states.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../auth/presentation/controllers/auth_controller.dart';
import '../../controllers/profile_providers.dart';
import 'widgets/public_profile_actions.dart';
import 'widgets/public_profile_certificates.dart';
import 'widgets/public_profile_header.dart';
import 'widgets/public_profile_reviews.dart';
import 'widgets/public_profile_skills.dart';

class PublicProfileScreen extends ConsumerWidget {
  const PublicProfileScreen({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(authControllerProvider).valueOrNull?.user;
    final async = ref.watch(publicProfileProvider(userId));

    return AppScaffold(
      appBar: const AppAppBar(title: 'Profile'),
      body: async.when(
        loading: () => const AppLoader(),
        error: (e, _) => AppErrorState(
          message: e is Failure ? e.message : e.toString(),
          onRetry: () => ref.invalidate(publicProfileProvider(userId)),
        ),
        data: (u) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              PublicProfileHeader(user: u),
              if (u.isFreelancer && (u.skills?.isNotEmpty ?? false)) ...[
                const Gap(AppSpacing.lg),
                PublicProfileSkills(skills: u.skills!),
              ],
              if (u.isFreelancer && (u.certificates?.isNotEmpty ?? false)) ...[
                const Gap(AppSpacing.lg),
                PublicProfileCertificates(certificates: u.certificates!),
              ],
              const Gap(AppSpacing.lg),
              if (me != null && me.id != u.id) ...[
                PublicProfileActions(
                  profileUserId: u.id,
                  showWriteReview: me.isClient && u.isFreelancer,
                ),
              ],
              if (u.isFreelancer) ...[
                const Gap(AppSpacing.lg),
                PublicProfileReviewsSection(userId: u.id),
              ],
            ],
          );
        },
      ),
    );
  }
}
