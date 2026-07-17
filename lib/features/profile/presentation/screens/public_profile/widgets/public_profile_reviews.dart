import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../../../core/theme/app_colors.dart';
import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/app_typography.dart';
import '../../../../../../core/theme/components/app_card.dart';
import '../../../../../../core/theme/components/app_states.dart';
import '../../../../../reviews/data/dtos/review_dtos.dart';
import '../../../../../reviews/presentation/controllers/reviews_providers.dart';
import '../../../../../reviews/presentation/widgets/star_rating.dart';

class PublicProfileReviewsSection extends ConsumerWidget {
  const PublicProfileReviewsSection({super.key, required this.userId});
  final String userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(reviewsForUserProvider(userId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Reviews', style: AppTypography.h3),
        const Gap(AppSpacing.sm),
        async.when(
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
                for (final r in page.items) PublicProfileReviewTile(review: r),
              ],
            );
          },
        ),
      ],
    );
  }
}

class PublicProfileReviewTile extends StatelessWidget {
  const PublicProfileReviewTile({super.key, required this.review});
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
