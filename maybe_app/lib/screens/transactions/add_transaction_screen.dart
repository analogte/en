import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../models/transaction.dart';
import '../../providers/providers.dart';

class AddTransactionScreen extends StatefulWidget {
  final Transaction? transaction;

  const AddTransactionScreen({super.key, this.transaction});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _amountController = TextEditingController();
  final _notesController = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  String? _selectedAccountId;
  TransactionClassification _classification = TransactionClassification.expense;

  bool get isEditing => widget.transaction != null;

  @override
  void initState() {
    super.initState();
    if (widget.transaction != null) {
      _nameController.text = widget.transaction!.name;
      _amountController.text = widget.transaction!.amount.abs().toString();
      _notesController.text = widget.transaction!.notes ?? '';
      _selectedDate = widget.transaction!.date;
      _selectedAccountId = widget.transaction!.accountId;
      _classification = widget.transaction!.classification;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _amountController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _handleSave() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedAccountId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an account')),
      );
      return;
    }

    final transactionsProvider = context.read<TransactionsProvider>();

    final amount = double.parse(_amountController.text);
    final transaction = Transaction(
      id: widget.transaction?.id ?? '',
      accountId: _selectedAccountId!,
      name: _nameController.text.trim(),
      amount: _classification == TransactionClassification.expense
          ? -amount.abs()
          : amount.abs(),
      currency: 'USD',
      date: _selectedDate,
      classification: _classification,
      notes: _notesController.text.trim().isEmpty
          ? null
          : _notesController.text.trim(),
    );

    bool success;
    if (isEditing) {
      success = await transactionsProvider.updateTransaction(
        widget.transaction!.id,
        transaction.toCreateJson(),
      );
    } else {
      success = await transactionsProvider.createTransaction(transaction);
    }

    if (mounted) {
      if (success) {
        Navigator.pop(context);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(transactionsProvider.error ?? 'Failed to save'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accountsProvider = context.watch<AccountsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? l10n.editTransaction : l10n.addTransaction),
        actions: [
          if (isEditing)
            IconButton(
              icon: const Icon(Icons.delete_outlined),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text(l10n.deleteConfirmTitle),
                    content: Text(l10n.deleteConfirmMessage),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(l10n.cancel),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(l10n.delete),
                      ),
                    ],
                  ),
                );

                if (confirm == true && mounted) {
                  await context
                      .read<TransactionsProvider>()
                      .deleteTransaction(widget.transaction!.id);
                  if (mounted) Navigator.pop(context);
                }
              },
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Transaction Type Toggle
            SegmentedButton<TransactionClassification>(
              segments: [
                ButtonSegment(
                  value: TransactionClassification.expense,
                  label: Text(l10n.expenses),
                  icon: const Icon(Icons.arrow_downward),
                ),
                ButtonSegment(
                  value: TransactionClassification.income,
                  label: Text(l10n.income),
                  icon: const Icon(Icons.arrow_upward),
                ),
              ],
              selected: {_classification},
              onSelectionChanged: (selected) {
                setState(() {
                  _classification = selected.first;
                });
              },
            ),
            const SizedBox(height: 24),

            // Amount Field
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: Theme.of(context).textTheme.headlineMedium,
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                labelText: l10n.transactionAmount,
                prefixText: _classification == TransactionClassification.expense
                    ? '- '
                    : '+ ',
                prefixStyle: TextStyle(
                  color: _classification == TransactionClassification.expense
                      ? Colors.red
                      : Colors.green,
                  fontSize: 24,
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Amount is required';
                }
                if (double.tryParse(value) == null) {
                  return 'Invalid amount';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Name Field
            TextFormField(
              controller: _nameController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.transactionName,
                prefixIcon: const Icon(Icons.description_outlined),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Name is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Account Dropdown
            DropdownButtonFormField<String>(
              value: _selectedAccountId,
              decoration: InputDecoration(
                labelText: l10n.accounts,
                prefixIcon: const Icon(Icons.account_balance_outlined),
              ),
              items: accountsProvider.accounts
                  .map((account) => DropdownMenuItem(
                        value: account.id,
                        child: Text(account.name),
                      ))
                  .toList(),
              onChanged: (value) {
                setState(() {
                  _selectedAccountId = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // Date Picker
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.calendar_today_outlined),
              title: Text(l10n.transactionDate),
              subtitle: Text(
                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
              ),
              onTap: _selectDate,
            ),
            const SizedBox(height: 16),

            // Notes Field
            TextFormField(
              controller: _notesController,
              maxLines: 3,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                labelText: l10n.transactionNotes,
                prefixIcon: const Icon(Icons.notes_outlined),
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),

            // Save Button
            FilledButton(
              onPressed: _handleSave,
              child: Text(l10n.save),
            ),
          ],
        ),
      ),
    );
  }
}
