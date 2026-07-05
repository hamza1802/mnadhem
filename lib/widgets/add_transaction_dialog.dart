import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/category_provider.dart';
import '../providers/transaction_provider.dart';
import '../theme/color_tokens.dart';

class AddTransactionDialog extends StatefulWidget {
  final TransactionModel? transactionToEdit;

  const AddTransactionDialog({super.key, this.transactionToEdit});

  @override
  State<AddTransactionDialog> createState() => _AddTransactionDialogState();
}

class _AddTransactionDialogState extends State<AddTransactionDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  
  bool _isIncome = false;
  Category? _selectedCategory;
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    final tx = widget.transactionToEdit;
    if (tx != null) {
      _isIncome = tx.isIncome;
      _amountController.text = tx.amount.toString();
      _noteController.text = tx.note;
      _selectedDate = tx.date;
    }
    
    final categories = context.read<CategoryProvider>().categories;
    final filtered = categories.where((c) => c.isIncome == _isIncome).toList();
    
    if (tx != null) {
      // Find matching category by ID, fallback to first if not found
      final match = filtered.where((c) => c.id == tx.categoryId).toList();
      _selectedCategory = match.isNotEmpty ? match.first : (filtered.isNotEmpty ? filtered.first : null);
    } else if (filtered.isNotEmpty) {
      _selectedCategory = filtered.first;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final categories = context.watch<CategoryProvider>().categories;
    final filteredCategories = categories.where((c) => c.isIncome == _isIncome).toList();

    return Dialog(
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(6)),
      ),
      child: Container(
        width: 460,
        padding: const EdgeInsets.all(32),
        color: ColorTokens.surface,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.transactionToEdit != null ? 'Edit Transaction' : 'New Transaction', style: theme.textTheme.headlineMedium?.copyWith(fontSize: 20)),
              const SizedBox(height: 24),
              // Income/Expense Toggle
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Expense'),
                      selected: !_isIncome,
                      onSelected: (selected) {
                        setState(() {
                          _isIncome = false;
                          final expenseCategories = categories.where((c) => !c.isIncome).toList();
                          _selectedCategory = expenseCategories.isNotEmpty ? expenseCategories.first : null;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Text('Income'),
                      selected: _isIncome,
                      onSelected: (selected) {
                        setState(() {
                          _isIncome = true;
                          final incomeCategories = categories.where((c) => c.isIncome).toList();
                          _selectedCategory = incomeCategories.isNotEmpty ? incomeCategories.first : null;
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Amount field
              TextFormField(
                controller: _amountController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Amount',
                  prefixText: '\$ ',
                  border: OutlineInputBorder(),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Enter amount';
                  final parsed = double.tryParse(val);
                  if (parsed == null || parsed <= 0) return 'Enter positive value';
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Category dropdown
              DropdownButtonFormField<Category>(
                value: _selectedCategory,
                items: filteredCategories.map<DropdownMenuItem<Category>>((c) {
                  return DropdownMenuItem<Category>(
                    value: c,
                    child: Text(c.name),
                  );
                }).toList(),
                onChanged: (cat) => setState(() => _selectedCategory = cat),
                decoration: const InputDecoration(
                  labelText: 'Category',
                  border: OutlineInputBorder(),
                ),
                validator: (val) => val == null ? 'Select category' : null,
              ),
              const SizedBox(height: 16),
              // Date picker field
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now(),
                  );
                  if (picked != null) {
                    setState(() => _selectedDate = picked);
                  }
                },
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Date',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat.yMMMMd().format(_selectedDate)),
                      const Icon(Icons.calendar_today, size: 16, color: ColorTokens.textMuted),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Notes/Details
              TextFormField(
                controller: _noteController,
                decoration: const InputDecoration(
                  labelText: 'Note',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 32),
              // Actions
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancel'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: () {
                      if (_formKey.currentState!.validate() && _selectedCategory != null) {
                        final tx = TransactionModel(
                          id: widget.transactionToEdit?.id,
                          amount: double.parse(_amountController.text.trim()),
                          categoryId: _selectedCategory!.id!,
                          date: _selectedDate,
                          note: _noteController.text.trim(),
                          isIncome: _isIncome,
                          category: _selectedCategory,
                        );
                        
                        if (widget.transactionToEdit != null) {
                          context.read<TransactionProvider>().updateTransaction(tx);
                        } else {
                          context.read<TransactionProvider>().addTransaction(tx);
                        }
                        Navigator.of(context).pop();
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorTokens.primary,
                      foregroundColor: ColorTokens.onPrimary,
                      shape: const RoundedRectangleBorder(
                        borderRadius: BorderRadius.all(Radius.circular(6)),
                      ),
                    ),
                    child: Text(widget.transactionToEdit != null ? 'Update' : 'Save'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
