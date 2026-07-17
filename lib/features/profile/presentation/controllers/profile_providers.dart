import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../../../../shared/models/user.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/datasources/profile_remote_ds.dart';

final profileRemoteDsProvider = Provider<ProfileRemoteDs>(
  (ref) => ProfileRemoteDs(ref.watch(dioProvider)),
);

final publicProfileProvider =
    FutureProvider.autoDispose.family<UserDto, String>((ref, id) {
  return ref.watch(profileRemoteDsProvider).publicById(id);
});

/// Search freelancers by name and/or skills. Maps to `GET /user` with
/// `type=freelancer`, `searchBy=skills,name`, and `keyword`. When both name
/// and skill are set, results are filtered on the client for AND semantics.
class FreelancerSearchParams {
  const FreelancerSearchParams({this.nameQuery, this.skillQuery});

  static const none = FreelancerSearchParams();

  final String? nameQuery;
  final String? skillQuery;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is FreelancerSearchParams &&
          other.nameQuery == nameQuery &&
          other.skillQuery == skillQuery;

  @override
  int get hashCode => Object.hash(nameQuery, skillQuery);
}

final freelancerSearchProvider = FutureProvider.autoDispose
    .family<Paginated<UserDto>, FreelancerSearchParams>(
  (ref, params) async {
    final ds = ref.watch(profileRemoteDsProvider);
    final n = params.nameQuery?.trim() ?? '';
    final s = params.skillQuery?.trim() ?? '';
    final q = Q().sort('-createdAt').limit(50);

    if (n.isEmpty && s.isEmpty) {
      return ds.listFreelancers(query: q);
    }
    if (n.isNotEmpty && s.isEmpty) {
      q.searchBy('skills,name').filter('keyword', n);
    } else if (s.isNotEmpty && n.isEmpty) {
      q.searchBy('skills,name').filter('keyword', s);
    } else {
      q.searchBy('skills,name').filter('keyword', n);
    }
    var page = await ds.listFreelancers(query: q);
    if (n.isNotEmpty && s.isNotEmpty) {
      final nl = n.toLowerCase();
      final sl = s.toLowerCase();
      final filtered = page.items.where((u) {
        final nameMatch = u.name.toLowerCase().contains(nl) ||
            u.email.toLowerCase().contains(nl);
        final skillMatch = u.skills?.any(
              (k) => k.toLowerCase().contains(sl),
            ) ??
            false;
        return nameMatch && skillMatch;
      }).toList();
      final t = filtered.length;
      return Paginated<UserDto>(
        items: filtered,
        page: 1,
        limit: t == 0 ? 20 : t,
        total: t,
      );
    }
    return page;
  },
);

class EditProfileController extends AutoDisposeAsyncNotifier<void> {
  late final ProfileRemoteDs _ds;

  @override
  Future<void> build() async {
    _ds = ref.watch(profileRemoteDsProvider);
  }

  Future<UserDto> save(Map<String, dynamic> patch) async {
    state = const AsyncLoading();
    final updated = await _ds.updateMe(patch);
    state = const AsyncData(null);
    await ref.read(authControllerProvider.notifier).refreshMe();
    return updated;
  }
}

final editProfileProvider =
    AutoDisposeAsyncNotifierProvider<EditProfileController, void>(
  EditProfileController.new,
);
