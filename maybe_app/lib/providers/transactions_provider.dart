import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Provider for transactions state management
class TransactionsProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  // Filters
  String? _accountId;
  String? _categoryId;
  String? _search;
  DateTime? _startDate;
  DateTime? _endDate;

  TransactionsProvider({required ApiService apiService})
      : _apiService = apiService;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;

  // Computed properties
  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0.0, (sum, t) => sum + t.amount.abs());

  double get totalExpenses => _transactions
      .where((t) => t.isExpense)
      .fold(0.0, (sum, t) => sum + t.amount.abs());

  /// Fetch transactions from API
  Future<void> fetchTransactions({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _transactions = [];
    }

    if (!_hasMore && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getTransactions(
        page: _currentPage,
        perPage: 25,
        accountId: _accountId,
        categoryId: _categoryId,
        search: _search,
        startDate: _startDate?.toIso8601String().split('T')[0],
        endDate: _endDate?.toIso8601String().split('T')[0],
      );

      final List<dynamic> transactionsJson =
          response['transactions'] as List? ?? [];
      final newTransactions = transactionsJson
          .map((json) => Transaction.fromJson(json as Map<String, dynamic>))
          .toList();

      if (refresh) {
        _transactions = newTransactions;
      } else {
        _transactions.addAll(newTransactions);
      }

      // Check pagination
      final pagination = response['pagination'] as Map<String, dynamic>?;
      if (pagination != null) {
        final totalPages = pagination['total_pages'] as int? ?? 1;
        _hasMore = _currentPage < totalPages;
        if (_hasMore) _currentPage++;
      } else {
        _hasMore = newTransactions.isNotEmpty;
        if (_hasMore) _currentPage++;
      }

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Set filters
  void setFilters({
    String? accountId,
    String? categoryId,
    String? search,
    DateTime? startDate,
    DateTime? endDate,
  }) {
    _accountId = accountId;
    _categoryId = categoryId;
    _search = search;
    _startDate = startDate;
    _endDate = endDate;
    fetchTransactions(refresh: true);
  }

  /// Clear filters
  void clearFilters() {
    _accountId = null;
    _categoryId = null;
    _search = null;
    _startDate = null;
    _endDate = null;
    fetchTransactions(refresh: true);
  }

  /// Create a new transaction
  Future<bool> createTransaction(Transaction transaction) async {
    try {
      final created = await _apiService.createTransaction(transaction);
      _transactions.insert(0, created);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Update a transaction
  Future<bool> updateTransaction(
    String id,
    Map<String, dynamic> updates,
  ) async {
    try {
      final updated = await _apiService.updateTransaction(id, updates);
      final index = _transactions.indexWhere((t) => t.id == id);
      if (index != -1) {
        _transactions[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Delete a transaction
  Future<bool> deleteTransaction(String id) async {
    try {
      await _apiService.deleteTransaction(id);
      _transactions.removeWhere((t) => t.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      return false;
    }
  }

  /// Clear all data
  void clear() {
    _transactions = [];
    _currentPage = 1;
    _hasMore = true;
    _error = null;
    _accountId = null;
    _categoryId = null;
    _search = null;
    _startDate = null;
    _endDate = null;
    notifyListeners();
  }
}
