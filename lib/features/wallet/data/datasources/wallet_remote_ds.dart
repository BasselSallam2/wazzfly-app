import 'package:dio/dio.dart';

import '../../../../core/constants/api_paths.dart';
import '../../../../core/network/query_builder.dart';
import '../../../../shared/models/paginated.dart';
import '../dtos/wallet_dtos.dart';

class WalletRemoteDs {
  WalletRemoteDs(this._dio);
  final Dio _dio;

  Future<Paginated<TransactionDto>> transactions({Q? query}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.transactionsBase,
      queryParameters: query?.build(),
    );
    return Paginated.fromApiEnvelope<TransactionDto>(
      res.data,
      TransactionDto.fromJson,
    );
  }

  Future<TransactionDto> transactionById(String id) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.transactionById(id),
    );
    return TransactionDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<Paginated<PaymentDto>> payments({Q? query}) async {
    final res = await _dio.get<Map<String, dynamic>>(
      ApiPaths.paymentBase,
      queryParameters: query?.build(),
    );
    return Paginated.fromApiEnvelope<PaymentDto>(res.data, PaymentDto.fromJson);
  }

  Future<PaymentDto> paymentById(String id) async {
    final res = await _dio.get<Map<String, dynamic>>(ApiPaths.paymentById(id));
    return PaymentDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<ChargeWalletResponse> chargeWallet(num amount) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.paymentChargeWallet,
      data: {
        'amount': amount,
        'paymentMethod': 2,
        'currency': 'USD',
      },
    );
    return ChargeWalletResponse.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  /// [redirectQuery] — full query from MyFatoorah return URL (`chargeId`, `PaymentId`, etc.).
  /// Always sends `format=json` so the server returns JSON (not HTML) for app clients.
  Future<void> confirmCharge(
    String ourPaymentId, {
    Map<String, String>? redirectQuery,
  }) async {
    final q = <String, dynamic>{'format': 'json', 'chargeId': ourPaymentId};
    if (redirectQuery != null) {
      for (final e in redirectQuery.entries) {
        if (e.key == 'format') continue;
        q[e.key] = e.value;
      }
    } else {
      q['paymentId'] = ourPaymentId;
    }
    await _dio.get<dynamic>(
      ApiPaths.paymentChargeWalletConfirm,
      queryParameters: q,
    );
  }

  Future<void> withdraw({required num amount, required String bankId}) async {
    await _dio.post<dynamic>(
      ApiPaths.paymentWithdraw,
      data: {'amount': amount, 'bankId': bankId},
    );
  }

  Future<SettingsDto> settings() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiPaths.settings);
    final raw = res.data?['data'];
    if (raw is List && raw.isNotEmpty) {
      return SettingsDto.fromJson(
        (raw.first as Map).cast<String, dynamic>(),
      );
    }
    if (raw is Map<String, dynamic>) {
      return SettingsDto.fromJson(raw);
    }
    return SettingsDto(clientTax: 0, freelancerTax: 0);
  }
}

class BanksRemoteDs {
  BanksRemoteDs(this._dio);
  final Dio _dio;

  Future<List<BankDto>> list() async {
    final res = await _dio.get<Map<String, dynamic>>(ApiPaths.bankBase);
    final p = Paginated.fromApiEnvelope<BankDto>(res.data, BankDto.fromJson);
    return p.items;
  }

  Future<BankDto> create(BankDto body) async {
    final res = await _dio.post<Map<String, dynamic>>(
      ApiPaths.bankBase,
      data: body.toJson(),
    );
    return BankDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<BankDto> update(String id, Map<String, dynamic> patch) async {
    final res = await _dio.put<Map<String, dynamic>>(
      ApiPaths.bankById(id),
      data: patch,
    );
    return BankDto.fromJson(
      (res.data?['data'] as Map).cast<String, dynamic>(),
    );
  }

  Future<void> delete(String id) async {
    await _dio.delete<dynamic>(ApiPaths.bankById(id));
  }
}
