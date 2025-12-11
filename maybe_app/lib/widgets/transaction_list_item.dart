import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/transaction.dart';
import '../config/app_theme.dart';

class TransactionListItem extends StatelessWidget {
  final Transaction transaction;
  final VoidCallback? onTap;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.onTap,
  });

  Color get amountColor {
    return transaction.isIncome ? AppTheme.incomeColor : AppTheme.expenseColor;
  }

  String get formattedAmount {
    final formatter = NumberFormat.currency(
      symbol: _getCurrencySymbol(transaction.currency),
      decimalDigits: 2,
    );
    final prefix = transaction.isIncome ? '+' : '';
    return '$prefix${formatter.format(transaction.amount)}';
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

  IconData get categoryIcon {
    // Default icons based on common category names
    final name = transaction.categoryName?.toLowerCase() ?? '';
    if (name.contains('food') || name.contains('restaurant') || name.contains('อาหาร')) {
      return Icons.restaurant;
    }
    if (name.contains('transport') || name.contains('travel') || name.contains('เดินทาง')) {
      return Icons.directions_car;
    }
    if (name.contains('shopping') || name.contains('ช้อปปิ้ง')) {
      return Icons.shopping_bag;
    }
    if (name.contains('entertainment') || name.contains('บันเทิง')) {
      return Icons.movie;
    }
    if (name.contains('health') || name.contains('สุขภาพ')) {
      return Icons.medical_services;
    }
    if (name.contains('salary') || name.contains('income') || name.contains('เงินเดือน')) {
      return Icons.payments;
    }
    if (name.contains('bill') || name.contains('utility') || name.contains('ค่าใช้จ่าย')) {
      return Icons.receipt;
    }
    return transaction.isIncome ? Icons.arrow_downward : Icons.arrow_upward;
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
            color: amountColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            categoryIcon,
            color: amountColor,
          ),
        ),
        title: Text(
          transaction.name,
          style: const TextStyle(fontWeight: FontWeight.w500),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          transaction.categoryName ?? transaction.merchantName ?? '',
          style: Theme.of(context).textTheme.bodySmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: Text(
          formattedAmount,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: amountColor,
              ),
        ),
      ),
    );
  }
}
