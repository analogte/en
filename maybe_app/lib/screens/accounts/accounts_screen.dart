import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_gen/gen_l10n/app_localizations.dart';

import '../../providers/accounts_provider.dart';
import '../../models/account.dart';
import '../../widgets/account_list_item.dart';
import '../../widgets/balance_card.dart';
import '../../config/app_theme.dart';

class AccountsScreen extends StatefulWidget {
  const AccountsScreen({super.key});

  @override
  State<AccountsScreen> createState() => _AccountsScreenState();
}

class _AccountsScreenState extends State<AccountsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _refresh() async {
    await context.read<AccountsProvider>().fetchAccounts(refresh: true);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final accountsProvider = context.watch<AccountsProvider>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.accounts),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: l10n.all),
            Tab(text: l10n.assets),
            Tab(text: l10n.liabilities),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _AccountsList(
            accounts: accountsProvider.accounts,
            isLoading: accountsProvider.isLoading,
            onRefresh: _refresh,
            emptyMessage: l10n.noAccounts,
          ),
          _AccountsList(
            accounts: accountsProvider.assetAccounts,
            isLoading: accountsProvider.isLoading,
            onRefresh: _refresh,
            emptyMessage: l10n.noAccounts,
            headerWidget: BalanceCard(
              title: l10n.totalBalance,
              amount: accountsProvider.totalAssets,
              currency: 'USD',
              color: AppTheme.assetColor,
            ),
          ),
          _AccountsList(
            accounts: accountsProvider.liabilityAccounts,
            isLoading: accountsProvider.isLoading,
            onRefresh: _refresh,
            emptyMessage: l10n.noAccounts,
            headerWidget: BalanceCard(
              title: l10n.totalBalance,
              amount: accountsProvider.totalLiabilities,
              currency: 'USD',
              color: AppTheme.liabilityColor,
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: Add account
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

class _AccountsList extends StatelessWidget {
  final List<Account> accounts;
  final bool isLoading;
  final Future<void> Function() onRefresh;
  final String emptyMessage;
  final Widget? headerWidget;

  const _AccountsList({
    required this.accounts,
    required this.isLoading,
    required this.onRefresh,
    required this.emptyMessage,
    this.headerWidget,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading && accounts.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: accounts.isEmpty
          ? ListView(
              children: [
                if (headerWidget != null)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: headerWidget,
                  ),
                SizedBox(
                  height: MediaQuery.of(context).size.height * 0.4,
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.account_balance_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          emptyMessage,
                          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: accounts.length + (headerWidget != null ? 1 : 0),
              itemBuilder: (context, index) {
                if (headerWidget != null && index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: headerWidget,
                  );
                }

                final accountIndex =
                    headerWidget != null ? index - 1 : index;
                return AccountListItem(account: accounts[accountIndex]);
              },
            ),
    );
  }
}
