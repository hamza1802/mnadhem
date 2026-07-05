import 'package:flutter/foundation.dart' hide Category;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../models/category.dart';
import '../models/transaction.dart';

// Stub imports for web target compilation helper
import 'database_helper_io.dart' if (dart.library.html) 'database_helper_web.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (kIsWeb) {
      throw UnsupportedError("Database is unsupported on web target.");
    }
    if (_database != null) return _database!;
    _database = await _initDB('mnadhem.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    if (kIsWeb) {
      return _createMockDatabase();
    }
    return initNativeDatabase(filePath, _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        icon_code INTEGER NOT NULL,
        color_val INTEGER NOT NULL,
        is_income INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE transactions (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        amount REAL NOT NULL,
        category_id INTEGER NOT NULL,
        date TEXT NOT NULL,
        note TEXT NOT NULL,
        is_income INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id) ON DELETE CASCADE
      )
    ''');

    // Seed default categories
    final defaultCategories = [
      Category(name: 'Salary', iconCode: 0xe53f, colorVal: 0xFF059669, isIncome: true),
      Category(name: 'Investments', iconCode: 0xe6e1, colorVal: 0xFF0D9488, isIncome: true),
      Category(name: 'Gifts', iconCode: 0xe156, colorVal: 0xFF0284C7, isIncome: true),
      Category(name: 'Housing', iconCode: 0xe318, colorVal: 0xFF475569, isIncome: false),
      Category(name: 'Groceries', iconCode: 0xe3c7, colorVal: 0xFFD97706, isIncome: false),
      Category(name: 'Utilities', iconCode: 0xe02c, colorVal: 0xFF2563EB, isIncome: false),
      Category(name: 'Entertainment', iconCode: 0xe4fc, colorVal: 0xFF7C3AED, isIncome: false),
      Category(name: 'Transport', iconCode: 0xe1d1, colorVal: 0xFF0891B2, isIncome: false),
    ];

    for (var cat in defaultCategories) {
      await db.insert('categories', cat.toMap());
    }
  }

  // --- Category CRUD ---
  Future<int> insertCategory(Category category) async {
    final db = await instance.database;
    return await db.insert('categories', category.toMap());
  }

  Future<List<Category>> getAllCategories() async {
    final db = await instance.database;
    final result = await db.query('categories', orderBy: 'name ASC');
    return result.map((json) => Category.fromMap(json)).toList();
  }

  Future<int> deleteCategory(int id) async {
    final db = await instance.database;
    return await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // --- Transaction CRUD ---
  Future<int> insertTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    return await db.insert('transactions', transaction.toMap());
  }

  Future<List<TransactionModel>> getAllTransactions() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT t.*, c.name as cat_name, c.icon_code as cat_icon, c.color_val as cat_color, c.is_income as cat_is_income
      FROM transactions t
      LEFT JOIN categories c ON t.category_id = c.id
      ORDER BY t.date DESC, t.id DESC
    ''');

    return result.map((row) {
      final category = row['category_id'] != null
          ? Category(
              id: row['category_id'] as int,
              name: row['cat_name'] as String,
              iconCode: row['cat_icon'] as int,
              colorVal: row['cat_color'] as int,
              isIncome: (row['cat_is_income'] as int) == 1,
            )
          : null;
      return TransactionModel.fromMap(row, category: category);
    }).toList();
  }

  Future<int> deleteTransaction(int id) async {
    final db = await instance.database;
    return await db.delete('transactions', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> updateCategory(Category category) async {
    final db = await instance.database;
    return await db.update('categories', category.toMap(), where: 'id = ?', whereArgs: [category.id]);
  }

  Future<int> updateTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    return await db.update('transactions', transaction.toMap(), where: 'id = ?', whereArgs: [transaction.id]);
  }

  Future<Database> _createMockDatabase() async {
    throw UnsupportedError("SQLite FFI is unsupported on web compiles. Run with Windows target.");
  }
}
