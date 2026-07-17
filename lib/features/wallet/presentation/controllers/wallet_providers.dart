import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/dio_client.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../../../auth/presentation/controllers/auth_controller.dart';
import '../../data/datasources/wallet_remote_ds.dart';
import '../../data/dtos/wallet_dtos.dart';

final walletRemoteDsProvider = Provider<WalletRemoteDs>(
  (ref) => WalletRemoteDs(ref.watch(dioProvider)),
);
final banksRemoteDsProvider = Provider<BanksRemoteDs>(
  (ref) => BanksRemoteDs(ref.watch(dioProvider)),
);

final settingsProvider = FutureProvider.autoDispose<SettingsDto>((ref) {
  return ref.watch(walletRemoteDsProvider).settings();
});

final transactionsProvider = FutureProvider.autoDispose
    .family<Paginated<TransactionDto>, String?>((ref, type) async {
  final q = Q().sort('-createdAt').limit(30);
  if (type != null) q.filter('type', type);
  return ref.watch(walletRemoteDsProvider).transactions(query: q);
});

final transactionByIdProvider =
    FutureProvider.autoDispose.family<TransactionDto, String>((ref, id) {
  return ref.watch(walletRemoteDsProvider).transactionById(id);
});

final banksProvider = FutureProvider.autoDispose<List<BankDto>>((ref) {
  return ref.watch(banksRemoteDsProvider).list();
});

class ChargeWalletController extends AutoDisposeAsyncNotifier<void> {
  late final WalletRemoteDs _ds;

  @override
  Future<void> build() async {
    _ds = ref.watch(walletRemoteDsProvider);
  }

  Future<ChargeWalletResponse> charge(num amount) async {
    state = const AsyncLoading();
    final res = await _ds.chargeWallet(amount);
    state = const AsyncData(null);
    return res;
  }

  Future<void> confirm(
    String paymentId, {
    Map<String, String>? redirectQuery,
  }) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.confirmCharge(
        paymentId,
        redirectQuery: redirectQuery,
      );
      ref.invalidate(transactionsProvider);
      await ref.read(authControllerProvider.notifier).refreshMe();
    });
  }
}

final chargeWalletProvider =
    AutoDisposeAsyncNotifierProvider<ChargeWalletController, void>(
  ChargeWalletController.new,
);

class WithdrawController extends AutoDisposeAsyncNotifier<void> {
  late final WalletRemoteDs _ds;

  @override
  Future<void> build() async {
    _ds = ref.watch(walletRemoteDsProvider);
  }

  Future<void> withdraw({required num amount, required String bankId}) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.withdraw(amount: amount, bankId: bankId);
      ref.invalidate(transactionsProvider);
      await ref.read(authControllerProvider.notifier).refreshMe();
    });
  }
}

final withdrawProvider =
    AutoDisposeAsyncNotifierProvider<WithdrawController, void>(
  WithdrawController.new,
);

class BankFormController extends AutoDisposeAsyncNotifier<void> {
  late final BanksRemoteDs _ds;

  @override
  Future<void> build() async {
    _ds = ref.watch(banksRemoteDsProvider);
  }

  Future<BankDto> create(BankDto body) async {
    state = const AsyncLoading();
    final res = await _ds.create(body);
    state = const AsyncData(null);
    ref.invalidate(banksProvider);
    return res;
  }

  Future<BankDto> editBank(String id, Map<String, dynamic> patch) async {
    state = const AsyncLoading();
    final res = await _ds.update(id, patch);
    state = const AsyncData(null);
    ref.invalidate(banksProvider);
    return res;
  }

  Future<void> remove(String id) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      await _ds.delete(id);
      ref.invalidate(banksProvider);
    });
  }
}

final bankFormProvider =
    AutoDisposeAsyncNotifierProvider<BankFormController, void>(
  BankFormController.new,
);
