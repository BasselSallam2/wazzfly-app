import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../../../core/theme/app_spacing.dart';
import '../../../../../../core/theme/components/app_button.dart';

class PublicProfileActions extends StatelessWidget {
  const PublicProfileActions({
    super.key,
    required this.profileUserId,
    required this.showWriteReview,
  });

  final String profileUserId;
  final bool showWriteReview;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppButton.primary(
          label: 'Message',
          icon: const Icon(Icons.chat_bubble_outline, size: 18),
          onPressed: () => context.push('/chats?with=$profileUserId'),
        ),
        const Gap(AppSpacing.sm),
        if (showWriteReview)
          AppButton.secondary(
            label: 'Write a review',
            icon: const Icon(Icons.star_border, size: 18),
            onPressed: () => context.push('/reviews/write/$profileUserId'),
          ),
      ],
    );
  }
}
