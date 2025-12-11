import 'package:equatable/equatable.dart';

enum AccountType {
  depository,
  investment,
  creditCard,
  loan,
  property,
  vehicle,
  crypto,
  otherAsset,
  otherLiability,
}

enum AccountClassification {
  asset,
  liability,
}

enum AccountStatus {
  active,
  draft,
  disabled,
}

class Account extends Equatable {
  final String id;
  final String familyId;
  final String name;
  final double balance;
  final String currency;
  final AccountType accountType;
  final AccountClassification classification;
  final AccountStatus status;
  final String? institutionName;
  final String? institutionLogo;
  final DateTime? syncedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const Account({
    required this.id,
    required this.familyId,
    required this.name,
    required this.balance,
    required this.currency,
    required this.accountType,
    required this.classification,
    this.status = AccountStatus.active,
    this.institutionName,
    this.institutionLogo,
    this.syncedAt,
    this.createdAt,
    this.updatedAt,
  });

  bool get isAsset => classification == AccountClassification.asset;
  bool get isLiability => classification == AccountClassification.liability;
  bool get isActive => status == AccountStatus.active;

  factory Account.fromJson(Map<String, dynamic> json) {
    return Account(
      id: json['id'] as String,
      familyId: json['family_id'] as String? ?? '',
      name: json['name'] as String,
      balance: (json['balance'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'USD',
      accountType: _parseAccountType(json['accountable_type'] as String?),
      classification: _parseClassification(json['classification'] as String?),
      status: _parseStatus(json['status'] as String?),
      institutionName: json['institution_name'] as String?,
      institutionLogo: json['institution_logo'] as String?,
      syncedAt: json['synced_at'] != null
          ? DateTime.parse(json['synced_at'] as String)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  static AccountType _parseAccountType(String? type) {
    switch (type?.toLowerCase()) {
      case 'depository':
        return AccountType.depository;
      case 'investment':
        return AccountType.investment;
      case 'credit_card':
      case 'creditcard':
        return AccountType.creditCard;
      case 'loan':
        return AccountType.loan;
      case 'property':
        return AccountType.property;
      case 'vehicle':
        return AccountType.vehicle;
      case 'crypto':
        return AccountType.crypto;
      case 'other_asset':
        return AccountType.otherAsset;
      case 'other_liability':
        return AccountType.otherLiability;
      default:
        return AccountType.depository;
    }
  }

  static AccountClassification _parseClassification(String? classification) {
    switch (classification?.toLowerCase()) {
      case 'liability':
        return AccountClassification.liability;
      case 'asset':
      default:
        return AccountClassification.asset;
    }
  }

  static AccountStatus _parseStatus(String? status) {
    switch (status?.toLowerCase()) {
      case 'draft':
        return AccountStatus.draft;
      case 'disabled':
        return AccountStatus.disabled;
      case 'active':
      default:
        return AccountStatus.active;
    }
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'family_id': familyId,
      'name': name,
      'balance': balance,
      'currency': currency,
      'accountable_type': accountType.name,
      'classification': classification.name,
      'status': status.name,
      'institution_name': institutionName,
      'institution_logo': institutionLogo,
      'synced_at': syncedAt?.toIso8601String(),
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  Account copyWith({
    String? id,
    String? familyId,
    String? name,
    double? balance,
    String? currency,
    AccountType? accountType,
    AccountClassification? classification,
    AccountStatus? status,
    String? institutionName,
    String? institutionLogo,
    DateTime? syncedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Account(
      id: id ?? this.id,
      familyId: familyId ?? this.familyId,
      name: name ?? this.name,
      balance: balance ?? this.balance,
      currency: currency ?? this.currency,
      accountType: accountType ?? this.accountType,
      classification: classification ?? this.classification,
      status: status ?? this.status,
      institutionName: institutionName ?? this.institutionName,
      institutionLogo: institutionLogo ?? this.institutionLogo,
      syncedAt: syncedAt ?? this.syncedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  List<Object?> get props => [
        id,
        familyId,
        name,
        balance,
        currency,
        accountType,
        classification,
        status,
      ];
}
