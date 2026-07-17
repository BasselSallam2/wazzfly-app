import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/error/failure.dart';
import '../../../../core/util/remote_media_url.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_button.dart';
import '../../../../core/theme/components/app_card.dart';
import '../../../../core/theme/components/app_states.dart';
import '../../../../core/widgets/app_app_bar.dart';
import '../../../../core/widgets/app_scaffold.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../../reviews/data/dtos/review_dtos.dart';
import '../../../reviews/presentation/controllers/reviews_providers.dart';
import '../../../reviews/presentation/widgets/star_rating.dart';
import '../controllers/profile_providers.dart';

String _publicFmtDate(dynamic v) {
  if (v == null) {
    return '';
  }
  if (v is DateTime) {
    return DateFormat.yMMMd().format(v);
  }
  final p = DateTime.tryParse(v.toString());
  if (p != null) {
    return DateFormat.yMMMd().format(p);
  }
  return v.toString();
}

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
          final avatarUrl = userImageUrlFromValue(u.image);
          return ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            AppCard(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: AppColors.surfaceContainerHigh,
                    backgroundImage: (avatarUrl?.isNotEmpty ?? false)
                        ? NetworkImage(avatarUrl!)
                        : null,
                    child: (avatarUrl?.isEmpty ?? true)
                        ? const Icon(
                            Icons.person,
                            size: 36,
                            color: AppColors.onSurfaceVariant,
                          )
                        : null,
                  ),
                  const Gap(AppSpacing.sm),
                  Text(u.name, style: AppTypography.h2),
                  Text(
                    u.type,
                    style: AppTypography.bodySm.copyWith(
                      color: AppColors.onSurfaceVariant,
                    ),
                  ),
                  if (u.bio?.isNotEmpty ?? false) ...[
                    const Gap(AppSpacing.md),
                    Text(u.bio!, textAlign: TextAlign.center),
                  ],
                  if (u.isFreelancer) ...[
                    const Gap(AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _Badge(
                          label: 'Rating',
                          value:
                              '${(u.rating ?? 0).toStringAsFixed(1)} ★',
                        ),
                        _Badge(
                          label: 'Reviews',
                          value: '${u.ratingCount ?? 0}',
                        ),
                        _Badge(
                          label: 'Done',
                          value: '${u.completedProjects ?? 0}',
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            if (u.isFreelancer && (u.skills?.isNotEmpty ?? false)) ...[
              const Gap(AppSpacing.lg),
              Text('Skills', style: AppTypography.h3),
              const Gap(AppSpacing.sm),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in u.skills!) Chip(label: Text(s)),
                ],
              ),
            ],
            if (u.isFreelancer && (u.certificates?.isNotEmpty ?? false)) ...[
              const Gap(AppSpacing.lg),
              Text('Certificates', style: AppTypography.h3),
              const Gap(AppSpacing.sm),
              for (final c in u.certificates!)
                Builder(
                  builder: (context) {
                    final cert = Map<String, dynamic>.from(c);
                    final title = (cert['title'] as String?)?.trim();
                    final hasTitle = title != null && title.isNotEmpty;
                    final imgUrl = certificateImageUrlFromMap(cert);
                    return AppCard(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (imgUrl != null)
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.network(
                                imgUrl,
                                width: 64,
                                height: 64,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const Icon(
                                  Icons.broken_image_outlined,
                                  size: 40,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            const Icon(
                              Icons.workspace_premium_outlined,
                              color: AppColors.primary,
                            ),
                          const Gap(AppSpacing.sm),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (hasTitle)
                                  Text(
                                    title,
                                    style: AppTypography.bodyMd.copyWith(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                if ((cert['issuer'] as String?)?.isNotEmpty ??
                                    false)
                                  Text(
                                    hasTitle
                                        ? 'Issuer: ${cert['issuer']}'
                                        : (cert['issuer'] as String?) ?? '',
                                    style: hasTitle
                                        ? null
                                        : AppTypography.bodyMd.copyWith(
                                            fontWeight: FontWeight.w600,
                                          ),
                                  ),
                                if (cert['issuedAt'] != null)
                                  Text(
                                    'Issued: ${_publicFmtDate(cert['issuedAt'])}',
                                    style: AppTypography.bodySm.copyWith(
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
            const Gap(AppSpacing.lg),
            if (me != null && me.id != u.id) ...[
              AppButton.primary(
                label: 'Message',
                icon: const Icon(Icons.chat_bubble_outline, size: 18),
                onPressed: () => context.push('/chats?with=${u.id}'),
              ),
              const Gap(AppSpacing.sm),
              if (me.isClient && u.isFreelancer)
                AppButton.secondary(
                  label: 'Write a review',
                  icon: const Icon(Icons.star_border, size: 18),
                  onPressed: () =>
                      context.push('/reviews/write/${u.id}'),
                ),
            ],
            if (u.isFreelancer) ...[
              const Gap(AppSpacing.lg),
              Text('Reviews', style: AppTypography.h3),
              const Gap(AppSpacing.sm),
              _ReviewsBlock(userId: u.id),
            ],
          ],
          );
        },
      ),
    );
  }
}

class _ReviewsBlock extends ConsumerWidget {
  const _ReviewsBlock({required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(reviewsForUserProvider(userId));
    return async.when(
      loading: () => const Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: AppLoader(),
      ),
      error: (e, _) => Text(
        'Couldn\'t load reviews',
        style: AppTypography.bodySm.copyWith(color: AppColors.error),
      ),
      data: (page) {
        if (page.items.isEmpty) {
          return Text(
            'No reviews yet.',
            style: AppTypography.bodySm.copyWith(
              color: AppColors.onSurfaceVariant,
            ),
          );
        }
        return Column(
          children: [
            for (final r in page.items) _ReviewTile(review: r),
          ],
        );
      },
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});
  final ReviewDto review;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 16,
                backgroundColor: AppColors.surfaceContainerHigh,
                backgroundImage: (review.reviewerImage?.isNotEmpty ?? false)
                    ? NetworkImage(review.reviewerImage!)
                    : null,
                child: (review.reviewerImage?.isEmpty ?? true)
                    ? const Icon(
                        Icons.person,
                        size: 16,
                        color: AppColors.onSurfaceVariant,
                      )
                    : null,
              ),
              const Gap(AppSpacing.sm),
              Expanded(
                child: Text(
                  review.reviewerName ?? 'Client',
                  style: AppTypography.bodyMd
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              StarRating(value: review.rating, size: 16),
            ],
          ),
          if (review.title.isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            Text(
              review.title,
              style: AppTypography.bodyMd.copyWith(fontWeight: FontWeight.w600),
            ),
          ],
          if (review.comment.isNotEmpty) ...[
            const Gap(AppSpacing.sm),
            Text(review.comment, style: AppTypography.bodySm),
          ],
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: AppTypography.h3.copyWith(color: AppColors.primary),
        ),
        Text(
          label,
          style: AppTypography.labelSm
              .copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}
