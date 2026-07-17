/// Wallet / payment / transaction / bank DTOs.
library;

class TransactionDto {
  TransactionDto({
    required this.id,
    required this.amount,
    required this.type,
    this.description,
    this.relatedProject,
    this.fromUser,
    this.toUser,
    this.createdAt,
    this.balanceAfter,
  });

  final String id;
  final num amount;
  final String type; // charge | transfer | Withdrawal
  final String? description;
  final String? relatedProject;
  final String? fromUser;
  final String? toUser;
  final String? createdAt;
  final num? balanceAfter;

  factory TransactionDto.fromJson(Map<String, dynamic> j) => TransactionDto(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        amount: (j['amount'] as num?) ?? 0,
        type: (j['type'] ?? 'transfer').toString(),
        description: j['description'] as String?,
        relatedProject: _idLike(j['project']) ?? _idLike(j['relatedProject']),
        fromUser: _idLike(j['from']) ?? _idLike(j['fromUser']),
        toUser: _idLike(j['to']) ?? _idLike(j['toUser']),
        createdAt: j['createdAt'] as String?,
        balanceAfter: j['balanceAfter'] as num?,
      );

  static String? _idLike(Object? raw) {
    if (raw is String) return raw;
    if (raw is Map) {
      return (raw['_id'] ?? raw['id'])?.toString();
    }
    return null;
  }
}

class PaymentDto {
  PaymentDto({
    required this.id,
    required this.amount,
    required this.realPaidAmount,
    required this.status,
    this.paymentUrl,
    this.invoiceId,
    this.createdAt,
  });

  final String id;
  final num amount;
  final num realPaidAmount;
  final String status;
  final String? paymentUrl;
  final String? invoiceId;
  final String? createdAt;

  factory PaymentDto.fromJson(Map<String, dynamic> j) => PaymentDto(
        id: (j['_id'] ?? j['id'] ?? j['paymentId'] ?? '').toString(),
        amount: (j['amount'] as num?) ?? 0,
        realPaidAmount: (j['realPaidAmount'] as num?) ?? (j['amount'] as num?) ?? 0,
        status: (j['status'] ?? 'pending').toString(),
        paymentUrl: j['paymentUrl'] as String?,
        invoiceId: j['invoiceId']?.toString(),
        createdAt: j['createdAt'] as String?,
      );
}

class ChargeWalletResponse {
  ChargeWalletResponse({
    required this.paymentUrl,
    required this.paymentId,
    required this.realPaidAmount,
  });

  final String paymentUrl;
  final String paymentId;
  final num realPaidAmount;

  factory ChargeWalletResponse.fromJson(Map<String, dynamic> j) =>
      ChargeWalletResponse(
        paymentUrl: (j['paymentUrl'] ?? '').toString(),
        paymentId: (j['paymentId'] ?? '').toString(),
        realPaidAmount: (j['realPaidAmount'] as num?) ?? 0,
      );
}

class BankDto {
  BankDto({
    required this.id,
    required this.title,
    required this.cardName,
    required this.cardnumber,
    required this.expireDate,
    required this.accountNumber,
  });

  final String id;
  final String title;
  final String cardName;
  final String cardnumber; // backend uses lowercase 'cardnumber'
  final String expireDate;
  final String accountNumber;

  String get masked {
    final last4 = cardnumber.length >= 4
        ? cardnumber.substring(cardnumber.length - 4)
        : cardnumber;
    return '•••• •••• •••• $last4';
  }

  factory BankDto.fromJson(Map<String, dynamic> j) => BankDto(
        id: (j['_id'] ?? j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        cardName: (j['cardName'] ?? '').toString(),
        cardnumber: (j['cardnumber'] ?? '').toString(),
        expireDate: (j['expireDate'] ?? '').toString(),
        accountNumber: (j['accountNumber'] ?? '').toString(),
      );

  Map<String, dynamic> toJson() => {
        'title': title,
        'cardName': cardName,
        'cardnumber': cardnumber,
        'expireDate': expireDate,
        'accountNumber': accountNumber,
      };
}

class SettingsDto {
  SettingsDto({required this.clientTax, required this.freelancerTax});
  final num clientTax;
  final num freelancerTax;

  factory SettingsDto.fromJson(Map<String, dynamic> j) => SettingsDto(
        clientTax: (j['clientTax'] as num?) ?? 0,
        freelancerTax: (j['freelancerTax'] as num?) ?? 0,
      );
}
