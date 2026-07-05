import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../services/database_helper.dart';

class TransactionProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];
  bool _isLoading = false;

  List<TransactionModel> get transactions => _transactions;
  bool get isLoading => _isLoading;

  double get totalIncome {
    return _transactions
        .where((t) => t.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => !t.isIncome)
        .fold(0.0, (sum, item) => sum + item.amount);
  }

  double get netBalance => totalIncome - totalExpense;

  Future<void> loadTransactions() async {
    _isLoading = true;
    notifyListeners();
    try {
      if (kIsWeb) {
        // Initial mock values for presentation
        if (_transactions.isEmpty) {
          _transactions = [];
        }
      } else {
        _transactions = await DatabaseHelper.instance.getAllTransactions();
      }
    } catch (e) {
      debugPrint("Error loading transactions: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    if (kIsWeb) {
      final newId = _transactions.length + 1;
      _transactions.insert(0, TransactionModel(
        id: newId,
        amount: transaction.amount,
        categoryId: transaction.categoryId,
        date: transaction.date,
        note: transaction.note,
        isIncome: transaction.isIncome,
        category: transaction.category,
      ));
      notifyListeners();
    } else {
      await DatabaseHelper.instance.insertTransaction(transaction);
      await loadTransactions();
    }
  }

  Future<void> removeTransaction(int id) async {
    if (kIsWeb) {
      _transactions.removeWhere((t) => t.id == id);
      notifyListeners();
    } else {
      await DatabaseHelper.instance.deleteTransaction(id);
      await loadTransactions();
    }
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    if (kIsWeb) {
      final index = _transactions.indexWhere((t) => t.id == transaction.id);
      if (index != -1) {
        _transactions[index] = transaction;
        notifyListeners();
      }
    } else {
      await DatabaseHelper.instance.updateTransaction(transaction);
      await loadTransactions();
    }
  }
}
