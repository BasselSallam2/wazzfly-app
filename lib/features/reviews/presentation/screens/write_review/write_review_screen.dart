import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/theme/app_spacing.dart';
import '../../../../../core/theme/app_typography.dart';
import '../../../../../core/theme/components/app_button.dart';
import '../../../../../core/theme/components/app_text_field.dart';
import '../../../../../core/widgets/app_app_bar.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../data/dtos/review_dtos.dart';
import '../../controllers/reviews_providers.dart';
import '../../widgets/star_rating.dart';

class WriteReviewScreen extends ConsumerStatefulWidget {
  const WriteReviewScreen({super.key, required this.userId});
  final String userId;

  @override
  ConsumerState<WriteReviewScreen> createState() => _WriteReviewScreenState();
}

class _WriteReviewScreenState extends ConsumerState<WriteReviewScreen> {
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _comment = TextEditingController();
  int _rating = 5;

  @override
  void dispose() {
    _title.dispose();
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_rating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please pick a rating')),
      );
      return;
    }
    final ctrl = ref.read(reviewFormProvider.notifier);
    try {
      await ctrl.create(
        CreateReviewRequest(
          user: widget.userId,
          stars: _rating,
          title: _title.text.trim(),
          description: _comment.text.trim(),
        ),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Thanks for your review!')),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to send review: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final saving = ref.watch(reviewFormProvider).isLoading;

    return AppScaffold(
      appBar: const AppAppBar(title: 'Write a review'),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text('Rating', style: AppTypography.labelMd),
            const Gap(AppSpacing.sm),
            Center(
              child: StarRating(
                value: _rating,
                size: 36,
                onChanged: (v) => setState(() => _rating = v),
              ),
            ),
            const Gap(AppSpacing.lg),
            AppTextField(
              label: 'Title',
              controller: _title,
              hint: 'Short summary of your experience',
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Title is required'
                  : (v.trim().length > 120 ? 'Keep it under 120 characters' : null),
            ),
            const Gap(AppSpacing.md),
            AppTextField(
              label: 'Comment',
              controller: _comment,
              maxLines: 6,
              minLines: 4,
              hint: 'Share details about your experience',
              validator: (v) => (v == null || v.trim().length < 5)
                  ? 'Tell us a bit more'
                  : null,
            ),
            const Gap(AppSpacing.xl),
            AppButton.primary(
              label: saving ? 'Posting…' : 'Post review',
              onPressed: saving ? null : _submit,
            ),
            const Gap(AppSpacing.md),
            Text(
              'Reviews are public and will appear on the freelancer\'s profile.',
              style: AppTypography.bodySm.copyWith(
                color: AppColors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
