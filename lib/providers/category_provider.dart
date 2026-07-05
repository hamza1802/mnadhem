import 'package:flutter/foundation.dart' hide Category;
import 'package:flutter/material.dart';
import '../models/category.dart';
import '../services/database_helper.dart';

class CategoryProvider extends ChangeNotifier {
  List<Category> _categories = [];
  bool _isLoading = false;

  List<Category> get categories => _categories;
  bool get isLoading => _isLoading;

  Future<void> loadCategories() async {
    _isLoading = true;
    notifyListeners();
    try {
      if (kIsWeb) {
        if (_categories.isEmpty) {
          _categories = [
            Category(id: 1, name: 'Salary', iconCode: 0xe53f, colorVal: 0xFF059669, isIncome: true),
            Category(id: 2, name: 'Investments', iconCode: 0xe6e1, colorVal: 0xFF0D9488, isIncome: true),
            Category(id: 3, name: 'Gifts', iconCode: 0xe156, colorVal: 0xFF0284C7, isIncome: true),
            Category(id: 4, name: 'Housing', iconCode: 0xe318, colorVal: 0xFF475569, isIncome: false),
            Category(id: 5, name: 'Groceries', iconCode: 0xe3c7, colorVal: 0xFFD97706, isIncome: false),
            Category(id: 6, name: 'Utilities', iconCode: 0xe02c, colorVal: 0xFF2563EB, isIncome: false),
            Category(id: 7, name: 'Entertainment', iconCode: 0xe4fc, colorVal: 0xFF7C3AED, isIncome: false),
            Category(id: 8, name: 'Transport', iconCode: 0xe1d1, colorVal: 0xFF0891B2, isIncome: false),
          ];
        }
      } else {
        _categories = await DatabaseHelper.instance.getAllCategories();
      }
    } catch (e) {
      debugPrint("Error loading categories: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addCategory(Category category) async {
    if (kIsWeb) {
      final newId = _categories.length + 1;
      _categories.add(Category(
        id: newId,
        name: category.name,
        iconCode: category.iconCode,
        colorVal: category.colorVal,
        isIncome: category.isIncome,
      ));
      notifyListeners();
    } else {
      await DatabaseHelper.instance.insertCategory(category);
      await loadCategories();
    }
  }

  Future<void> removeCategory(int id) async {
    if (kIsWeb) {
      _categories.removeWhere((c) => c.id == id);
      notifyListeners();
    } else {
      await DatabaseHelper.instance.deleteCategory(id);
      await loadCategories();
    }
  }

  Future<void> updateCategory(Category category) async {
    if (kIsWeb) {
      final index = _categories.indexWhere((c) => c.id == category.id);
      if (index != -1) {
        _categories[index] = category;
        notifyListeners();
      }
    } else {
      await DatabaseHelper.instance.updateCategory(category);
      await loadCategories();
    }
  }
}
