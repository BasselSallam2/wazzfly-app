import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../../data/datasources/reviews_remote_ds.dart';
import '../../data/dtos/review_dtos.dart';

final reviewsRemoteDsProvider = Provider<ReviewsRemoteDs>(
  (ref) => ReviewsRemoteDs(ref.watch(dioProvider)),
);

final reviewsForUserProvider = FutureProvider.autoDispose
    .family<Paginated<ReviewDto>, String>((ref, userId) {
  return ref
      .watch(reviewsRemoteDsProvider)
      .listForUser(userId, query: Q().sort('-createdAt').limit(50));
});

class ReviewFormController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<ReviewDto> create(CreateReviewRequest body) async {
    state = const AsyncLoading();
    final res = await ref.read(reviewsRemoteDsProvider).create(body);
    state = const AsyncData(null);
    ref.invalidate(reviewsForUserProvider(body.user));
    return res;
  }

  Future<ReviewDto> editReview({
    required String id,
    required String userId,
    int? stars,
    String? title,
    String? description,
  }) async {
    state = const AsyncLoading();
    final res = await ref.read(reviewsRemoteDsProvider).update(
          id,
          stars: stars,
          title: title,
          description: description,
        );
    state = const AsyncData(null);
    ref.invalidate(reviewsForUserProvider(userId));
    return res;
  }

  Future<void> remove({required String id, required String userId}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(reviewsRemoteDsProvider).delete(id);
      ref.invalidate(reviewsForUserProvider(userId));
    });
  }
}

final reviewFormProvider =
    AutoDisposeAsyncNotifierProvider<ReviewFormController, void>(
  ReviewFormController.new,
);
