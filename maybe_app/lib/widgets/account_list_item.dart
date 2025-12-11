import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/account.dart';
import '../config/app_theme.dart';

class AccountListItem extends StatelessWidget {
  final Account account;
  final VoidCallback? onTap;

  const AccountListItem({
    super.key,
    required this.account,
    this.onTap,
  });

  IconData get accountIcon {
    switch (account.accountType) {
      case AccountType.depository:
        return Icons.account_balance;
      case AccountType.investment:
        return Icons.trending_up;
      case AccountType.creditCard:
        return Icons.credit_card;
      case AccountType.loan:
        return Icons.money_off;
      case AccountType.property:
        return Icons.home;
      case AccountType.vehicle:
        return Icons.directions_car;
      case AccountType.crypto:
        return Icons.currency_bitcoin;
      case AccountType.otherAsset:
        return Icons.star;
      case AccountType.otherLiability:
        return Icons.warning;
    }
  }

  Color get accountColor {
    return account.isAsset ? AppTheme.assetColor : AppTheme.liabilityColor;
  }

  String get formattedBalance {
    final formatter = NumberFormat.currency(
      symbol: _getCurrencySymbol(account.currency),
      decimalDigits: 2,
    );
    return formatter.format(account.balance);
  }

  String _getCurrencySymbol(String currency) {
    switch (currency.toUpperCase()) {
      case 'USD':
        return '\$';
      case 'EUR':
        return '€';
      case 'GBP':
        return '£';
      case 'THB':
        return '฿';
      case 'JPY':
        return '¥';
      default:
        return currency;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: onTap,
        leading: Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: accountColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            accountIcon,
            color: accountColor,
          ),
        ),
        title: Text(
          account.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
        ),
        subtitle: account.institutionName != null
            ? Text(
                account.institutionName!,
                style: Theme.of(context).textTheme.bodySmall,
              )
            : null,
        trailing: Text(
          formattedBalance,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: accountColor,
              ),
        ),
      ),
    );
  }
}
