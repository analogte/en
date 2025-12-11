import 'package:flutter/foundation.dart';
import '../models/models.dart';
import '../services/services.dart';

/// Provider for accounts state management
class AccountsProvider extends ChangeNotifier {
  final ApiService _apiService;

  List<Account> _accounts = [];
  bool _isLoading = false;
  String? _error;
  int _currentPage = 1;
  bool _hasMore = true;

  AccountsProvider({required ApiService apiService}) : _apiService = apiService;

  List<Account> get accounts => _accounts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMore => _hasMore;

  // Computed properties
  List<Account> get assetAccounts =>
      _accounts.where((a) => a.isAsset).toList();

  List<Account> get liabilityAccounts =>
      _accounts.where((a) => a.isLiability).toList();

  double get totalAssets =>
      assetAccounts.fold(0.0, (sum, a) => sum + a.balance);

  double get totalLiabilities =>
      liabilityAccounts.fold(0.0, (sum, a) => sum + a.balance.abs());

  double get netWorth => totalAssets - totalLiabilities;

  /// Fetch accounts from API
  Future<void> fetchAccounts({bool refresh = false}) async {
    if (_isLoading) return;

    if (refresh) {
      _currentPage = 1;
      _hasMore = true;
      _accounts = [];
    }

    if (!_hasMore && !refresh) return;

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _apiService.getAccounts(
        page: _currentPage,
        perPage: 25,
      );

      final List<dynamic> accountsJson = response['accounts'] as List? ?? [];
      final newAccounts =
          accountsJson.map((json) => Account.fromJson(json as Map<String, dynamic>)).toList();

      if (refresh) {
        _accounts = newAccounts;
      } else {
        _accounts.addAll(newAccounts);
      }

      // Check pagination
      final pagination = response['pagination'] as Map<String, dynamic>?;
      if (pagination != null) {
        final totalPages = pagination['total_pages'] as int? ?? 1;
        _hasMore = _currentPage < totalPages;
        if (_hasMore) _currentPage++;
      } else {
        _hasMore = newAccounts.isNotEmpty;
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

  /// Get account by ID
  Account? getAccountById(String id) {
    try {
      return _accounts.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Clear all data
  void clear() {
    _accounts = [];
    _currentPage = 1;
    _hasMore = true;
    _error = null;
    notifyListeners();
  }
}
