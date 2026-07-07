import 'package:equatable/equatable.dart';

enum TransactionType {
  topUp,
  payment,
  refund,
  transfer,
  withdrawal,
}

enum TransactionStatus {
  pending,
  completed,
  failed,
}

class Wallet extends Equatable {
  const Wallet({
    required this.id,
    required this.userId,
    this.balance = 0.0,
    this.currency = 'VND',
    this.isActive = true,
    this.updatedAt,
  });

  final String id;
  final String userId;
  final double balance;
  final String currency;
  final bool isActive;
  final DateTime? updatedAt;

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      id: json['id'] as String,
      userId: json['userId'] as String,
      balance: (json['balance'] as num).toDouble(),
      currency: json['currency'] as String? ?? 'VND',
      isActive: json['isActive'] as bool? ?? true,
      updatedAt: json['updatedAt'] != null
          ? DateTime.parse(json['updatedAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'balance': balance,
      'currency': currency,
      'isActive': isActive,
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  Wallet copyWith({
    String? id,
    String? userId,
    double? balance,
    String? currency,
    bool? isActive,
    DateTime? updatedAt,
  }) {
    return Wallet(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      isActive: isActive ?? this.isActive,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [id, userId, balance, currency, isActive];
}

class Transaction extends Equatable {
  const Transaction({
    required this.id,
    required this.walletId,
    required this.type,
    required this.amount,
    this.status = TransactionStatus.pending,
    this.description,
    this.referenceId,
    this.createdAt,
  });

  final String id;
  final String walletId;
  final TransactionType type;
  final double amount;
  final TransactionStatus status;
  final String? description;
  final String? referenceId;
  final DateTime? createdAt;

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      walletId: json['walletId'] as String,
      type: TransactionType.values.firstWhere(
        (t) => t.name == json['type'],
        orElse: () => TransactionType.payment,
      ),
      amount: (json['amount'] as num).toDouble(),
      status: TransactionStatus.values.firstWhere(
        (s) => s.name == json['status'],
        orElse: () => TransactionStatus.pending,
      ),
      description: json['description'] as String?,
      referenceId: json['referenceId'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'walletId': walletId,
      'type': type.name,
      'amount': amount,
      'status': status.name,
      'description': description,
      'referenceId': referenceId,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  @override
  List<Object?> get props => [id, walletId, type, amount, status];
}
