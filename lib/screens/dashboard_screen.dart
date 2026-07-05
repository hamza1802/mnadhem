import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/color_tokens.dart';
import '../widgets/stats_card.dart';
import '../widgets/add_transaction_dialog.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onAddTransactionPressed;

  const DashboardScreen({
    super.key,
    required this.onAddTransactionPressed,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _currencyFormat = NumberFormat.simpleCurrency(locale: 'en_US');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txProvider = context.watch<TransactionProvider>();
    final txs = txProvider.transactions;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dashboard', style: theme.textTheme.headlineMedium),
                    const SizedBox(height: 4),
                    Text('Your overview for today', style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              OutlinedButton.icon(
                onPressed: widget.onAddTransactionPressed,
                icon: const Icon(Icons.add, size: 16),
                label: const Text('Add Transaction'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: ColorTokens.textMain,
                  side: const BorderSide(color: ColorTokens.primary, width: 1),
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.all(Radius.circular(8)),
                  ),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: 40),
          // Metric cards row
          Row(
            children: [
              Expanded(
                child: StatsCard(
                  label: 'Balance',
                  value: _currencyFormat.format(txProvider.netBalance),
                  icon: Icons.account_balance_wallet_outlined,
                  iconColor: ColorTokens.primary,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: StatsCard(
                  label: 'Income',
                  value: _currencyFormat.format(txProvider.totalIncome),
                  icon: Icons.arrow_upward,
                  iconColor: ColorTokens.income,
                  bgColor: ColorTokens.incomeBg,
                ),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: StatsCard(
                  label: 'Expenses',
                  value: _currencyFormat.format(txProvider.totalExpense),
                  icon: Icons.arrow_downward,
                  iconColor: ColorTokens.expense,
                  bgColor: ColorTokens.expenseBg,
                ),
              ),
            ],
          ),
          const SizedBox(height: 48),
          // Recent Transactions Section
          Text('Recent Transactions', style: theme.textTheme.titleMedium),
          const SizedBox(height: 16),
          if (txProvider.isLoading)
            const Center(child: CircularProgressIndicator(strokeWidth: 2))
          else if (txs.isEmpty)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(color: ColorTokens.border, width: 1),
                borderRadius: const BorderRadius.all(Radius.circular(8)),
              ),
              padding: const EdgeInsets.all(40),
              child: const Center(
                child: Text('No transactions yet. Click "Add Transaction" to start.'),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: txs.length > 5 ? 5 : txs.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) {
                final tx = txs[index];
                final dateStr = DateFormat.yMMMMd().format(tx.date);
                return Dismissible(
                  key: ValueKey(tx.id ?? tx.hashCode),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    color: ColorTokens.expense,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    child: const Icon(Icons.delete_outline, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    if (tx.id != null) {
                      context.read<TransactionProvider>().removeTransaction(tx.id!);
                    }
                  },
                  child: InkWell(
                    onTap: () {
                      showDialog(
                        context: context,
                        barrierDismissible: true,
                        builder: (context) => AddTransactionDialog(transactionToEdit: tx),
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          // Category indicator representation
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: Color(tx.category?.colorVal ?? ColorTokens.primary.value).withOpacity(0.1),
                              borderRadius: const BorderRadius.all(Radius.circular(8)),
                            ),
                            child: Center(
                              child: Icon(
                                IconData(tx.category?.iconCode ?? 0xe53f, fontFamily: 'MaterialIcons'),
                                size: 18,
                                color: Color(tx.category?.colorVal ?? ColorTokens.primary.value),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Details
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tx.category?.name ?? 'Uncategorized',
                                  style: theme.textTheme.titleMedium?.copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                                ),
                                if (tx.note.isNotEmpty) ...[
                                  const SizedBox(height: 2),
                                  Text(tx.note, style: theme.textTheme.bodyMedium),
                                ],
                              ],
                            ),
                          ),
                          // Date & Amount
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                (tx.isIncome ? '+ ' : '- ') + _currencyFormat.format(tx.amount),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: tx.isIncome ? ColorTokens.income : ColorTokens.expense,
                                  fontFeatures: const [FontFeature.tabularFigures()],
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(dateStr, style: theme.textTheme.bodyMedium),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
