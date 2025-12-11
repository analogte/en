import 'package:equatable/equatable.dart';

enum TransactionKind {
  standard,
  fundsMovement,
  ccPayment,
  loanPayment,
  oneTime,
}

enum TransactionClassification {
  income,
  expense,
}

class Transaction extends Equatable {
  final String id;
  final String accountId;
  final String name;
  final double amount;
  final String currency;
  final DateTime date;
  final TransactionKind kind;
  final TransactionClassification classification;
  final String? description;
  final String? notes;
  final String? categoryId;
  final String? categoryName;
  final String? categoryIcon;
  final String? merchantId;
  final String? merchantName;
  final List<String> tagIds;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Transaction({
    required this.id,
    required this.accountId,
    required this.name,
    required this.amount,
    required this.currency,
    required this.date,
    this.kind = TransactionKind.standard,
    this.classification = TransactionClassification.expense,
    this.description,
    this.notes,
    this.categoryId,
    this.categoryName,
    this.categoryIcon,
    this.merchantId,
    this.merchantName,
    this.tagIds = const [],
    this.createdAt,
    this.updatedAt,
  });

  bool get isIncome => classification == TransactionClassification.income;
  bool get isExpense => classification == TransactionClassification.expense;

  factory Transaction.fromJson(Map<String, dynamic> json) {
    return Transaction(
      id: json['id'] as String,
      accountId: json['account_id'] as String,
      name: json['name'] as String? ?? '',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'USD',
      date: DateTime.parse(json['date'] as String),
      kind: _parseKind(json['kind'] as String?),
      classification: _parseClassification(json['classification'] as String?),
      description: json['description'] as String?,
      notes: json['notes'] as String?,
      categoryId: json['category_id'] as String?,
      categoryName: json['category']?['name'] as String?,
      categoryIcon: json['category']?['icon'] as String?,
      merchantId: json['merchant_id'] as String?,
      merchantName: json['merchant']?['name'] as String?,
      tagIds: (json['tag_ids'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  static TransactionKind _parseKind(String? kind) {
    switch (kind?.toLowerCase()) {
      case 'funds_movement':
        return TransactionKind.fundsMovement;
      case 'cc_payment':
        return TransactionKind.ccPayment;
      case 'loan_payment':
        return TransactionKind.loanPayment;
      case 'one_time':
        return TransactionKind.oneTime;
      case 'standard':
      default:
        return TransactionKind.standard;
    }
  }

  static TransactionClassification _parseClassification(String? classification) {
    switch (classification?.toLowerCase()) {
      case 'income':
        return TransactionClassification.income;
      case 'expense':
      default:
        return TransactionClassification.expense;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'account_id': accountId,
      'name': name,
      'amount': amount,
      'currency': currency,
      'date': date.toIso8601String().split('T')[0],
      'kind': kind.name,
      'classification': classification.name,
      'description': description,
      'notes': notes,
      'category_id': categoryId,
      'merchant_id': merchantId,
      'tag_ids': tagIds,
    };
  }

  Map<String, dynamic> toCreateJson() {
    return {
      'account_id': accountId,
      'name': name,
      'amount': amount,
      'currency': currency,
      'date': date.toIso8601String().split('T')[0],
      'description': description,
      'notes': notes,
      'category_id': categoryId,
      'merchant_id': merchantId,
      'tag_ids': tagIds,
    };
  }

  Transaction copyWith({
    String? id,
    String? accountId,
    String? name,
    double? amount,
    String? currency,
    DateTime? date,
    TransactionKind? kind,
    TransactionClassification? classification,
    String? description,
    String? notes,
    String? categoryId,
    String? categoryName,
    String? categoryIcon,
    String? merchantId,
    String? merchantName,
    List<String>? tagIds,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Transaction(
      id: id ?? this.id,
      accountId: accountId ?? this.accountId,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      date: date ?? this.date,
      kind: kind ?? this.kind,
      classification: classification ?? this.classification,
      description: description ?? this.description,
      notes: notes ?? this.notes,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      merchantId: merchantId ?? this.merchantId,
      merchantName: merchantName ?? this.merchantName,
      tagIds: tagIds ?? this.tagIds,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        accountId,
        name,
        amount,
        currency,
        date,
        kind,
        classification,
        categoryId,
        merchantId,
      ];
}
