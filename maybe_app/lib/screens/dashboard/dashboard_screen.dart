import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../providers/providers.dart';
import '../../config/app_theme.dart';
import '../accounts/accounts_screen.dart';
import '../transactions/transactions_screen.dart';
import '../settings/settings_screen.dart';
import '../../widgets/balance_card.dart';
import '../../widgets/account_list_item.dart';
import '../../widgets/transaction_list_item.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final accountsProvider = context.read<AccountsProvider>();
    final transactionsProvider = context.read<TransactionsProvider>();

    await Future.wait([
      accountsProvider.fetchAccounts(refresh: true),
      transactionsProvider.fetchTransactions(refresh: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    final screens = [
      _DashboardHome(onRefresh: _loadData),
      const AccountsScreen(),
      const TransactionsScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: screens[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.dashboard_outlined),
            selectedIcon: const Icon(Icons.dashboard),
            label: l10n.dashboard,
          ),
          NavigationDestination(
            icon: const Icon(Icons.account_balance_outlined),
            selectedIcon: const Icon(Icons.account_balance),
            label: l10n.accounts,
          ),
          NavigationDestination(
            icon: const Icon(Icons.receipt_long_outlined),
            selectedIcon: const Icon(Icons.receipt_long),
            label: l10n.transactions,
          ),
          NavigationDestination(
            icon: const Icon(Icons.settings_outlined),
            selectedIcon: const Icon(Icons.settings),
            label: l10n.settings,
          ),
        ],
      ),
    );
  }
}

class _DashboardHome extends StatelessWidget {
  final Future<void> Function() onRefresh;

  const _DashboardHome({required this.onRefresh});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accountsProvider = context.watch<AccountsProvider>();
    final transactionsProvider = context.watch<TransactionsProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.dashboard),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {
              // TODO: Notifications
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: onRefresh,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Greeting
              Text(
                '${l10n.welcomeBack}, ${authProvider.user?.firstName ?? ''}!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 24),

              // Net Worth Card
              BalanceCard(
                title: l10n.netWorth,
                amount: accountsProvider.netWorth,
                currency: 'USD',
                color: AppTheme.primaryColor,
              ),
              const SizedBox(height: 16),

              // Assets & Liabilities Row
              Row(
                children: [
                  Expanded(
                    child: BalanceCard(
                      title: l10n.assets,
                      amount: accountsProvider.totalAssets,
                      currency: 'USD',
                      color: AppTheme.assetColor,
                      compact: true,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: BalanceCard(
                      title: l10n.liabilities,
                      amount: accountsProvider.totalLiabilities,
                      currency: 'USD',
                      color: AppTheme.liabilityColor,
                      compact: true,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Accounts Section
              _SectionHeader(
                title: l10n.accounts,
                onSeeAll: () {
                  // Navigate to accounts tab
                },
              ),
              const SizedBox(height: 12),

              if (accountsProvider.isLoading && accountsProvider.accounts.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (accountsProvider.accounts.isEmpty)
                _EmptyState(message: l10n.noAccounts)
              else
                ...accountsProvider.accounts.take(3).map(
                      (account) => AccountListItem(account: account),
                    ),

              const SizedBox(height: 32),

              // Recent Transactions Section
              _SectionHeader(
                title: l10n.transactions,
                onSeeAll: () {
                  // Navigate to transactions tab
                },
              ),
              const SizedBox(height: 12),

              if (transactionsProvider.isLoading &&
                  transactionsProvider.transactions.isEmpty)
                const Center(child: CircularProgressIndicator())
              else if (transactionsProvider.transactions.isEmpty)
                _EmptyState(message: l10n.noTransactions)
              else
                ...transactionsProvider.transactions.take(5).map(
                      (transaction) =>
                          TransactionListItem(transaction: transaction),
                    ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const _SectionHeader({
    required this.title,
    this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        if (onSeeAll != null)
          TextButton(
            onPressed: onSeeAll,
            child: const Text('See All'),
          ),
      ],
    );
  }
}

class _EmptyState extends StatelessWidget {
  final String message;

  const _EmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ),
    );
  }
}
