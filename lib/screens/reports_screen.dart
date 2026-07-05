import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/color_tokens.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  final _currencyFormat = NumberFormat.simpleCurrency(locale: 'en_US');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txProvider = context.watch<TransactionProvider>();
    final catProvider = context.watch<CategoryProvider>();

    // Calculate totals per category (specifically for expenses)
    final Map<int, double> categoryTotals = {};
    for (var tx in txProvider.transactions) {
      if (!tx.isIncome) {
        categoryTotals[tx.categoryId] = (categoryTotals[tx.categoryId] ?? 0.0) + tx.amount;
      }
    }

    final double maxSpending = categoryTotals.isNotEmpty 
        ? categoryTotals.values.reduce(math.max) 
        : 1.0;

    return Padding(
      padding: const EdgeInsets.all(40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Reports', style: theme.textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Breakdown of your monthly expenses', style: theme.textTheme.bodyMedium),
          const SizedBox(height: 40),
          if (categoryTotals.isEmpty)
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: ColorTokens.border, width: 1),
                  borderRadius: const BorderRadius.all(Radius.circular(6)),
                ),
                padding: const EdgeInsets.all(40),
                child: const Center(
                  child: Text('No expense data available for reports.'),
                ),
              ),
            )
          else
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // List of category totals with minimalist horizontal bar charts
                  Expanded(
                    flex: 3,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorTokens.surface,
                        border: Border.all(color: ColorTokens.border, width: 1),
                        borderRadius: const BorderRadius.all(Radius.circular(6)),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: ListView.separated(
                        itemCount: categoryTotals.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final categoryId = categoryTotals.keys.elementAt(index);
                          final amount = categoryTotals[categoryId]!;
                          final cat = catProvider.categories.firstWhere(
                            (c) => c.id == categoryId,
                            orElse: () => Category(name: 'Other', iconCode: 0, colorVal: 0xFF475569, isIncome: false),
                          );

                          final ratio = amount / maxSpending;

                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      cat.name,
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    Text(
                                      _currencyFormat.format(amount),
                                      style: theme.textTheme.titleMedium?.copyWith(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        fontFeatures: const [FontFeature.tabularFigures()],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                // Minimalist horizontal visual bar
                                LayoutBuilder(
                                  builder: (context, constraints) {
                                    return Stack(
                                      children: [
                                        Container(
                                          height: 8,
                                          width: double.infinity,
                                          decoration: const BoxDecoration(
                                            color: ColorTokens.divider,
                                            borderRadius: BorderRadius.all(Radius.circular(4)),
                                          ),
                                        ),
                                        AnimatedContainer(
                                          duration: const Duration(milliseconds: 200),
                                          curve: Curves.easeOutCubic,
                                          height: 8,
                                          width: constraints.maxWidth * ratio,
                                          decoration: BoxDecoration(
                                            color: Color(cat.colorVal),
                                            borderRadius: const BorderRadius.all(Radius.circular(4)),
                                          ),
                                        ),
                                      ],
                                    );
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 40),
                  // Summary/Overview stats block
                  Expanded(
                    flex: 2,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorTokens.surface,
                        border: Border.all(color: ColorTokens.border, width: 1),
                        borderRadius: const BorderRadius.all(Radius.circular(6)),
                      ),
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Overview', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 24),
                          _buildSummaryRow('Total Outflow', _currencyFormat.format(txProvider.totalExpense), ColorTokens.expense, theme),
                          const Divider(height: 32),
                          _buildSummaryRow('Total Inflow', _currencyFormat.format(txProvider.totalIncome), ColorTokens.income, theme),
                          const Divider(height: 32),
                          _buildSummaryRow('Savings Rate', 
                              txProvider.totalIncome > 0 
                                  ? '${((txProvider.netBalance / txProvider.totalIncome) * 100).toStringAsFixed(1)}%' 
                                  : '0%', 
                              ColorTokens.primary, theme),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value, Color color, ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(), style: theme.textTheme.labelLarge),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.headlineMedium?.copyWith(
            fontSize: 24,
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
