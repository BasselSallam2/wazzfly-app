import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../../data/datasources/tickets_remote_ds.dart';
import '../../data/dtos/ticket_dtos.dart';

final ticketsRemoteDsProvider = Provider<TicketsRemoteDs>(
  (ref) => TicketsRemoteDs(ref.watch(dioProvider)),
);

@immutable
class TicketsListParams {
  const TicketsListParams({this.status});
  final String? status;

  @override
  bool operator ==(Object other) =>
      other is TicketsListParams && other.status == status;
  @override
  int get hashCode => status.hashCode;
}

final ticketsListProvider = FutureProvider.autoDispose
    .family<Paginated<TicketDto>, TicketsListParams>((ref, p) async {
  final q = Q().sort('-createdAt').limit(50);
  if (p.status != null) q.filter('status', p.status!);
  return ref.watch(ticketsRemoteDsProvider).list(query: q);
});

final ticketByIdProvider =
    FutureProvider.autoDispose.family<TicketDto, String>((ref, id) {
  return ref.watch(ticketsRemoteDsProvider).getOne(id);
});

class TicketCreateController extends AutoDisposeAsyncNotifier<void> {
  @override
  Future<void> build() async {}

  Future<TicketDto> submit(CreateTicketRequest body) async {
    state = const AsyncLoading();
    final res =
        await ref.read(ticketsRemoteDsProvider).create(body);
    state = const AsyncData(null);
    ref.invalidate(ticketsListProvider);
    return res;
  }
}

final ticketCreateProvider =
    AutoDisposeAsyncNotifierProvider<TicketCreateController, void>(
  TicketCreateController.new,
);

class TicketReplyController
    extends AutoDisposeFamilyAsyncNotifier<void, String> {
  @override
  Future<void> build(String id) async {}

  Future<void> send(String text, {List<String> attachments = const []}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await ref.read(ticketsRemoteDsProvider).addMessage(
            ticketId: arg,
            text: text,
            attachments: attachments,
          );
      ref.invalidate(ticketByIdProvider(arg));
      ref.invalidate(ticketsListProvider);
    });
  }
}

final ticketReplyProvider =
    AutoDisposeAsyncNotifierProviderFamily<TicketReplyController, void, String>(
  TicketReplyController.new,
);
